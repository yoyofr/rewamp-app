#include <flutter/runtime_effect.glsl>

// Launch-intro effect: "Wobble" — the Amiga sine-scroller distortion: the
// whole lockup cut into thin horizontal bands, each pushed sideways by a sine
// that travels down the logo, over three copper bars. At the end the bands
// unzip in slats, alternately to the left and to the right.
//
// Amplitude, bars and unzip all start at 0, so frame 0 is the flat sun over
// kBg (invariant 1).
//
// Timeline (uProgress 0..1, ~3.6s):
//   0.00        sun only over kBg (invariant 1)
//   0.02..0.14  the wordmark+EQ band rises into place
//   0.06..0.40  the wobble swells; the copper bars fade up
//   0.40..0.62  full swing, the wave speeding up
//   0.60..0.92  the bands unzip out of the screen
//   0.82..1.00  shared dissolve to transparent (invariant 2)
//
// Uniform/texture contract + invariants: see splash_common.glsl.
#include "splash_common.glsl"

const float kRevealA = 0.02;
const float kRevealB = 0.14;
const float kRise    = 0.05;   // wordmark slide, in logo-UV — matches raster
const float kBands   = 96.0;   // bands across the logo height

// A copper bar: a bright core, a soft falloff, its own colour.
vec3 bar(float y, float c, float hw, vec3 col) {
    float d = abs(y - c) / hw;
    return col * (1.0 - smoothstep(0.0, 1.0, d)) * (0.55 + 0.45 * (1.0 - d * d));
}

void main() {
    vec2  fc = FlutterFragCoord().xy;
    float p  = uProgress;
    float w  = uLogoRect.z;
    vec3  base = kBg;

    float dir   = uSeed < 0.5 ? 1.0 : -1.0;
    float amp   = smoothstep(0.06, 0.40, p);
    float unzip = smoothstep(0.60, 0.92, p);
    float t     = p * (9.0 + 5.0 * p) + uSeed * 6.2831853;

    // Copper bars, behind everything.
    if (amp > 0.0) {
        float h  = uSize.y;
        float hw = w * 0.07;
        vec3 c = bar(fc.y, uSunPos.y + h * 0.30 * sin(t * 0.55),        hw, vec3(0.95, 0.22, 0.60))
               + bar(fc.y, uSunPos.y + h * 0.30 * sin(t * 0.55 + 2.1),  hw, vec3(0.45, 0.25, 0.95))
               + bar(fc.y, uSunPos.y + h * 0.30 * sin(t * 0.55 + 4.2),  hw, vec3(0.25, 0.65, 0.95));
        base = mix(kBg, kBg + c, amp * 0.55 * (1.0 - unzip));
    }

    // The band this row belongs to, and how far it is pushed.
    float bandH = uLogoRect.w / kBands;
    float b     = floor((fc.y - uLogoRect.y) / bandH);
    // About one and a half waves over the lockup: a swing, not a shredder.
    float off   = amp * w * 0.07 * sin(b * 0.10 * dir + t)
                + amp * w * 0.012 * sin(b * 0.31 - t * 1.7);
    // Unzip by SLATS of six bands: band by band reads as noise.
    float side  = mod(floor(b / 6.0), 2.0) < 1.0 ? -1.0 : 1.0;
    off += side * unzip * unzip * (uSize.x * 0.75 + w);

    vec2 luv = (fc - uLogoRect.xy - vec2(off, 0.0)) / uLogoRect.zw;
    if (luv.x >= 0.0 && luv.x <= 1.0 && luv.y >= 0.0 && luv.y <= 1.0) {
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
