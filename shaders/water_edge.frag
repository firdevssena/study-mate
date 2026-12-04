#version 460 core

// Light on top of the underwater world: soft caustics that fade with
// depth, and a gentle ripple along the screen edges (you are in the
// water, not behind glass). Premultiplied output, drawn as an overlay.

#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uTime;
uniform float uNight;

out vec4 fragColor;

void main() {
  vec2 p = FlutterFragCoord().xy / uSize;

  vec2 q = p * vec2(6.0, 8.0);
  float c = sin(q.x + uTime * 0.7 + sin(q.y * 1.3 + uTime * 0.5));
  c += sin(q.y * 1.1 - uTime * 0.6 + sin(q.x * 0.9 - uTime * 0.4));
  c = pow(max(0.0, c * 0.5), 3.0);
  float depth = 1.0 - smoothstep(0.0, 0.8, p.y);
  float caustic = c * 0.16 * depth * (1.0 - uNight);

  float edge = min(min(p.x, 1.0 - p.x), min(p.y, 1.0 - p.y));
  float wobble = sin(p.y * 14.0 + uTime * 1.3) * 0.006 + sin(p.x * 11.0 - uTime) * 0.006;
  float mask = 1.0 - smoothstep(0.0, 0.07, edge + wobble);
  float ripple = 0.5 + 0.5 * sin(edge * 90.0 - uTime * 2.2);
  float a = caustic + mask * (0.10 + 0.08 * ripple);

  vec3 col = mix(vec3(0.85, 1.0, 1.0), vec3(0.35, 0.65, 0.95), uNight);
  fragColor = vec4(col * a, a);
}
