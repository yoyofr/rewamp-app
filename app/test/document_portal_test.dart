// Chemins du portail Documents (flatpak): ce qui se décide sans bus — la
// reconnaissance d'un chemin du portail, la recomposition du chemin hôte pour
// un fichier et pour un DOSSIER partagé, et le décodage de la réponse `ay`.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/document_portal.dart';

void main() {
  test('un fichier du portail: id + nom, rien après', () {
    final d = splitPortalPath('/run/user/1000/doc/53e6c976/mdat.turricanintro')!;
    expect(d.id, '53e6c976');
    expect(d.name, 'mdat.turricanintro');
    expect(d.rest, '');
    expect(hostPathFor(d, '/home/u/Downloads/mdat.turricanintro'),
        '/home/u/Downloads/mdat.turricanintro');
  });

  test('un DOSSIER partagé: la suite du chemin se recolle au dossier hôte', () {
    final d = splitPortalPath('/run/user/1000/doc/ab12/Amiga/TFMX/mdat.x')!;
    expect(d.name, 'Amiga');
    expect(d.rest, 'TFMX/mdat.x');
    expect(hostPathFor(d, '/media/disk/Amiga'), '/media/disk/Amiga/TFMX/mdat.x');
  });

  test('le point de montage /run/flatpak/doc est reconnu aussi', () {
    expect(splitPortalPath('/run/flatpak/doc/ab12/a.mod')?.id, 'ab12');
  });

  test('un chemin ordinaire n\'est pas un chemin du portail', () {
    expect(splitPortalPath('/home/u/Downloads/a.mod'), isNull);
    expect(splitPortalPath('/run/user/1000/doc/ab12'), isNull);
    expect(splitPortalPath('/run/user/1000/docs/ab12/a.mod'), isNull);
  });

  test('réponse `ay`: NUL final retiré, UTF-8 décodé, vide = rien', () {
    expect(decodeHostPathBytes([...utf8.encode('/home/u/千菜.mod'), 0]),
        '/home/u/千菜.mod');
    expect(decodeHostPathBytes(utf8.encode('/a')), '/a');
    expect(decodeHostPathBytes([0]), isNull);
    expect(decodeHostPathBytes([0xff, 0xfe]), isNull);
  });
}
