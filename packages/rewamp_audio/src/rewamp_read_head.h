/* rewamp_read_head.h — a scope read head that scrolls, whatever the size of
 * the audio callbacks.
 *
 * The scopes read a window ending at a position the AUDIO CALLBACK advances:
 * the waveform write head, or the consumer (heard) frame. It moves in
 * device-sized bursts. On Android the media profile (needed for the system
 * effects, e.g. Dolby Atmos) delivers ~2000 frames per callback, ~45 ms: read
 * at the raw position, the window jumped ~22 times a second however fast the
 * scope was drawn — a scope "below 30 fps" on a 60/120 Hz screen.
 *
 * The head follows the position with wall-clock time, at the rate the
 * position really advances, and never passes it: the window trails the
 * freshest data by about one burst (less than what the output buffer itself
 * holds back), and scrolls continuously in between.
 *
 * The rate is measured over a WINDOW of time (≥ 1 s), never per read: a
 * per-read estimate only sees the reads that caught a burst and overestimates
 * the rate by the ratio of burst to frame period (×3 at 45 ms vs 16 ms), which
 * makes the head catch up with the position and jump with it again. Even over
 * a window the estimate is off by up to a burst, so the head also STEERS: it
 * aims at trailing the position by one burst and closes the gap gently —
 * without that it drifted to the lag bound (too slow) or caught up and
 * stalled at every burst (too fast).
 *
 * Any number of reads per frame is fine (one per voice): each read advances
 * the head by the time elapsed since the previous one.
 *
 * Header-only: a tracker is a static struct in the file that reads.
 */
#ifndef REWAMP_READ_HEAD_H
#define REWAMP_READ_HEAD_H

#include <stdint.h>
#include <time.h>

typedef struct {
    double  head;        /* smoothed position (frames) */
    double  rate;        /* frames per second, 0 = not measured yet */
    double  lastT;       /* time of the previous read, 0 = never */
    int64_t lastPos;     /* position at the previous read */
    double  anchorT;     /* rate measurement window start */
    int64_t anchorPos;
    double  movedT;      /* last time the position advanced */
    double  burst;       /* typical position step (frames), 0 = unknown */
} RewampReadHead;

static inline double rewamp_read_head_now(void) {
    struct timespec ts;
#ifdef _WIN32
    timespec_get(&ts, TIME_UTC);          /* MSVC has no clock_gettime */
#else
    clock_gettime(CLOCK_MONOTONIC, &ts);  /* Android NDK lacks timespec_get */
#endif
    return (double)ts.tv_sec + (double)ts.tv_nsec * 1e-9;
}

/* Returns the position to read up to, given the raw position `pos`, never
 * more than `pos` and never more than `maxLag` behind it. */
static inline int64_t rewamp_read_head_follow(RewampReadHead* h, int64_t pos,
                                              int64_t maxLag) {
    const double now = rewamp_read_head_now();
    const int fresh = h->lastT == 0.0;
    const double dt = fresh ? 0.0 : now - h->lastT;

    /* Snap: first read, position went back (seek, new track), long gap
     * between reads (scope hidden), or position frozen for a while (pause):
     * the measurement restarts from here. */
    if (fresh || pos < h->lastPos || dt > 0.5 ||
        (pos == h->lastPos && now - h->movedT > 0.5)) {
        h->head = (double)pos;
        h->anchorT = now; h->anchorPos = pos;
        if (pos != h->lastPos || fresh) h->movedT = now;
        h->lastT = now; h->lastPos = pos;
        return pos;
    }

    if (pos != h->lastPos) {
        const double step = (double)(pos - h->lastPos);
        h->burst = h->burst > 0.0 ? h->burst * 0.9 + step * 0.1 : step;
        h->movedT = now;
    }
    /* Rate over a window, so bursts average out. */
    if (now - h->anchorT >= 1.0) {
        const double r = (double)(pos - h->anchorPos) / (now - h->anchorT);
        if (r > 0.0) h->rate = h->rate > 0.0 ? h->rate * 0.7 + r * 0.3 : r;
        h->anchorT = now; h->anchorPos = pos;
    }
    h->lastT = now; h->lastPos = pos;

    if (h->rate <= 0.0) {                                   /* not measured yet */
        const double t = now - h->anchorT;
        if (t < 0.1 || pos == h->anchorPos) { h->head = (double)pos; return pos; }
        h->rate = (double)(pos - h->anchorPos) / t;        /* rough first guess */
    }
    /* Steer toward a mean lag of 3/4 of a burst. The lag saws between its
     * low point and one burst more (the position jumps a burst at once), so
     * this keeps a quarter-burst margin before the head would catch up and
     * stall, and the peak under two bursts. Gain 4 s⁻¹ (half a gap closed in
     * ~0.17 s): measured with 2000-frame bursts read at 60 Hz, speed within
     * ±6 % of real time and the lag never at the bound; at 2 s⁻¹ it still
     * reached the bound a few times a second. */
    const double lag = (double)pos - h->head;
    double speed = h->rate + (lag - 0.75 * h->burst) * 4.0;
    if (speed < 0.0) speed = 0.0;
    h->head += dt * speed;
    if (h->head > (double)pos) h->head = (double)pos;                     /* never ahead */
    if ((double)pos - h->head > (double)maxLag) h->head = (double)(pos - maxLag);
    return (int64_t)h->head;
}

#endif /* REWAMP_READ_HEAD_H */
