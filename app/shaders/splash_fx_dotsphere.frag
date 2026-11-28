#include <flutter/runtime_effect.glsl>

// Launch-intro effect: "Dot sphere" — a sphere of points spinning around the sun, then
// flown through as it inflates into a tunnel.
// HYBRID: the geometry is drawn by its overlay in splash_fx_overlays.dart, and
// so is the SUN — the overlay paints the far half, then the sun band, then the
// near half, so the object passes both behind and in front of it. This shader
// therefore paints only the backdrop and the wordmark band, NEVER the sun.
//
// Frame 0: backdrop at 0, wordmark band unrevealed, the overlay draws the sun
// alone (invariant 1). Progress 1: shared dissolve (invariant 2).
//
// Timeline (uProgress 0..1, ~4.0s): see the overlay.
//
// Uniform/texture contract + invariants: see splash_common.glsl.
#include "splash_common.glsl"

const float kRevealA = 0.02;
const float kRevealB = 0.14;
const float kRise    = 0.05;   // wordmark slide, in logo-UV — matches raster

void main() {
    vec2  fc = FlutterFragCoord().xy;
    float p  = uProgress;
    float w  = uLogoRect.z;
    vec3  base = kBg;
    float fx = smoothstep(0.04, 0.30, p) * (1.0 - smoothstep(0.70, 0.95, p));

    // A cold halo around the sphere.
    if (fx > 0.0) {
        float d = length(fc - uSunPos) / w;
        base += vec3(0.06, 0.10, 0.30) * exp(-d * d * 2.2) * fx;
    }

    // The wordmark band only — the sun belongs to the overlay.
    vec2 luv = (fc - uLogoRect.xy) / uLogoRect.zw;
    if (luv.x >= 0.0 && luv.x <= 1.0 && luv.y > kSplit && luv.y <= 1.0) {
        float reveal = smoothstep(kRevealA, kRevealB, p);
        vec2  s = luv;
        s.y += (1.0 - reveal) * kRise;
        vec4 tex = texture(uTexLogo, s);   // premultiplied
        base = base * (1.0 - tex.a * reveal) + tex.rgb * reveal;
    }

    float outA = dissolveAlpha(p);
    fragColor = vec4(base * outA, outA);
}
