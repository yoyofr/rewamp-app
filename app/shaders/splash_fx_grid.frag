#include <flutter/runtime_effect.glsl>

// Launch-intro effect: "Grid" — the neon perspective floor under a setting
// sun, the picture the logo was drawn from.
//
// The floor RISES from below the screen: at uProgress == 0 its horizon is
// under the bottom edge, so nothing of it is on screen and frame 0 is the flat
// sun over kBg (invariant 1). It settles just under the wordmark, so the whole
// lockup stands in the sky.
//
// Timeline (uProgress 0..1, ~4.0s):
//   0.00        sun only over kBg (invariant 1)
//   0.02..0.14  the wordmark+EQ band rises into place
//   0.04..0.34  the horizon rises to its place, the grid already scrolling
//   0.04..1.00  forward travel, accelerating; the sky glows behind the sun
//   0.82..1.00  shared dissolve to transparent (invariant 2)
//
// Uniform/texture contract + invariants: see splash_common.glsl.
#include "splash_common.glsl"

const float kRevealA = 0.02;
const float kRevealB = 0.14;
const float kRise    = 0.05;   // wordmark slide, in logo-UV — matches raster
const float kHorizon = 0.74;   // resting horizon, logo-UV y (under the wordmark)
const float kCam     = 0.22;   // camera height over the floor, in logo widths
const float kCols    = 2.2;    // grid columns per logo width, at the camera
const float kRows    = 1.6;    // grid rows per unit of depth

// Coverage of a grid line: `dist` to the nearest line and `deriv` = how much
// of the grid coordinate one pixel spans. Lines are ~1.4 px wide and fade out
// once a whole cell is smaller than about five pixels (the horizon would shimmer).
float gridLine(float coord, float deriv) {
    float dist = abs(fract(coord + 0.5) - 0.5) / max(deriv, 1e-5);   // in px
    return (1.0 - smoothstep(0.7, 1.7, dist)) * clamp(1.2 - deriv * 5.0, 0.0, 1.0);
}

void main() {
    vec2  fc = FlutterFragCoord().xy;
    float p  = uProgress;
    float w  = uLogoRect.z;
    vec3  base = kBg;

    float up   = smoothstep(0.04, 0.34, p);
    float rest = uLogoRect.y + kHorizon * uLogoRect.w;
    // Starts a little BELOW the bottom edge, so even the horizon glow is off
    // screen at frame 0.
    float yh   = mix(uSize.y + 0.25 * w, rest, up);
    float dy   = (fc.y - yh) / w;                   // below the horizon when > 0
    float glow = smoothstep(0.04, 0.30, p);

    if (dy > 0.0) {
        float z  = kCam / dy;                       // depth of this floor pixel
        float x  = (fc.x - uSunPos.x) / w * z / kCam;
        float go = p * 1.6 + p * p * 2.6;           // travel, accelerating
        float u  = x * kCols;
        float v  = (z + go) * kRows;
        float px = 1.0 / w;
        float du = z / kCam * kCols * px;           // d(u) per pixel, along x
        float dv = kRows * kCam / (dy * dy) * px;   // d(v) per pixel, along y
        float line = max(gridLine(u, du), gridLine(v, dv));

        // Floor: near-black violet, lighter toward the horizon; lines magenta,
        // turning cyan in the distance.
        float nearK = smoothstep(0.0, 0.9, dy);
        vec3  floorC = mix(vec3(0.20, 0.06, 0.30), vec3(0.05, 0.02, 0.09), nearK);
        vec3  lineC  = mix(vec3(0.35, 0.85, 1.0), vec3(1.0, 0.22, 0.66), smoothstep(0.0, 0.35, dy));
        vec3  col    = floorC + lineC * line * (0.55 + 0.45 * nearK);
        // The sun's reflection: a soft column of light down the middle.
        col += vec3(1.0, 0.35, 0.45) * 0.22 * exp(-abs(fc.x - uSunPos.x) / w * 3.5) * exp(-dy * 2.2);
        // Haze right at the horizon hides the last, densest rows.
        col = mix(vec3(0.95, 0.30, 0.62), col, smoothstep(0.0, 0.035, dy));
        base = col;
    } else if (glow > 0.0) {
        // Sky: dusk gradient up from the horizon and a halo behind the sun.
        // Both are scaled by `glow`, which is 0 at frame 0.
        float h = -dy;
        vec3 dusk = vec3(0.62, 0.14, 0.45) * exp(-h * 3.2) * 0.55
                  + vec3(1.0, 0.45, 0.2) * exp(-h * 9.0) * 0.35;
        float ds = distance(fc, uSunPos) / w;
        dusk += vec3(0.9, 0.2, 0.5) * exp(-ds * 4.5) * 0.30;
        // A few fixed stars high up, twinkling slowly.
        vec2  cell = floor(fc / 14.0);
        vec2  r    = hash22(cell);
        vec2  sp   = (cell + 0.15 + 0.7 * r) * 14.0;
        float star = (1.0 - smoothstep(0.4, 1.3, distance(fc, sp)))
                   * step(0.86, hashf(cell.x * 7.3 + cell.y * 131.7))
                   * smoothstep(0.25, 0.9, h)
                   * (0.6 + 0.4 * sin(p * 14.0 + r.x * 40.0));
        base = kBg + (dusk + vec3(star) * 0.8) * glow;
    }

    // The lockup on top — it stands in the sky, above the resting horizon.
    vec2 luv = (fc - uLogoRect.xy) / uLogoRect.zw;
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
    fragColor = vec4(base * outA, outA);   // frame 0: horizon off screen = the sun
}
