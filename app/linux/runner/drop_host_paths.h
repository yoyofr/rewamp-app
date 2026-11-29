#ifndef RUNNER_DROP_HOST_PATHS_H_
#define RUNNER_DROP_HOST_PATHS_H_

#include <gtk/gtk.h>

// Sous flatpak: un fichier déposé arrive par son VRAI chemin (text/uri-list)
// plutôt que par le portail de transfert, qui le cache derrière
// /run/user/<uid>/doc/<id>/ (dossier qui ne contient QUE lui). Le portail
// reste le repli quand un chemin n'est pas lisible dans le bac à sable.
// À appeler APRÈS fl_register_plugins (desktop_drop doit être branché).
// Sans effet hors flatpak.
void rewamp_prefer_host_paths_on_drop(GtkWidget* view);

#endif  // RUNNER_DROP_HOST_PATHS_H_
