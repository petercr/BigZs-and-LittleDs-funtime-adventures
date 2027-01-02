// The next smaller size of the patterns of old surfaces: four become one. Or the next larger one, for as long as the real one isn't drawn yet.
// After a change: node kit/plain/make-shader.mjs

@group(0) @binding(0) var picture: texture_2d<f32>;
@group(0) @binding(1) var smooth_: sampler;

struct Way { @builtin(position) at: vec4f, @location(0) from_: vec2f }
@vertex fn vs(@builtin(vertex_index) i: u32) -> Way {
  let c = vec2f(f32((i << 1u) & 2u), f32(i & 2u));
  return Way(vec4f(c * 2.0 - 1.0, 0.0, 1.0), vec2f(c.x, 1.0 - c.y));
}
@fragment fn fs(way: Way) -> @location(0) vec4f {
  // right between four pixels, so that the sampler takes their mean
  return textureSampleLevel(picture, smooth_, way.from_, 0.0);
}
