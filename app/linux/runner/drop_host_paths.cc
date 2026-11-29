// Glisser-déposer sous flatpak: le VRAI chemin d'abord.
//
// La source d'un dépôt (Nautilus…) offre plusieurs formes: au moins
// `application/vnd.portal.filetransfer` (une clé à échanger auprès du portail)
// et `text/uri-list` (des URI file:// de l'HÔTE — la source ne sait pas que le
// destinataire est en bac à sable). GTK prend la PREMIÈRE forme de la liste du
// destinataire que la source offre, et desktop_drop 0.8.4 y met le portail en
// tête. Le portail rend alors `/run/user/<uid>/doc/<id>/<nom>`: un dossier qui
// ne contient QUE le fichier, donc un format multi-fichiers y perd ses
// compagnons (TFMX `mdat.*` + `smpl.*`, minipsf + `.psflib`…). Avant
// xdg-desktop-portal 1.19 (Ubuntu 24.04: 1.18), rien ne rend le chemin hôte
// d'un tel document (pas de GetHostPaths, pas d'attribut host-path).
//
// Le manifeste donne la LECTURE du dossier personnel et des montages: le
// chemin d'origine y est lisible tel quel. On demande donc `text/uri-list`
// d'abord, on vérifie que chaque chemin est lisible ICI, et sinon (fichier sous
// /tmp, privé dans le bac à sable…) on redemande la forme portail. Le greffon
// reçoit ensuite les données comme d'habitude: ses propres gestionnaires sont
// mis en attente et rappelés une fois la forme choisie.

#include "drop_host_paths.h"

#include <glib/gstdio.h>
#include <unistd.h>

#include <vector>

namespace {

constexpr const char* kUriList = "text/uri-list";
constexpr const char* kPortal = "application/vnd.portal.filetransfer";

struct DropState {
  std::vector<gulong> plugin_handlers;  // drag-data-received, hors les nôtres
  bool forwarding = false;              // on rappelle le greffon
  bool fell_back = false;               // la forme portail est redemandée
};

DropState g_drop;

bool offers(GdkDragContext* ctx, GdkAtom target) {
  for (GList* l = gdk_drag_context_list_targets(ctx); l != nullptr; l = l->next) {
    if (GDK_POINTER_TO_ATOM(l->data) == target) return true;
  }
  return false;
}

// Chaque URI est un fichier LOCAL lisible dans le bac à sable.
bool all_readable(GtkSelectionData* data) {
  g_auto(GStrv) uris = gtk_selection_data_get_uris(data);
  if (uris == nullptr || uris[0] == nullptr) return false;
  for (gchar** u = uris; *u != nullptr; u++) {
    g_autofree gchar* path = g_filename_from_uri(*u, nullptr, nullptr);
    if (path == nullptr || g_access(path, R_OK) != 0) return false;
  }
  return true;
}

void forward_to_plugin(GtkWidget* view, GdkDragContext* ctx, gint x, gint y,
                       GtkSelectionData* data, guint info, guint time) {
  g_drop.forwarding = true;
  for (gulong id : g_drop.plugin_handlers) g_signal_handler_unblock(view, id);
  g_signal_emit_by_name(view, "drag-data-received", ctx, x, y, data, info,
                        time);
  for (gulong id : g_drop.plugin_handlers) g_signal_handler_block(view, id);
  g_drop.forwarding = false;
}

gboolean on_drag_drop(GtkWidget* view, GdkDragContext* ctx, gint, gint,
                      guint time, gpointer) {
  g_drop.fell_back = false;
  const GdkAtom uri = gdk_atom_intern_static_string(kUriList);
  GdkAtom target = offers(ctx, uri)
                       ? uri
                       : gtk_drag_dest_find_target(view, ctx, nullptr);
  if (target == GDK_NONE) {
    gtk_drag_finish(ctx, FALSE, FALSE, time);
    return TRUE;
  }
  gtk_drag_get_data(view, ctx, target, time);
  return TRUE;
}

void on_drag_data_received(GtkWidget* view, GdkDragContext* ctx, gint x,
                           gint y, GtkSelectionData* data, guint info,
                           guint time, gpointer) {
  if (g_drop.forwarding) return;
  const GdkAtom portal = gdk_atom_intern_static_string(kPortal);
  const bool got_uris = gtk_selection_data_get_target(data) ==
                        gdk_atom_intern_static_string(kUriList);
  if (got_uris && !g_drop.fell_back && !all_readable(data) &&
      offers(ctx, portal)) {
    g_drop.fell_back = true;
    gtk_drag_get_data(view, ctx, portal, time);  // le dépôt reste ouvert
    return;
  }
  forward_to_plugin(view, ctx, x, y, data, info, time);
  gtk_drag_finish(ctx, TRUE, FALSE, time);
}

}  // namespace

void rewamp_prefer_host_paths_on_drop(GtkWidget* view) {
  if (!g_file_test("/.flatpak-info", G_FILE_TEST_EXISTS)) return;
  GtkTargetList* targets = gtk_drag_dest_get_target_list(view);
  if (targets == nullptr) return;  // pas de cible de dépôt: rien à reprendre

  // Les gestionnaires déjà branchés (desktop_drop) attendent qu'on les rappelle.
  const guint sig = g_signal_lookup("drag-data-received", GTK_TYPE_WIDGET);
  gulong id;
  while ((id = g_signal_handler_find(
              view,
              static_cast<GSignalMatchType>(G_SIGNAL_MATCH_ID |
                                            G_SIGNAL_MATCH_UNBLOCKED),
              sig, 0, nullptr, nullptr, nullptr)) != 0) {
    g_signal_handler_block(view, id);
    g_drop.plugin_handlers.push_back(id);
  }
  if (g_drop.plugin_handlers.empty()) return;

  // Sans GTK_DEST_DEFAULT_DROP: c'est NOUS qui choisissons la forme demandée
  // et qui terminons le dépôt. gtk_drag_dest_set remet la liste à zéro, d'où
  // la copie gardée et reposée.
  gtk_target_list_ref(targets);
  gtk_drag_dest_set(view,
                    static_cast<GtkDestDefaults>(GTK_DEST_DEFAULT_MOTION |
                                                 GTK_DEST_DEFAULT_HIGHLIGHT),
                    nullptr, 0, GDK_ACTION_COPY);
  gtk_drag_dest_set_target_list(view, targets);
  gtk_target_list_unref(targets);

  g_signal_connect(view, "drag-drop", G_CALLBACK(on_drag_drop), nullptr);
  g_signal_connect(view, "drag-data-received",
                   G_CALLBACK(on_drag_data_received), nullptr);
}
