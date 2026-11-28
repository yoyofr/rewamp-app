#include <flutter/runtime_effect.glsl>

// Launch-intro effect: "Interference" — two sets of concentric rings sliding
// over each other, XORed: the moiré circles of the Amiga era.
//
// Both ring centres start ON the sun and drift apart, and the pattern fades up
// from nothing, so frame 0 is the flat sun over kBg (invariant 1).
//
// Timeline (uProgress 0..1, ~3.8s):
//   0.00        sun only over kBg (invariant 1)
//   0.02..0.14  the wordmark+EQ band rises into place
//   0.05..0.22  the rings fade up, the two centres still together
//   0.10..1.00  the centres orbit apart: the interference fringes sweep
//   0.82..1.00  shared dissolve to transparent (invariant 2)
//
// Uniform/texture contract + invariants: see splash_common.glsl.
#include "splash_common.glsl"

const float kRevealA = 0.02;
const float kRevealB = 0.14;
const float kRise    = 0.05;   // wordmark slide, in logo-UV — matches raster
const float kRing = 0.085;  // ring period, in logo widths

// One ring set: +1 / -1 by ring parity, softened over about a pixel so the
// edges do not crawl. q is in logo widths, px one pixel in the same unit.
float rings(vec2 q, float phase, float px) {
    float r = length(q) / kRing - phase;
    float d = abs(fract(r) - 0.5);                    // 0 at an edge... of half-period
    float e = smoothstep(0.0, px / kRing * 1.5, 0.25 - abs(d - 0.25));
    float s = fract(r) < 0.5 ? 1.0 : -1.0;
    return s * e;
}

void main() {
    vec2  fc = FlutterFragCoord().xy;
    float p  = uProgress;
    float w  = uLogoRect.z;
    vec3  base = kBg;

    float fx = smoothstep(0.05, 0.22, p);
    if (fx > 0.0) {
        float dir = uSeed < 0.5 ? 1.0 : -1.0;
        vec2  c   = (fc - uSunPos) / w;
        float px  = 1.0 / w;
        float sep = smoothstep(0.10, 0.75, p);        // how far apart the centres are
        float t   = p * 5.0 + uSeed * 6.2831853;
        vec2  o1  = sep * vec2(0.55 * cos(t * dir), 0.80 * sin(t * 0.8));
        vec2  o2  = sep * vec2(0.60 * cos(t * 0.7 + 2.1), 0.70 * sin(t * dir * 1.1 + 1.0));
        // The rings also breathe outward, so even the still start is alive.
        float a = rings(c - o1, p * 4.0, px);
        float b = rings(c + o2, p * 2.5, px);
        float x = 0.5 - 0.5 * a * b;                  // soft XOR, 0..1

        float far = length(c);
        vec3 lo = vec3(0.13, 0.05, 0.22);
        vec3 hi = mix(vec3(0.95, 0.18, 0.58), vec3(0.30, 0.50, 0.95),
                      smoothstep(0.4, 2.2, far));
        vec3 col = mix(lo, hi, x);
        base = mix(kBg, col, fx * 0.9);
    }

    // The lockup on top; a soft dark pool under the wordmark keeps it readable.
    vec2 luv = (fc - uLogoRect.xy) / uLogoRect.zw;
    if (luv.x >= 0.0 && luv.x <= 1.0 && luv.y >= 0.0 && luv.y <= 1.0) {
        float pool = fx * (1.0 - smoothstep(0.0, 0.5, abs(luv.x - 0.5)))
                   * (1.0 - smoothstep(0.03, 0.14, abs(luv.y - 0.64)));
        base = mix(base, kBg, pool * 0.65);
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
    fragColor = vec4(base * outA, outA);
}
