package com.modizer.rewamp.rewamp_audio

import android.content.Context
import android.net.Uri
import android.os.ParcelFileDescriptor
import android.provider.DocumentsContract
import android.system.Os
import android.system.OsConstants
import android.util.Log
import java.io.File

/**
 * Engine file access inside SAF linked folders, served from the tree itself
 * (src/android/rewamp_vfs_android.cpp calls these through JNI from its
 * `__wrap_fopen` / `__wrap_stat` / `__wrap_opendir`).
 *
 * Paths are resolved BY NAMES, segment by segment: a document id is a path
 * only for the internal-storage provider (Drive, OneDrive… are opaque). An
 * exact name wins; otherwise a case-insensitive match is accepted, as on a
 * case-insensitive disk (Amiga players write `SMP.` while rips ship `smp.`).
 *
 * Listings are cached for a few seconds: one load stats and opens the same
 * folder many times (UADE tries several spellings per companion).
 */
internal object SafVfs {
    private const val TAG = "RewampSafVfs"
    private const val TTL_MS = 5_000L

    @Volatile var context: Context? = null

    private data class Child(val id: String, val name: String, val dir: Boolean,
                             val size: Long, val mtime: Long)

    private class Listing(val at: Long, val children: List<Child>)

    private val cache = HashMap<String, Listing>()

    private fun children(ctx: Context, tree: Uri, docId: String): List<Child>? {
        val key = "$tree\u0000$docId"
        val now = System.currentTimeMillis()
        synchronized(cache) {
            cache[key]?.let { if (now - it.at < TTL_MS) return it.children }
        }
        val out = ArrayList<Child>()
        val uri = DocumentsContract.buildChildDocumentsUriUsingTree(tree, docId)
        try {
            ctx.contentResolver.query(uri, arrayOf(
                DocumentsContract.Document.COLUMN_DOCUMENT_ID,
                DocumentsContract.Document.COLUMN_DISPLAY_NAME,
                DocumentsContract.Document.COLUMN_MIME_TYPE,
                DocumentsContract.Document.COLUMN_SIZE,
                DocumentsContract.Document.COLUMN_LAST_MODIFIED,
            ), null, null, null)?.use { c ->
                while (c.moveToNext()) {
                    val name = c.getString(1) ?: continue
                    if (name == "." || name == ".." || name.contains('/')) continue
                    out.add(Child(
                        id = c.getString(0),
                        name = name,
                        dir = c.getString(2) == DocumentsContract.Document.MIME_TYPE_DIR,
                        size = if (c.isNull(3)) -1L else c.getLong(3),
                        mtime = if (c.isNull(4)) 0L else c.getLong(4),
                    ))
                }
            } ?: return null
        } catch (e: Exception) {
            Log.w(TAG, "children($docId): $e")
            return null
        }
        synchronized(cache) {
            if (cache.size > 256) cache.clear()
            cache[key] = Listing(now, out)
        }
        return out
    }

    private fun pick(list: List<Child>, name: String): Child? =
        list.firstOrNull { it.name == name }
            ?: list.firstOrNull { it.name.equals(name, ignoreCase = true) }

    /** The child at [rel] ('' = the tree root, returned as a directory). */
    private fun resolve(ctx: Context, tree: Uri, rel: String): Child? {
        var cur = Child(DocumentsContract.getTreeDocumentId(tree), "", true, 0, 0)
        for (seg in rel.split('/').filter { it.isNotEmpty() }) {
            if (!cur.dir) return null
            cur = pick(children(ctx, tree, cur.id) ?: return null, seg) ?: return null
        }
        return cur
    }

    /** ≥0 a detached read-only fd · -1 absent · -2 copied to [copyTo]. */
    fun open(uriStr: String, rel: String, copyTo: String): Int {
        val ctx = context ?: return -1
        val tree = Uri.parse(uriStr)
        val ch = resolve(ctx, tree, rel) ?: return -1
        if (ch.dir) return -1
        val doc = DocumentsContract.buildDocumentUriUsingTree(tree, ch.id)
        val pfd: ParcelFileDescriptor = try {
            ctx.contentResolver.openFileDescriptor(doc, "r") ?: return -1
        } catch (e: Exception) {
            Log.w(TAG, "open $rel: $e")
            return -1
        }
        val seekable = try {
            Os.lseek(pfd.fileDescriptor, 0L, OsConstants.SEEK_SET)
            true
        } catch (_: Exception) {
            false
        }
        if (seekable) return pfd.detachFd()
        // A pipe (some cloud providers): engines seek, so copy it once.
        pfd.close()
        return if (copy(ctx, doc, copyTo)) -2 else -1
    }

    private fun copy(ctx: Context, doc: Uri, dest: String): Boolean {
        val out = File(dest)
        val tmp = File("$dest.part")
        return try {
            out.parentFile?.mkdirs()
            ctx.contentResolver.openInputStream(doc)?.use { input ->
                tmp.outputStream().use { input.copyTo(it) }
            } ?: return false
            if (out.exists()) out.delete()
            tmp.renameTo(out)
        } catch (e: Exception) {
            Log.w(TAG, "copy $doc: $e")
            tmp.delete()
            false
        }
    }

    /** [kind 0 absent · 1 file · 2 dir, size, mtime ms]. */
    fun stat(uriStr: String, rel: String): LongArray {
        val ctx = context ?: return longArrayOf(0, 0, 0)
        val ch = resolve(ctx, Uri.parse(uriStr), rel) ?: return longArrayOf(0, 0, 0)
        return longArrayOf(if (ch.dir) 2 else 1, ch.size, ch.mtime)
    }

    /** Names in the directory at [rel], a directory suffixed by '/'. */
    fun list(uriStr: String, rel: String): Array<String>? {
        val ctx = context ?: return null
        val tree = Uri.parse(uriStr)
        val dir = resolve(ctx, tree, rel) ?: return null
        if (!dir.dir) return null
        val list = children(ctx, tree, dir.id) ?: return null
        return Array(list.size) { i -> list[i].name + if (list[i].dir) "/" else "" }
    }
}
