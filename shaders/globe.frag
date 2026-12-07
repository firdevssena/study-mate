#version 460 core

// The World Tour globe: an orthographic Earth from an equirectangular
// texture (RGB = day, A = city lights), lit by the real sun, with a
// terminator, night lights, sun glint on the sea, drifting clouds and a
// blue rim of atmosphere. Coordinates are the canvas's own (local) ones.

#include <flutter/runtime_effect.glsl>

uniform vec2 uCenter;   // globe centre
uniform float uRadius;
uniform float uLon0;    // view centre, radians
uniform float uLat0;
uniform vec3 uSun;      // sun direction in view space (x right, y up, z out)
uniform float uTime;
uniform sampler2D uEarth;

out vec4 fragColor;

const float PI = 3.14159265;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
  vec2 i = floor(p), f = fract(p);
  f = f * f * (3.0 - 2.0 * f);
  return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 p) {
  float v = 0.0, a = 0.5;
  for (int i = 0; i < 5; i++) { v += a * noise(p); p *= 2.03; a *= 0.5; }
  return v;
}

void main() {
  vec2 q = (FlutterFragCoord().xy - uCenter) / uRadius;
  q.y = -q.y;
  float r2 = dot(q, q);
  float r = sqrt(r2);

  // Atmosphere halo just outside the disc.
  vec3 sun = normalize(uSun);
  if (r > 1.0) {
    float halo = exp(-(r - 1.0) * 22.0);
    float lit = clamp(dot(normalize(vec3(q, 0.0)), sun) * 0.5 + 0.6, 0.15, 1.0);
    float a = halo * 0.75 * lit;
    fragColor = vec4(vec3(0.35, 0.62, 1.0) * a, a);
    return;
  }

  vec3 n = vec3(q, sqrt(1.0 - r2));
  // Back into Earth coordinates: undo the tilt, then the spin.
  float y1 = n.y * cos(uLat0) + n.z * sin(uLat0);
  float z1 = -n.y * sin(uLat0) + n.z * cos(uLat0);
  float lat = asin(clamp(y1, -1.0, 1.0));
  float lon = atan(n.x, z1) + uLon0;
  vec2 uv = vec2(fract((lon + PI) / (2.0 * PI)), (PI / 2.0 - lat) / PI);
  vec4 tex = texture(uEarth, uv);

  float lambert = dot(n, sun);
  float day = smoothstep(-0.08, 0.18, lambert);
  bool sea = tex.b > tex.g * 1.05 && tex.b > tex.r * 1.4;

  vec3 col = tex.rgb * (0.18 + 0.95 * max(lambert, 0.0));
  // Sun glint on open water.
  vec3 h = normalize(sun + vec3(0.0, 0.0, 1.0));
  float spec = pow(max(dot(n, h), 0.0), 60.0) * (sea ? 0.55 : 0.05);
  col += vec3(1.0, 0.95, 0.85) * spec * day;

  // Clouds, drifting slowly eastwards.
  vec2 cp = vec2(lon * 2.2 + uTime * 0.01, lat * 3.0);
  float cl = smoothstep(0.55, 0.85, fbm(cp * 1.6));
  col = mix(col, vec3(1.0) * (0.25 + 0.85 * max(lambert, 0.0)), cl * 0.75);

  // Night: dark blue with city lights.
  vec3 night = vec3(0.02, 0.03, 0.08) + vec3(1.0, 0.78, 0.42) * tex.a * 1.3 * (1.0 - cl * 0.8);
  col = mix(night, col, day);

  // Limb darkening and a thin blue haze at the edge.
  float limb = pow(n.z, 0.35);
  col *= 0.55 + 0.45 * limb;
  col = mix(col, vec3(0.45, 0.7, 1.0) * (0.2 + 0.8 * day), pow(1.0 - n.z, 3.0) * 0.6);

  // Soft antialiased edge.
  float a = smoothstep(1.0, 1.0 - 2.0 / uRadius, r);
  fragColor = vec4(col * a, a);
}
