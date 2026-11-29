// Sous FLATPAK, un fichier qui arrive par le sélecteur, le glisser-déposer ou
// « Ouvrir avec » n'a pas son vrai chemin: le portail Documents le remplace
// par `/run/user/<uid>/doc/<id>/<nom>`, un dossier qui ne contient QUE ce
// fichier. Un format multi-fichiers y perd ses compagnons (TFMX
// `mdat.*` + `smpl.*`, minipsf + `.psflib`…): mesuré le 2026-11-29 sur la VM,
// `mdat.turricanintro` déposé depuis ~/Downloads, « score died », rien ne joue.
//
// Le portail sait rendre le chemin HÔTE (`GetHostPaths`, interface version 5,
// appelable dans le bac à sable pour un document que l'app peut lire), et le
// manifeste donne la LECTURE du dossier personnel et des montages: le vrai
// chemin est donc lisible, compagnons compris. On le prend quand il existe
// vraiment dans le bac à sable, sinon on garde le chemin du portail (un fichier
// hors de `home`/`/media`/`/mnt` reste lisible seul, comme avant).
//
// Hors flatpak (AppImage, macOS, Windows…), rien ne change.

import 'dart:convert';
import 'dart:io';

import 'package:dbus/dbus.dart';
import 'package:flutter/foundation.dart' show debugPrint, visibleForTesting;

/// Un chemin du portail Documents, découpé: l'id du document, le nom qu'il
/// expose, et ce qui suit dans un DOSSIER partagé (vide pour un fichier).
typedef PortalDocPath = ({String id, String name, String rest});

final RegExp _docPath =
    RegExp(r'^/run/(?:user/\d+|flatpak)/doc/([^/]+)/([^/]+)(?:/(.*))?$');

@visibleForTesting
PortalDocPath? splitPortalPath(String path) {
  final m = _docPath.firstMatch(path);
  if (m == null) return null;
  return (id: m.group(1)!, name: m.group(2)!, rest: m.group(3) ?? '');
}

/// Le chemin hôte d'un chemin du portail, connaissant le chemin hôte de son
/// DOCUMENT (le fichier, ou le dossier partagé).
@visibleForTesting
String hostPathFor(PortalDocPath doc, String documentHostPath) =>
    doc.rest.isEmpty ? documentHostPath : '$documentHostPath/${doc.rest}';

/// La valeur `ay` de `GetHostPaths`: un chemin en octets, souvent terminé par
/// un NUL.
@visibleForTesting
String? decodeHostPathBytes(List<int> bytes) {
  var end = bytes.length;
  while (end > 0 && bytes[end - 1] == 0) {
    end--;
  }
  if (end == 0) return null;
  try {
    return utf8.decode(bytes.sublist(0, end));
  } on FormatException {
    return null;
  }
}

final bool _inFlatpak = File('/.flatpak-info').existsSync();

/// [paths] avec chaque chemin du portail remplacé par son chemin hôte quand
/// celui-ci est lisible ici. Ne lève jamais: au pire, la liste telle quelle.
Future<List<String>> resolvePortalPaths(List<String> paths) async {
  if (!_inFlatpak) return paths;
  final docs = <String, PortalDocPath>{};
  for (final path in paths) {
    final d = splitPortalPath(path);
    if (d != null) docs[path] = d;
  }
  if (docs.isEmpty) return paths;

  final hostOfId = <String, String>{};
  DBusClient? client;
  try {
    client = DBusClient.session();
    final reply = await DBusRemoteObject(
      client,
      name: 'org.freedesktop.portal.Documents',
      path: DBusObjectPath('/org/freedesktop/portal/documents'),
    ).callMethod(
      'org.freedesktop.portal.Documents',
      'GetHostPaths',
      [DBusArray.string({for (final d in docs.values) d.id})],
      replySignature: DBusSignature('a{say}'),
    );
    final map = reply.values.first as DBusDict;
    map.children.forEach((k, v) {
      final host = decodeHostPathBytes((v as DBusArray)
          .children
          .map((b) => (b as DBusByte).value)
          .toList());
      if (host != null) hostOfId[(k as DBusString).value] = host;
    });
  } catch (e) {
    debugPrint('[portal] GetHostPaths: $e');
    return paths;
  } finally {
    try {
      await client?.close();
    } catch (_) {}
  }

  return [
    for (final path in paths)
      _readableHost(path, docs[path], hostOfId) ?? path,
  ];
}

/// Le chemin hôte de [path] s'il est connu ET présent dans le bac à sable.
String? _readableHost(
    String path, PortalDocPath? doc, Map<String, String> hostOfId) {
  if (doc == null) return null;
  final docHost = hostOfId[doc.id];
  if (docHost == null) return null;
  final host = hostPathFor(doc, docHost);
  if (FileSystemEntity.typeSync(host) == FileSystemEntityType.notFound) {
    return null;
  }
  debugPrint('[portal] $path → $host');
  return host;
}

/// Une seule valeur: voir [resolvePortalPaths].
Future<String> resolvePortalPath(String path) async =>
    (await resolvePortalPaths([path])).first;
