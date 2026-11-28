#include <flutter/runtime_effect.glsl>

// Launch-intro effect: "Tunnel" — the textured tunnel, with the sun sitting in
// its vanishing point.
//
// The tunnel is centred on the SUN, not on the screen: the far end of a tunnel
// is a singularity (the texture folds infinitely) and every demo hid it under
// fog; here the sun covers it. The walls fade up from nothing, so frame 0 is
// the flat sun over kBg (invariant 1).
//
// Timeline (uProgress 0..1, ~3.8s):
//   0.00        sun only over kBg (invariant 1)
//   0.02..0.14  the wordmark+EQ band rises into place
//   0.05..0.25  the walls fade up, already moving
//   0.05..1.00  forward flight, ACCELERATING, with a slow roll
//   0.82..1.00  shared dissolve to transparent (invariant 2)
//
// Uniform/texture contract + invariants: see splash_common.glsl.
#include "splash_common.glsl"

const float kRevealA = 0.02;
const float kRevealB = 0.14;
const float kRise    = 0.05;   // wordmark slide, in logo-UV — matches raster
const float kSides   = 16.0;   // checker cells around the tunnel
const float kDepth   = 0.55;   // perspective constant, in logo widths
const float kRings   = 3.0;    // checker cells per unit of depth
const float kPi      = 3.14159265;

void main() {
    vec2  fc = FlutterFragCoord().xy;
    float p  = uProgress;
    vec3  base = kBg;

    float fx = smoothstep(0.05, 0.25, p);
    if (fx > 0.0) {
        float dir = uSeed < 0.5 ? 1.0 : -1.0;
        vec2  c   = (fc - uSunPos) / uLogoRect.z;
        float r   = max(length(c), 1e-4);
        // Flight: a linear term so it moves from the first frame, a cubic one
        // so it is plainly faster by the end.
        float fly  = p * 2.2 + p * p * p * 5.0;
        float roll = dir * (p * 1.1 + 0.25 * sin(p * 5.0));
        float ang  = atan(c.y, c.x) / (2.0 * kPi) + roll / (2.0 * kPi);
        float z    = kDepth / r;                       // depth along the tunnel
        // A twist that grows with depth: the far rings are turned further.
        float u    = (ang + dir * 0.03 * z) * kSides;
        float v    = (z + fly) * kRings;

        // Antialiased checker. The cell edges are softened over about a pixel:
        // the rings crowd together toward the centre and a hard edge there is
        // pure shimmer.
        float px  = 1.0 / uLogoRect.z;                 // one pixel, in logo widths
        float du  = kSides / (2.0 * kPi * r) * px;     // d(u) per pixel
        float dv  = kRings * kDepth / (r * r) * px;    // d(v) per pixel
        float su  = abs(fract(u) - 0.5), sv = abs(fract(v) - 0.5);
        // su/sv are distances from the cell CENTRE: the edge is at 0.5.
        float eu  = smoothstep(0.0, du, 0.5 - su);
        float ev  = smoothstep(0.0, dv, 0.5 - sv);
        float par = mod(floor(u) + floor(v), 2.0);
        float chk = mix(0.5, par, eu * ev * clamp(1.0 - dv * 1.5, 0.0, 1.0));

        vec3 wallA = vec3(0.20, 0.07, 0.34);
        vec3 wallB = vec3(0.93, 0.17, 0.56);
        vec3 col   = mix(wallA, wallB, chk);
        // A warm light band that travels down the walls with the flight.
        col += vec3(1.0, 0.55, 0.2) * 0.18 * pow(0.5 + 0.5 * sin((z + fly) * 1.3), 6.0);
        // Depth fog: the far end sinks into the background behind the sun, and
        // the near walls fall off a little so the corners do not glare.
        float fog = smoothstep(0.16, 0.95, r) * (1.0 - 0.35 * smoothstep(1.2, 3.0, r));
        base = mix(kBg, col, fog * fx * 0.85);
    }

    // The lockup on top.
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
    fragColor = vec4(base * outA, outA);   // frame 0: walls at 0 = the sun
}
