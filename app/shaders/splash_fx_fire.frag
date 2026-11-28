#include <flutter/runtime_effect.glsl>

// Launch-intro effect: "Fire" — the chunky demo fire, rising from the bottom
// edge until the lockup stands in it.
//
// The flame HEIGHT is the animated quantity: negative at uProgress == 0 (the
// fire is below the screen), so frame 0 is the flat sun over kBg with no
// special case (invariant 1).
//
// Timeline (uProgress 0..1, ~3.8s):
//   0.00        sun only over kBg (invariant 1)
//   0.02..0.14  the wordmark+EQ band rises into place
//   0.05..0.55  the fire climbs from the bottom edge to under the wordmark
//   0.05..1.00  the flames churn upward; tongues lick past the sun
//   0.82..1.00  shared dissolve to transparent (invariant 2)
//
// Uniform/texture contract + invariants: see splash_common.glsl.
#include "splash_common.glsl"

const float kRevealA = 0.02;
const float kRevealB = 0.14;
const float kRise    = 0.05;   // wordmark slide, in logo-UV — matches raster
const float kCell = 4.0;   // fire "pixels", in logical px
const float kTop  = 0.70;  // where the body of the fire settles, logo-UV y

float vnoise(vec2 q) {
    vec2 i = floor(q), f = fract(q);
    f = f * f * (3.0 - 2.0 * f);
    float a = hash22(i).x, b = hash22(i + vec2(1.0, 0.0)).x;
    float c = hash22(i + vec2(0.0, 1.0)).x, d = hash22(i + vec2(1.0, 1.0)).x;
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

// Heat 0..1 to colour. The cold end leans to the brand magenta rather than to
// a plain red, so the fire belongs to the logo standing in it.
vec3 fireColour(float h) {
    vec3 c = mix(vec3(0.0), vec3(0.62, 0.06, 0.30), smoothstep(0.0, 0.30, h));
    c = mix(c, vec3(1.0, 0.36, 0.10), smoothstep(0.25, 0.58, h));
    c = mix(c, vec3(1.0, 0.86, 0.36), smoothstep(0.55, 0.85, h));
    return mix(c, vec3(1.0, 0.98, 0.88), smoothstep(0.85, 1.0, h));
}

void main() {
    vec2  fc = FlutterFragCoord().xy;
    float p  = uProgress;
    float w  = uLogoRect.z;
    vec3  base = kBg;

    float fx   = smoothstep(0.05, 0.55, p);
    float full = (uSize.y - (uLogoRect.y + kTop * uLogoRect.w)) / w;
    float H    = mix(-0.15, full, fx);          // flame height, logo widths
    if (H > 0.0) {
        vec2  q = (floor(fc / kCell) + 0.5) * kCell;
        float x = (q.x - uSunPos.x) / w;
        float h = (uSize.y - q.y) / w;          // height above the bottom edge
        float t = p * 7.0 + uSeed * 17.0;
        // Two octaves scrolling up at different speeds, plus a slow wide one
        // that decides how tall the flame is HERE (the tongues).
        float n  = 0.62 * vnoise(vec2(x * 4.0, h * 2.6 - t * 1.7))
                 + 0.38 * vnoise(vec2(x * 9.0 + 3.1, h * 6.0 - t * 3.1));
        float tg = vnoise(vec2(x * 2.2 - 7.0, h * 0.9 - t * 0.8));
        float k  = 1.0 - h / (H * (0.70 + 1.10 * tg));
        float heat = clamp(k, 0.0, 1.0);
        heat = pow(heat, 0.8) * (0.45 + 0.95 * n);
        vec3 col = fireColour(clamp(heat, 0.0, 1.0));
        base = mix(kBg, col, smoothstep(0.0, 0.16, heat));
    }
    // The sun runs hot: a warm halo that grows with the fire.
    float ds = distance(fc, uSunPos) / w;
    base += vec3(1.0, 0.40, 0.25) * exp(-ds * 5.0) * 0.30 * fx;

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
