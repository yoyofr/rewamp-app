// mfc_shim.h — rewamp: the small part of MFC / Win32 that Dn-FamiTracker's
// playback core uses, on top of the C++ standard library, so the core builds
// headless on every platform. It replaces stdafx.h (the MFC precompiled
// header). Only what the core needs is here; the editor and its windows are
// not built.
#pragma once

#include "rewamp_dnft_rename.h"

// The Visual Studio generator turns /FI into a TARGET-wide ForcedIncludeFiles,
// ignoring the per-language split in rewamp.cmake: the C sources (emu2413,
// emu2149) get THIS header instead of rewamp_dnft_rename.h alone. They need
// the renames above and nothing below.
#ifdef __cplusplus

// MSVC: CMake defines _WINDOWS, which re-enables the upstream ATL/MFC paths
// (to_sv.h includes the real stdafx.h and overloads on ATL::CStringT). The
// headless core must take the portable paths on every platform.
#undef _WINDOWS

#include <cstdint>
#include <cstring>
#include <cstdio>
#include <cstdlib>
#include <cstdarg>
#include <cmath>
#include <cctype>
#include <cassert>
#include <string>
#include <string_view>
#include <vector>
#include <memory>
#include <algorithm>
#include <stdexcept>

// ── Win32 scalar types (MBCS build: TCHAR = char) ──────────────────────────
typedef int                BOOL;
typedef unsigned int       UINT;
typedef uint32_t           DWORD;
typedef uint8_t            BYTE;
typedef uint16_t           WORD;
typedef uint32_t           UINT32;
typedef int32_t            INT32;
typedef unsigned long long ULONGLONG;
typedef long long          LONGLONG;
typedef char               TCHAR;
typedef const char*        LPCTSTR;
typedef const char*        LPCSTR;
typedef char*              LPSTR;
typedef char*              LPTSTR;
typedef void*              LPVOID;
typedef void*              HANDLE;
typedef void*              HINSTANCE;
typedef void*              HWND;
typedef void*              HKEY;
typedef uint32_t           COLORREF;
typedef intptr_t           LPARAM;
typedef uintptr_t          WPARAM;
typedef intptr_t           LRESULT;
#ifndef TRUE
#define TRUE  1
#define FALSE 0
#endif
#ifndef NULL
#define NULL nullptr
#endif

#define _T(x) x
#define TEXT(x) x
#define ASSERT(x) assert(x)
#define VERIFY(x) ((void)(x))
#define TRACE(...) ((void)0)
#define AfxDebugBreak() ((void)0)
#ifndef _MSC_VER
#define __noop ((void)0)
#endif
#ifndef _WIN32
#define __declspec(x)
#endif
#ifndef _TRUNCATE
#define _TRUNCATE ((size_t)-1)
#endif
#define RGB(r, g, b) ((COLORREF)(((BYTE)(r) | ((WORD)((BYTE)(g)) << 8)) | (((DWORD)(BYTE)(b)) << 16)))

#define SAFE_RELEASE(p) \
	if (p != NULL) { \
		delete p;	\
		p = NULL;	\
	}
#define SAFE_RELEASE_ARRAY(p) \
	if (p != NULL) { \
		delete [] p;	\
		p = NULL;	\
	}
#define CALL_MEMBER_FN(obj, ptr) ((obj)->*(ptr))

// ── Secure CRT variants ────────────────────────────────────────────────────
// MSVC's CRT has the real ones (the upstream code was written against them);
// redefining them there is an error. _sntprintf_s lives in <tchar.h>, which
// nothing includes, so ours stays on every platform.
#ifndef _MSC_VER
inline int sprintf_s(char *buf, size_t n, const char *fmt, ...) {
	va_list a; va_start(a, fmt); int r = vsnprintf(buf, n, fmt, a); va_end(a); return r;
}
template <size_t N> inline int sprintf_s(char (&buf)[N], const char *fmt, ...) {
	va_list a; va_start(a, fmt); int r = vsnprintf(buf, N, fmt, a); va_end(a); return r;
}
#endif
inline int _sntprintf_s(char *buf, size_t n, size_t, const char *fmt, ...) {
	va_list a; va_start(a, fmt); int r = vsnprintf(buf, n, fmt, a); va_end(a); return r;
}
#ifndef _MSC_VER
inline int strncpy_s(char *dst, size_t n, const char *src, size_t count) {
	if (!dst || n == 0) return 1;
	size_t len = strnlen(src, count == _TRUNCATE ? n - 1 : count);
	if (len >= n) len = n - 1;
	memcpy(dst, src, len); dst[len] = 0; return 0;
}
template <size_t N> inline int strncpy_s(char (&dst)[N], const char *src, size_t count) {
	return strncpy_s(dst, N, src, count);
}
inline int strcpy_s(char *dst, size_t n, const char *src) { return strncpy_s(dst, n, src, _TRUNCATE); }
template <size_t N> inline int strcpy_s(char (&dst)[N], const char *src) { return strncpy_s(dst, N, src, _TRUNCATE); }
inline int memcpy_s(void *dst, size_t n, const void *src, size_t count) {
	if (count > n) return 1; memcpy(dst, src, count); return 0;
}
#define sscanf_s sscanf
#endif
#define lstrlen(s) ((int)strlen(s))
enum { MB_OK = 0, MB_ICONERROR = 0x10, MB_ICONWARNING = 0x30, MB_ICONEXCLAMATION = 0x30,
       MB_ICONINFORMATION = 0x40, MB_YESNO = 4, IDYES = 6, IDNO = 7 };
// Headless: no dialog. Only reached from a _DEBUG block, which MSVC's Debug
// configuration compiles (it defines _DEBUG even next to our NDEBUG).
inline int MessageBox(HWND, LPCTSTR, LPCTSTR, UINT) { return 0; }
#ifndef _MSC_VER
inline int _stricmp(const char *a, const char *b) {
	for (;; ++a, ++b) {
		int d = tolower((unsigned char)*a) - tolower((unsigned char)*b);
		if (d || !*a) return d;
	}
}
#endif

// ── CString (MBCS) ─────────────────────────────────────────────────────────
class CString {
public:
	CString() = default;
	CString(const char *s) : s_(s ? s : "") {}
	CString(const char *s, int n) : s_(s ? std::string(s, (size_t)n) : std::string()) {}
	// Explicit like ATL's (_ATL_CSTRING_EXPLICIT_CONSTRUCTORS): a std::string
	// argument must pick a string_view overload when there is one.
	explicit CString(const std::string &s) : s_(s) {}
	explicit CString(std::string_view s) : s_(s) {}
	CString(char c, int n = 1) : s_((size_t)n, c) {}

	operator const char *() const { return s_.c_str(); }
	const char *GetString() const { return s_.c_str(); }
	int GetLength() const { return (int)s_.size(); }
	bool IsEmpty() const { return s_.empty(); }
	void Empty() { s_.clear(); }
	char GetAt(int i) const { return s_[(size_t)i]; }
	void SetAt(int i, char c) { s_[(size_t)i] = c; }
	char operator[](int i) const { return s_[(size_t)i]; }

	void Format(const char *fmt, ...) {
		va_list a; va_start(a, fmt); s_ = vfmt(fmt, a); va_end(a);
	}
	void AppendFormat(const char *fmt, ...) {
		va_list a; va_start(a, fmt); s_ += vfmt(fmt, a); va_end(a);
	}
	void Append(const char *s) { s_ += s ? s : ""; }
	void AppendChar(char c) { s_ += c; }

	CString Left(int n) const { return CString(s_.substr(0, (size_t)std::max(0, std::min(n, GetLength())))); }
	CString Right(int n) const {
		n = std::max(0, std::min(n, GetLength()));
		return CString(s_.substr(s_.size() - (size_t)n));
	}
	CString Mid(int i) const { return i >= GetLength() ? CString() : CString(s_.substr((size_t)std::max(0, i))); }
	CString Mid(int i, int n) const {
		if (i >= GetLength() || n <= 0) return CString();
		return CString(s_.substr((size_t)std::max(0, i), (size_t)n));
	}
	int Find(char c, int start = 0) const {
		auto p = s_.find(c, (size_t)std::max(0, start)); return p == std::string::npos ? -1 : (int)p;
	}
	int Find(const char *s, int start = 0) const {
		auto p = s_.find(s, (size_t)std::max(0, start)); return p == std::string::npos ? -1 : (int)p;
	}
	int ReverseFind(char c) const {
		auto p = s_.rfind(c); return p == std::string::npos ? -1 : (int)p;
	}
	int Compare(const char *o) const { return strcmp(s_.c_str(), o); }
	int CompareNoCase(const char *o) const { return _stricmp(s_.c_str(), o); }
	CString &MakeUpper() { for (auto &c : s_) c = (char)toupper((unsigned char)c); return *this; }
	CString &MakeLower() { for (auto &c : s_) c = (char)tolower((unsigned char)c); return *this; }
	CString &Trim() { return TrimLeft().TrimRight(); }
	CString &TrimLeft() {
		size_t i = 0; while (i < s_.size() && isspace((unsigned char)s_[i])) ++i; s_.erase(0, i); return *this;
	}
	CString &TrimRight() {
		while (!s_.empty() && isspace((unsigned char)s_.back())) s_.pop_back(); return *this;
	}
	int Replace(const char *from, const char *to) {
		if (!from || !*from) return 0;
		int n = 0; size_t p = 0, fl = strlen(from), tl = strlen(to ? to : "");
		while ((p = s_.find(from, p)) != std::string::npos) { s_.replace(p, fl, to ? to : ""); p += tl; ++n; }
		return n;
	}
	int Replace(char from, char to) {
		int n = 0; for (auto &c : s_) if (c == from) { c = to; ++n; } return n;
	}
	CString Tokenize(const char *delims, int &pos) const {
		if (pos < 0 || pos >= GetLength()) { pos = -1; return CString(); }
		size_t b = s_.find_first_not_of(delims, (size_t)pos);
		if (b == std::string::npos) { pos = -1; return CString(); }
		size_t e = s_.find_first_of(delims, b);
		if (e == std::string::npos) e = s_.size();
		pos = (int)e + 1;
		return CString(s_.substr(b, e - b));
	}
	char *GetBuffer(int n = 0) { if ((int)s_.size() < n) s_.resize((size_t)n); buf_ = true; return &s_[0]; }
	char *GetBufferSetLength(int n) { s_.resize((size_t)n); return &s_[0]; }
	void ReleaseBuffer(int n = -1) {
		if (n < 0) s_.resize(strlen(s_.c_str())); else s_.resize((size_t)n);
		buf_ = false;
	}

	CString &operator+=(const CString &o) { s_ += o.s_; return *this; }
	CString &operator+=(const char *o) { s_ += o ? o : ""; return *this; }
	CString &operator+=(char c) { s_ += c; return *this; }
	friend CString operator+(const CString &a, const CString &b) { return CString(a.s_ + b.s_); }
	friend CString operator+(const CString &a, const char *b) { return CString(a.s_ + (b ? b : "")); }
	friend CString operator+(const char *a, const CString &b) { return CString(std::string(a ? a : "") + b.s_); }
	friend CString operator+(const CString &a, char b) { return CString(a.s_ + b); }
	friend bool operator==(const CString &a, const CString &b) { return a.s_ == b.s_; }
	friend bool operator==(const CString &a, const char *b) { return a.s_ == (b ? b : ""); }
	friend bool operator!=(const CString &a, const CString &b) { return a.s_ != b.s_; }
	friend bool operator!=(const CString &a, const char *b) { return a.s_ != (b ? b : ""); }
	friend bool operator<(const CString &a, const CString &b) { return a.s_ < b.s_; }

	const std::string &str() const { return s_; }

private:
	static std::string vfmt(const char *fmt, va_list a) {
		va_list b; va_copy(b, a);
		int n = vsnprintf(nullptr, 0, fmt, b); va_end(b);
		std::string out(n > 0 ? (size_t)n : 0, '\0');
		if (n > 0) vsnprintf(&out[0], (size_t)n + 1, fmt, a);
		return out;
	}
	std::string s_;
	bool buf_ = false;
};
typedef CString CStringA;
typedef CString CStringW;
// Conversion helpers, identity in an MBCS build.
struct CT2CA {
	CT2CA(const char *s) : m_psz(s) {}
	operator const char *() const { return m_psz; }
	const char *m_psz;
};
typedef CT2CA CA2CT;
struct CT2A {
	CT2A(const char *s) : s_(s ? s : "") {}
	operator char *() { return &s_[0]; }
	std::string s_;
};

class CStringArray {
public:
	int Add(const CString &s) { v_.push_back(s); return (int)v_.size() - 1; }
	int GetCount() const { return (int)v_.size(); }
	int GetSize() const { return (int)v_.size(); }
	CString GetAt(int i) const { return v_[(size_t)i]; }
	CString &operator[](int i) { return v_[(size_t)i]; }
	const CString &operator[](int i) const { return v_[(size_t)i]; }
	void RemoveAll() { v_.clear(); }
	void RemoveAt(int i) { v_.erase(v_.begin() + i); }
private:
	std::vector<CString> v_;
};

// ── CMap: what the core's declarations need (the NSF exporter, not built,
// is its only real user). ──────────────────────────────────────────────────
#include <map>
template <class K, class AK, class V, class AV>
class CMap {
public:
	void SetAt(AK k, AV v) { m_[K(k)] = v; }
	bool Lookup(AK k, V &v) const {
		auto it = m_.find(K(k)); if (it == m_.end()) return false; v = it->second; return true;
	}
	V &operator[](AK k) { return m_[K(k)]; }
	void RemoveAll() { m_.clear(); }
	int GetCount() const { return (int)m_.size(); }
private:
	std::map<K, V> m_;
};

// ── CFile: read/write a file through stdio ─────────────────────────────────
class CFileException {
public:
	int m_cause = 0;
	void Delete() { delete this; }
	BOOL GetErrorMessage(char *buf, UINT n, UINT * = nullptr) const {
		strncpy_s(buf, n, "cannot open the file", _TRUNCATE); return TRUE;
	}
};

class CFile {
public:
	enum OpenFlags { modeRead = 0x0, modeWrite = 0x1, modeReadWrite = 0x2,
	                 shareDenyWrite = 0x20, shareDenyNone = 0x40, modeCreate = 0x1000,
	                 typeBinary = 0x8000 };
	enum SeekPosition { begin = SEEK_SET, current = SEEK_CUR, end = SEEK_END };

	CFile() = default;
	// MFC throws a CFileException* when the file cannot be opened.
	CFile(const char *path, UINT flags) {
		if (!Open(path, flags)) throw new CFileException();
	}
	virtual ~CFile() { Close(); }

	virtual BOOL Open(const char *path, UINT flags, CFileException *err = nullptr) {
		Close();
		const char *mode = (flags & modeCreate) ? "wb" : (flags & (modeWrite | modeReadWrite)) ? "r+b" : "rb";
		f_ = fopen(path, mode);
		m_hFile = f_;
		if (!f_ && err) err->m_cause = 1;
		return f_ != nullptr;
	}
	virtual void Close() { if (f_) { fclose(f_); f_ = nullptr; } m_hFile = nullptr; }
	virtual UINT Read(void *buf, UINT n) { return f_ ? (UINT)fread(buf, 1, n, f_) : 0; }
	virtual void Write(const void *buf, UINT n) { if (f_) fwrite(buf, 1, n, f_); }
	virtual ULONGLONG GetPosition() const { return f_ ? (ULONGLONG)ftell(f_) : 0; }
	virtual ULONGLONG Seek(LONGLONG off, UINT from) {
		if (f_) fseek(f_, (long)off, (int)from); return GetPosition();
	}
	virtual ULONGLONG GetLength() const {
		if (!f_) return 0;
		long cur = ftell(f_); fseek(f_, 0, SEEK_END); long n = ftell(f_); fseek(f_, cur, SEEK_SET);
		return (ULONGLONG)n;
	}
	ULONGLONG SeekToEnd() { return Seek(0, end); }
	void SeekToBegin() { Seek(0, begin); }
	CString GetFilePath() const { return CString(); }
	// MFC exposes the OS handle; only its "not open" value is compared to.
	void *m_hFile = nullptr;
	static constexpr void *hFileNull = nullptr;
	FILE *handle() const { return f_; }

protected:
	FILE *f_ = nullptr;
};

typedef size_t SIZE_T;
typedef void  *HGLOBAL;

// ── CDocument and friends: the document class keeps its MFC base, which
// does nothing here (no views, no frame, no undo). ─────────────────────────
class CArchive {};
class CDumpContext {};
class CObject {
public:
	virtual ~CObject() = default;
	virtual void AssertValid() const {}
	virtual void Dump(CDumpContext &) const {}
};
class CView;
class CDocument : public CObject {
public:
	virtual BOOL OnNewDocument() { DeleteContents(); return TRUE; }
	virtual BOOL OnOpenDocument(LPCTSTR) { return TRUE; }
	virtual BOOL OnSaveDocument(LPCTSTR) { return FALSE; }
	virtual void OnCloseDocument() { DeleteContents(); }
	virtual void DeleteContents() {}
	virtual void SetModifiedFlag(BOOL b = TRUE) { m_bModified = b; }
	virtual void Serialize(CArchive &) {}
	BOOL IsModified() const { return m_bModified; }
	void UpdateAllViews(CView *, LPARAM = 0, CObject * = nullptr) {}
	const CString &GetPathName() const { return m_strPathName; }
	virtual void SetPathName(LPCTSTR p, BOOL = TRUE) { m_strPathName = p; }
	const CString &GetTitle() const { return m_strTitle; }
	virtual void SetTitle(LPCTSTR t) { m_strTitle = t; }
	void OnFileSave() {}
protected:
	BOOL m_bModified = FALSE;
	CString m_strPathName, m_strTitle;
};

// ── Message-map / runtime-class macros: the document class keeps its MFC
// declarations, which mean nothing here. ───────────────────────────────────
#define DECLARE_DYNAMIC(c)
#define DECLARE_DYNCREATE(c)
#define DECLARE_SERIAL(c)
#define IMPLEMENT_DYNAMIC(c, b)
#define IMPLEMENT_DYNCREATE(c, b)
#define DECLARE_MESSAGE_MAP()
#define BEGIN_MESSAGE_MAP(c, b)
#define END_MESSAGE_MAP()
#define afx_msg
#define ON_COMMAND(id, fn)
#define ON_UPDATE_COMMAND_UI(id, fn)
#define ON_MESSAGE(id, fn)

#endif // __cplusplus
