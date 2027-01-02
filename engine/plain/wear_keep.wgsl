// From where a tile was drawn into its place in the store, in all its sizes, each point as the mean of what it covers (store_fill.blood). The eye
// sees brightness finer than tint, as in a photograph's file: how bright it is and how it leans are kept at full size, tint, roughness and metal at
// half of it. After a change: node kit/plain/make-shader.mjs

@group(0) @binding(0) var fresh_a: texture_2d<f32>;
@group(0) @binding(1) var fresh_b: texture_2d<f32>;
@group(0) @binding(2) var smooth_: sampler;
// How many looks along each side, each at four points: 1, 2 or 4.
const LOOKS = 1;
// Whether it is the tint.
const TINT = false;
// How many tiles the store has below each other.
const HIGH = 21.0;
// What is laid on so that it looks as crisp as it was: reading between the points makes it softer again.
const CRISP = 0.5;

struct Way { @builtin(position) at: vec4f, @location(0) from_: vec2f, @location(1) @interpolate(flat) tile: vec2f }
@vertex fn vs(@builtin(vertex_index) i: u32, @location(11) spot: vec4f) -> Way {
  let c = vec2f(f32((0x1Au >> i) & 1u), f32((0x34u >> i) & 1u));
  let to = (spot.zw + c) / vec2f(16.0, HIGH);
  return Way(vec4f(to.x * 2.0 - 1.0, 1.0 - to.y * 2.0, 0.0, 1.0), (spot.xy + c) * 0.25, spot.xy * 0.25);
}
fn bright(c: vec3f) -> f32 { return (c.r + 2.0 * c.g + c.b) * 0.25; }
// How bright and how it leans, here.
fn look(way: Way, aside: vec2f) -> vec3f {
  let edge = 1.0 / vec2f(textureDimensions(fresh_a));
  let at = clamp(way.from_ + aside * 2.0 * edge, way.tile + edge, way.tile + 0.25 - edge);
  return vec3f(bright(textureSampleLevel(fresh_a, smooth_, at, 0.0).rgb), textureSampleLevel(fresh_b, smooth_, at, 0.0).xy);
}
@fragment fn fs(way: Way) -> @location(0) vec4f {
  var a = vec4f(0.0); var b = vec4f(0.0);
  let step_ = 2.0 / vec2f(textureDimensions(fresh_a));
  for (var y = 0; y < LOOKS; y++) { for (var x = 0; x < LOOKS; x++) {
    let at = way.from_ + (vec2f(f32(x), f32(y)) - f32(LOOKS - 1) * 0.5) * step_;
    a += textureSampleLevel(fresh_a, smooth_, at, 0.0); b += textureSampleLevel(fresh_b, smooth_, at, 0.0);
  } }
  a /= f32(LOOKS * LOOKS); b /= f32(LOOKS * LOOKS);
  // 128 of 255 is none
  if (TINT) { return vec4f((a.r - a.b) * 0.5 + 128.0 / 255.0, (2.0 * a.g - a.r - a.b) * 0.25 + 128.0 / 255.0, a.a, b.w); }
  var fine = vec3f(bright(a.rgb), b.xy);
  if (LOOKS == 1) { fine += (fine - (look(way, vec2f(1.0, 0.0)) + look(way, vec2f(-1.0, 0.0)) + look(way, vec2f(0.0, 1.0)) + look(way, vec2f(0.0, -1.0))) * 0.25) * CRISP; }
  return vec4f(saturate(fine), b.z);
}
