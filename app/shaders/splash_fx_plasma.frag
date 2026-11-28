#include <flutter/runtime_effect.glsl>

// Launch-intro effect: "Plasma" — the sine plasma every 16-bit demo opened
// with, spreading out of the sun.
//
// The plasma is a DISC that grows from the sun's centre: its radius is 0 at
// uProgress == 0, so frame 0 is the flat sun over kBg with no special case
// (invariant 1). The lockup stays on top the whole way, the plasma is the
// stage behind it.
//
// Timeline (uProgress 0..1, ~3.8s):
//   0.00        sun only over kBg (invariant 1)
//   0.02..0.14  the wordmark+EQ band rises into place
//   0.06..0.50  the plasma disc opens from the sun to past the screen corners
//   0.06..1.00  the field flows, its palette cycling
//   0.82..1.00  shared dissolve to transparent (invariant 2)
//
// Uniform/texture contract + invariants: see splash_common.glsl.
#include "splash_common.glsl"

const float kRevealA = 0.02;
const float kRevealB = 0.14;
const float kRise    = 0.05;   // wordmark slide, in logo-UV — matches raster
const float kFlow    = 9.0;    // field phase travelled over the whole intro
const float kCell    = 3.0;    // chunky "low-res" cells, in logical px

// Brand palette walked by the field: deep violet, magenta, orange, a cool
// cyan accent — a cosine palette would wander through greens the logo has none of.
vec3 palette(float t) {
    t = fract(t) * 4.0;
    vec3 a = vec3(0.16, 0.05, 0.30);
    vec3 b = vec3(0.92, 0.16, 0.56);
    vec3 c = vec3(1.00, 0.55, 0.18);
    vec3 d = vec3(0.20, 0.55, 0.85);
    float f = fract(t);
    f = f * f * (3.0 - 2.0 * f);
    if (t < 1.0) return mix(a, b, f);
    if (t < 2.0) return mix(b, c, f);
    if (t < 3.0) return mix(c, d, f);
    return mix(d, a, f);
}

void main() {
    vec2  fc = FlutterFragCoord().xy;
    float p  = uProgress;
    vec3  base = kBg;

    // The disc: radius in logo widths, reaching past any screen corner.
    float open = smoothstep(0.06, 0.50, p);
    float far  = length(uSize) / uLogoRect.z;
    float rad  = open * open * (far + 0.3);
    float d    = distance(fc, uSunPos) / uLogoRect.z;
    float in_  = 1.0 - smoothstep(rad - 0.10, rad, d);
    if (open > 0.0 && in_ > 0.0) {
        // Cells, so the field has the grain of a chunky-pixel screen.
        vec2  q = (floor(fc / kCell) + 0.5) * kCell;
        vec2  u = (q - uSunPos) / uLogoRect.z;
        float t = p * kFlow + uSeed * 6.2831853;
        float v = sin(u.x * 3.1 + t)
                + sin(u.y * 2.3 - t * 1.3)
                + sin((u.x + u.y) * 1.9 + t * 0.7)
                + sin(length(u + 0.6 * vec2(sin(t * 0.5), cos(t * 0.4))) * 4.3 - t * 1.7);
        vec3 col = palette(v * 0.125 + p * 0.6 + uSeed);
        // A bright rim on the opening edge, like a shock front.
        float rim = smoothstep(rad - 0.10, rad - 0.02, d) * (1.0 - smoothstep(0.42, 0.52, p));
        col += vec3(1.0, 0.6, 0.85) * rim * 0.6;
        // Keep the stage darker than the lockup it carries.
        base = mix(kBg, col * 0.78, in_);
    }

    // The lockup on top; a soft dark pool under it keeps the wordmark readable.
    vec2 luv = (fc - uLogoRect.xy) / uLogoRect.zw;
    if (luv.x >= 0.0 && luv.x <= 1.0 && luv.y >= 0.0 && luv.y <= 1.0) {
        // Computed over the whole box, not just the wordmark band: cut at
        // kSplit it showed a straight edge under the sun.
        float pool = open * (1.0 - smoothstep(0.0, 0.5, abs(luv.x - 0.5)))
                   * (1.0 - smoothstep(0.03, 0.14, abs(luv.y - 0.64)));
        base = mix(base, kBg, pool * 0.6);
        float reveal = smoothstep(kRevealA, kRevealB, p);
        vec2  s    = luv;
        float band = 1.0;
        if (luv.y > kSplit) {
            s.y += (1.0 - reveal) * kRise;
            band = reveal;
        }
        vec4 tex = texture(uTexLogo, s);   // premultiplied
        base = base * (1.0 - tex.a * band) + tex.rgb * band;
    }

    float outA = dissolveAlpha(p);
    fragColor = vec4(base * outA, outA);   // frame 0: disc radius 0 = the sun
}
