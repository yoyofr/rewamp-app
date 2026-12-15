# Patches rewamp sur libnsfplay (vendoré tel quel, pas de sous-module)

Tous balisés `REWAMP` dans le code. À RÉAPPLIQUER après toute resynchro amont.

## 1. Vitesse de lecture (2026-10-10)

But: tempo plus rapide/lent SANS changer la hauteur. Principe: la routine
`PLAY` du NSF est appelée `speed` fois plus souvent, le CPU et l'APU gardent
leur horloge.

- `devices/CPU/nes_cpu.h/.cpp`: `rewamp_play_speed`, `rewamp_play_rate`,
  `SetPlaySpeed(speed)` (public). `Start()` divise la période de PLAY
  (`fclocks_per_frame`) par `play_rate × rewamp_play_speed` — la vitesse
  SURVIT donc à un `Reset()`. Constructeur: vitesse 1.
- `player/nsf/nsfplay.h/.cpp`: `rewamp_speed` + `RewampSetSpeed(speed)`
  (CPU, temps, relevés). `time_in_ms` avance × vitesse (Render ET Skip): il
  décide le fondu et la fin, donc il compte en temps du MORCEAU.
  `frame_render` (cadence des relevés `infobuf`, d'où viennent les notes que
  publie le greffon) = une trame de MORCEAU: sinon, à 2×, la moitié des notes
  brèves échappait au relevé. `CheckTerminal()`: la durée du fondu passée à
  `FadeStart` (qui compte en sortie) est ÷ vitesse.

Le `MULT_SPEED` d'origine (codé en dur à 256) accélérait CPU ET APU: hauteur
comprise. Il n'est pas utilisé.

## 2. Dépassement d'entier du temps (2026-10-10)

`time_in_ms += (int)(1000 * length / rate …)`: `length` est un `UINT32`,
×1000 débordait au-delà de ~97 s de SORTIE en un seul appel — un seek long
(`Skip`) laissait un temps faux, donc une fin fausse. Calcul en `double`.

Oracle: `scripts/verify_playback_speed.sh` (mode NOTES et mode longueur).

## 3. Fraction décimale des temps .m3u (2026-11-03)

`player/nsf/pls/ppls.cpp` `get_time()`: accepte `m:ss.mmm` (forme des rips
joshw/Knurek: `0:06.559`, `0:12.800`). L'amont ne lisait que l'apostrophe
NEZplug (`0:06'55`, centièmes) et s'arrêtait au point: temps ET fondu
tronqués à la seconde (fin du morceau coupée jusqu'à 999 ms).

## 4. Notes refrappées et vrai volume (2026-12-14)

But: une note refrappée à la MÊME hauteur et au MÊME volume ne changeait rien
de ce que lisent les visualiseurs (fréquence, volume) — notation, piano et
motifs la montraient comme une seule note tenue.

- `devices/devinfo.h`: `ITrackInfo::GetTrigger()` (compteur de frappes, 0 par
  défaut) et `GetLevel()` (volume réellement joué, `GetVolume()` par défaut);
  `TrackInfoBasic` porte `trigger` et `level` et reçoit un constructeur (ses
  champs n'étaient pas initialisés).
- Compteur incrémenté à l'événement matériel qui redémarre une note:
  - APU (`nes_apu.cpp`): écriture `$4003`/`$4007` (enveloppe + phase);
  - triangle / bruit (`nes_dmc.cpp`): `$400B` (rechargement du compteur
    linéaire) / `$400F` (enveloppe);
  - MMC5 (`nes_mmc5.cpp`): `$5003`/`$5007`, comme l'APU;
  - VRC6 (`nes_vrc6.cpp`): bit d'activation qui passe à 1 (remise à zéro de
    phase; une écriture de période ne redémarre rien);
  - VRC7 (`nes_vrc7.cpp`): key-on (bit 4 de `$20`-`$28`) qui passe à 1;
  - 5B (`nes_fme7.cpp`): ton activé dans le mixeur (`$07`), ou écriture de la
    forme d'enveloppe (`$0D`) pour les voies en mode enveloppe.
- `level`: sur les carrés APU/MMC5 et le bruit, `volume` vaut le REGISTRE
  (période d'enveloppe + drapeaux) quand l'enveloppe tourne — constant; `level`
  rend `envelope_counter`.
- Pas de compteur pour le FDS ni le N163: aucune de ces puces n'a d'événement
  de note (ni key-on ni remise à zéro d'enveloppe à la frappe); leur volume
  suffit, comme avant.

Le greffon (`rewamp_plugin_nsfplay.cpp`) publie `GetTrigger()` dans
`vgm_last_attack[]` et `GetLevel()` dans `vgm_last_vol[]`.
