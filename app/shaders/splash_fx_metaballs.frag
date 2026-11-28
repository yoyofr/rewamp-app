#include <flutter/runtime_effect.glsl>

// Launch-intro effect: "Metaballs" — the sun sheds blobs of itself that orbit,
// merge and split, lit as if they had volume.
//
// Each blob's orbit radius AND size start at 0, so at uProgress == 0 the field
// is empty and frame 0 is the flat sun over kBg (invariant 1). The blobs are
// drawn UNDER the lockup: they appear to come out from behind the sun.
//
// Timeline (uProgress 0..1, ~4.0s):
//   0.00        sun only over kBg (invariant 1)
//   0.02..0.14  the wordmark+EQ band rises into place
//   0.05..0.40  the blobs swell and leave the sun
//   0.05..1.00  they orbit on incommensurate paths, merging where they meet
//   0.70..1.00  the orbits open up: the blobs fly off as the screen dissolves
//   0.82..1.00  shared dissolve to transparent (invariant 2)
//
// Uniform/texture contract + invariants: see splash_common.glsl.
#include "splash_common.glsl"

const float kRevealA = 0.02;
const float kRevealB = 0.14;
const float kRise    = 0.05;   // wordmark slide, in logo-UV — matches raster
const int   kBalls = 7;
const float kIso   = 1.0;    // the surface is where the summed field crosses this

void main() {
    vec2  fc = FlutterFragCoord().xy;
    float p  = uProgress;
    float w  = uLogoRect.z;
    vec3  base = kBg;

    float fx = smoothstep(0.05, 0.40, p);
    if (fx > 0.0) {
        float dir = uSeed < 0.5 ? 1.0 : -1.0;
        vec2  c   = (fc - uSunPos) / w;
        float t   = p * 6.5 + uSeed * 6.2831853;
        float away = 1.0 + 1.6 * smoothstep(0.70, 1.0, p);
        float f = 0.0;
        vec2  g = vec2(0.0);                 // field gradient, for the lighting
        for (int i = 0; i < kBalls; i++) {
            float k  = float(i);
            float a  = t * (0.55 + 0.17 * k) * dir + k * 2.399;
            float rr = fx * away * (0.30 + 0.085 * k);
            vec2  o  = rr * vec2(cos(a), 1.25 * sin(a * (0.83 + 0.06 * k) + k));
            float sz = fx * (0.150 - 0.011 * k);       // blob radius
            vec2  d  = c - o;
            float d2 = dot(d, d) + 1e-5;
            float v  = sz * sz / d2;
            f += v;
            g += -2.0 * v / d2 * d;
        }
        // Coverage: about a pixel wide in field units, from the gradient length.
        float gl  = length(g) + 1e-4;
        float cov = smoothstep(-1.0, 1.0, (f - kIso) / (gl / w));
        if (cov > 0.0) {
            // Fake volume: the field keeps rising toward a blob's middle, so it
            // stands in for height. Normal from the gradient, light from the
            // top left.
            float hgt = clamp((f - kIso) / 1.6, 0.0, 1.0);
            vec2  n2  = -g / gl * (1.0 - hgt);
            vec3  n   = normalize(vec3(n2, 0.35 + hgt));
            vec3  l   = normalize(vec3(-0.5, -0.65, 0.6));
            float dif = max(dot(n, l), 0.0);
            float spc = pow(max(dot(reflect(-l, n), vec3(0.0, 0.0, 1.0)), 0.0), 24.0);
            vec3  body = mix(vec3(0.22, 0.07, 0.46), vec3(0.58, 0.32, 0.98), dif);
            body += vec3(0.25, 0.45, 1.0) * 0.22 * hgt;
            body += vec3(1.0) * spc * 0.75;
            // Violet, not the sun's pink: in the sun's own colour the blobs
            // swallowed it whenever one passed behind.
            // A thin bright rim sells the silhouette against the dark stage.
            body += vec3(1.0, 0.45, 0.75) * 0.35 * (1.0 - smoothstep(0.0, 0.25, hgt));
            base = mix(base, body, cov);
        } else {
            // Glow around the goo.
            base += vec3(0.45, 0.18, 0.80) * 0.30 * smoothstep(0.25, 1.0, f);
        }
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
