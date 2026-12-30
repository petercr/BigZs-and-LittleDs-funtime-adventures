// Sparks, dust and smoke: small pictures that face the camera. Behind frame.wgsl and the sun's functions. What
// shines is added to the light, smoke covers it: two pipelines with the same text. After a change:
// node kit/plain/make-shader.mjs

@group(2) @binding(0) var depth_picture: texture_depth_2d;

struct Dot {
  @builtin(position) at: vec4f,
  @location(0) place: vec3f,
  // -1 to 1 across and along
  @location(1) spot: vec2f,
  @location(2) @interpolate(flat) light: vec3f,
  // its look (0 spark, 1 smoke, 2 dust), how much of it is there, which one, its size in metres
  @location(3) @interpolate(flat) look: vec4f,
  // how long it is, in its own widths
  @location(4) @interpolate(flat) long: f32,
}

@vertex fn vs(@builtin(vertex_index) i: u32, @location(0) at: vec4f, @location(1) tail: vec4f, @location(2) light: vec4f, @location(3) look: vec4f) -> Dot {
  let corner = vec2f(select(-1.0, 1.0, i == 1u || i == 2u || i == 4u), select(-1.0, 1.0, i == 2u || i == 4u || i == 5u));
  // never thinner than a pixel: what would be thinner is that much fainter instead, so that far lines don't break into dots
  let pixel = max(dot(at.xyz, frame.ahead.xyz), 0.01) * length(frame.up.xyz) * 2.0 * frame.size.w;
  let half_size = max(at.w * 0.5, pixel * 0.9);
  let share = clamp(at.w * 0.5 / half_size, 0.0, 1.0);
  let right = normalize(frame.right.xyz);
  let up = normalize(frame.up.xyz);
  let run = at.xyz - tail.xyz;
  let middle = (at.xyz + tail.xyz) * 0.5;
  // a stroke lies along its way in the world, turned about it to face the camera; so one that comes towards the camera
  // points where it goes in the picture, too
  let look_at = middle / max(length(middle), 0.0001);
  let side = cross(run, look_at);
  let far = length(side);
  let is_long = far > half_size * 0.05;
  let across = select(right, side / max(far, 0.000001), is_long);
  let along = select(up, cross(look_at, across), is_long);
  let place = middle + across * corner.x * half_size + along * corner.y * half_size + select(vec3f(0.0), run * 0.5 * corner.y, is_long);
  return Dot(frame.matrix * vec4f(place, 1.0), place, corner, light.rgb * share, look, 1.0 + far * 0.5 / max(half_size, 0.00001));
}

fn chance(cell: vec2i, which: u32) -> f32 {
  var h = u32(cell.x) * 0xc4d1e96bu + u32(cell.y) * 0x8f27b5d3u + which * 0xe5a90c17u;
  h = (h ^ (h >> 15u)) * 0x9d3c6f2bu;
  h ^= h >> 14u;
  return f32(h >> 8u) / 16777216.0;
}
fn puffs(p: vec2f, which: u32) -> f32 {
  let c = vec2i(floor(p));
  let f = fract(p);
  let k = f * f * (3.0 - 2.0 * f);
  return mix(mix(chance(c, which), chance(c + vec2i(1, 0), which), k.x), mix(chance(c + vec2i(0, 1), which), chance(c + vec2i(1, 1), which), k.x), k.y);
}

@fragment fn fs(p: Dot) -> @location(0) vec4f {
  // from its nearest end, so that a long one is a line with round ends
  let along = max(abs(p.spot.y) * p.long - (p.long - 1.0), 0.0);
  let off = length(vec2f(p.spot.x, along));
  // it goes softly into what stands behind it
  let there = frame.matrix[3].z / max(textureLoad(depth_picture, vec2i(p.at.xy), 0), 0.0000001);
  let here = dot(p.place, frame.ahead.xyz);
  let free = clamp((there - here) / max(p.look.w * 0.5, 0.02), 0.0, 1.0) * clamp((here - frame.matrix[3].z) * 2.0, 0.0, 1.0);
  if (free <= 0.0 || off >= 1.0) { discard; }
  if (p.look.x == 1.0) {
    let which = u32(p.look.z * 1024.0);
    let turn = p.look.z * 6.28 + frame.more.w * (p.look.z - 0.5) * 0.5;
    let q = vec2f(p.spot.x * cos(turn) - p.spot.y * sin(turn), p.spot.x * sin(turn) + p.spot.y * cos(turn));
    let thick = puffs(q * 2.0 + 7.0, which) * 0.6 + puffs(q * 4.7 + 3.0, which) * 0.4;
    let cover = smoothstep(0.15, 0.75, thick * 1.35 * (1.0 - off * off)) * p.look.y * free;
    // a ball of air: lit from where the sun is
    let n = normalize(frame.right.xyz * p.spot.x + frame.up.xyz * p.spot.y - normalize(p.place) * 0.9);
    let day = sun.sun_light.rgb / PI * (dot(n, sun.to_sun.xyz) * 0.35 + 0.5) + ambient_from(n);
    return vec4f(in_haze(p.light * day, p.place), cover * 0.85);
  }
  // a hot middle and a soft hem
  let core = pow(1.0 - off, select(2.0, 1.4, p.look.x == 0.0));
  return vec4f(p.light * core * p.look.y * free * (1.0 - haze_at(p.place)), 0.0);
}
