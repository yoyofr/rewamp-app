#ifndef REWAMP_WAVEFORM_H
#define REWAMP_WAVEFORM_H

#include <stdint.h>

/* C linkage for the C++ translation units that read the ring (the projectM
 * renderer does). Without it the declarations mangle and the link fails against
 * rewamp_audio.c - the same trap, mirrored, as the FFI exports. */
#ifdef __cplusplus
extern "C" {
#endif

/* Ring buffer size in stereo frames — must be a power of two. L'oscilloscope
 * stéréo cherche son alignement par corrélation (le même que celui des voies)
 * sur 1700 échantillons EN PLUS des 512 affichés, le tout derrière un retard de
 * lecture jusqu'à REWAMP_WAVEFORM_MAX_LAG et la latence de sortie jusqu'à
 * REWAMP_WAVEFORM_MAX_LATENCY: 2048 ne couvrait pas les trois premiers, 8192
 * pas la latence. */
#define REWAMP_WAVEFORM_FRAMES 16384

/* Retard maximal de la tête de lecture lissée sur la tête d'écriture
 * (rewamp_get_waveform, rewamp_read_head.h). C'est une BORNE, pas le retard
 * réel: la tête suit l'écriture à moins d'un paquet de rappel audio près. Elle
 * doit donc dépasser le plus gros paquet — ~2000 trames sous Android en profil
 * « musique » (1.3.1); à 1024, la tête y était recalée à chaque paquet et
 * l'oscilloscope sautait de nouveau. 4096 + la fenêtre de corrélation (1700)
 * + l'affichage (512) tiennent dans FRAMES. */
#define REWAMP_WAVEFORM_MAX_LAG 4096

/* Latence de sortie retirée en plus (rewamp_output_latency_seconds, Android en
 * profil « musique »: ~0,1 s et plus) pour que la fenêtre finisse sur ce qu'on
 * ENTEND. FRAMES passe de 8192 à 16384 pour la loger: 4096 + 8192 + 1700 + 512
 * tiennent dans l'anneau. */
#define REWAMP_WAVEFORM_MAX_LATENCY 8192

/*
 * Called from the audio thread (ds_read) each time the decoder produces PCM.
 * stereo_pcm is interleaved float32 L/R; frame_count is the number of frames.
 * No locking: a torn read during oscilloscope update is visually imperceptible.
 */
void rewamp_waveform_write(const float* pcm, uint64_t frame_count, int channels);

/* Per-voice scope fallback: read last `n` samples of one stereo channel
 * (0=left, 1=right) of the main output as 8-bit signed. Returns count written. */
int rewamp_waveform_read_i8(int channel, int8_t* out, int n);

/* Monotonic write head of the main waveform ring (for scope-fallback updates). */
int64_t rewamp_waveform_pos(void);

#ifdef __cplusplus
}
#endif

#endif /* REWAMP_WAVEFORM_H */
