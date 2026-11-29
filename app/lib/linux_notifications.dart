// Notification de changement de piste sous LINUX, par l'interface standard du
// bureau (`org.freedesktop.Notifications`, via D-Bus).
//
// Même rôle que le canal `rewamp/notify` de l'AppDelegate macOS — mêmes
// données, même réglage (`notifyTrackChange`, désactivé par défaut), même
// déclencheur (`PlayerController._notifyTrackChange`, 1,5 s après le
// chargement pour laisser la pochette arriver).
//
// Deux indications qui font la différence avec une notification naïve:
//
//   * `replaces_id` — chaque piste REMPLACE la notification de la précédente
//     au lieu de s'empiler. Des sous-chansons de jeu durent souvent trente
//     secondes: sans ça, une pile de bulles en quelques minutes.
//   * `transient` — la notification n'est PAS conservée dans l'historique du
//     bureau. Une annonce de piste passée n'a plus rien à dire.
//
// SOUS FLATPAK, le PORTAIL (`org.freedesktop.portal.Notification`) au lieu du
// serveur: la revue Flathub refuse `--talk-name=org.freedesktop.Notifications`
// (2026-11-29). Mêmes deux propriétés par d'autres moyens: un `id` FIXE
// remplace la notification précédente, et `display-hint: transient` (portail
// v2) la garde hors de l'historique. La pochette part en OCTETS (GIcon
// sérialisé `('bytes', ay)`): le bureau, hors du bac à sable, ne lirait pas
// un chemin de l'app. L'AppImage garde le serveur direct.

import 'dart:io';

import 'package:dbus/dbus.dart';
import 'package:flutter/foundation.dart' show debugPrint, visibleForTesting;

class LinuxTrackNotifier {
  LinuxTrackNotifier._();

  static DBusClient? _client;

  /// Dans un bac à sable flatpak (fichier posé par flatpak lui-même).
  static final bool _inFlatpak = File('/.flatpak-info').existsSync();

  /// Version du portail, lue une fois (0 = illisible: on reste en v1).
  static int? _portalVersion;

  /// Au-delà, la pochette n'est pas envoyée (elle traverse le bus).
  static const _maxIconBytes = 512 * 1024;

  /// L'identifiant de la DERNIÈRE notification montrée, rendu par le serveur:
  /// on le lui repasse pour qu'il la remplace.
  static int _lastId = 0;

  /// Les arguments de `Notify`, construits à part pour être TESTÉS: c'est là
  /// que se jouent l'échappement du texte et les indications.
  @visibleForTesting
  static List<DBusValue> notifyArgs({
    required String title,
    required String body,
    String? imagePath,
    int replacesId = 0,
  }) =>
      [
        const DBusString('Rewamp'), // app_name
        DBusUint32(replacesId),
        // Nom d'icône du thème: celle que le flatpak et l'AppImage installent.
        const DBusString('app.rewamp.Rewamp'),
        DBusString(title),
        // ⚠️ Le corps accepte un balisage minimal (spec `body-markup`), le
        // titre non. Un artiste « Tom & Jerry » passerait sinon pour une
        // entité mal formée — et GNOME rejette alors TOUT le corps.
        DBusString(escapeMarkup(body)),
        DBusArray.string(const []), // actions: aucune
        DBusDict.stringVariant({
          'desktop-entry': const DBusString('app.rewamp.Rewamp'),
          'transient': const DBusBoolean(true),
          if (imagePath != null && imagePath.isNotEmpty)
            'image-path': DBusString(Uri.file(imagePath).toString()),
        }),
        const DBusInt32(-1), // délai: celui du serveur
      ];

  @visibleForTesting
  static String escapeMarkup(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');

  /// Les arguments de `AddNotification` du portail: un id FIXE (la piste
  /// suivante remplace), titre, corps (texte BRUT: le portail n'a pas de
  /// balisage), pochette en octets, `transient` si le portail le connaît.
  @visibleForTesting
  static List<DBusValue> portalArgs({
    required String title,
    required String body,
    List<int>? iconBytes,
    int portalVersion = 1,
  }) =>
      [
        const DBusString('track'),
        DBusDict.stringVariant({
          'title': DBusString(title),
          'body': DBusString(body),
          'icon': iconBytes != null && iconBytes.isNotEmpty
              ? DBusStruct([
                  const DBusString('bytes'),
                  DBusVariant(DBusArray.byte(iconBytes)),
                ])
              : DBusStruct([
                  const DBusString('themed'),
                  DBusVariant(DBusArray.string(const ['app.rewamp.Rewamp'])),
                ]),
          if (portalVersion >= 2)
            'display-hint': DBusArray.string(const ['transient']),
        }),
      ];

  /// Montre (ou remplace) la notification. Ne lève JAMAIS: un serveur de
  /// notifications absent ou refusant ne doit pas toucher à la lecture.
  static Future<void> show({
    required String title,
    required String body,
    String? imagePath,
  }) async {
    try {
      final client = _client ??= DBusClient.session();
      if (_inFlatpak) {
        await _showPortal(client, title, body, imagePath);
        return;
      }
      final reply = await DBusRemoteObject(
        client,
        name: 'org.freedesktop.Notifications',
        path: DBusObjectPath('/org/freedesktop/Notifications'),
      ).callMethod(
        'org.freedesktop.Notifications',
        'Notify',
        notifyArgs(
            title: title, body: body, imagePath: imagePath, replacesId: _lastId),
        replySignature: DBusSignature('u'),
      );
      _lastId = (reply.values.first as DBusUint32).value;
    } catch (e) {
      debugPrint('[notify] Linux: $e');
    }
  }

  static Future<void> _showPortal(
      DBusClient client, String title, String body, String? imagePath) async {
    const iface = 'org.freedesktop.portal.Notification';
    final portal = DBusRemoteObject(
      client,
      name: 'org.freedesktop.portal.Desktop',
      path: DBusObjectPath('/org/freedesktop/portal/desktop'),
    );
    if (_portalVersion == null) {
      try {
        final v = await portal.getProperty(iface, 'version',
            signature: DBusSignature('u'));
        _portalVersion = (v as DBusUint32).value;
      } catch (_) {
        _portalVersion = 0;
      }
    }
    List<int>? icon;
    if (imagePath != null && imagePath.isNotEmpty) {
      try {
        final f = File(imagePath);
        if (await f.length() <= _maxIconBytes) icon = await f.readAsBytes();
      } catch (_) {}
    }
    await portal.callMethod(
      iface,
      'AddNotification',
      portalArgs(
          title: title,
          body: body,
          iconBytes: icon,
          portalVersion: _portalVersion!),
      replySignature: DBusSignature(''),
    );
  }
}
