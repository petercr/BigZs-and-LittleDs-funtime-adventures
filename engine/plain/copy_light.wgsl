@group(0) @binding(0) var light: texture_2d<f32>;
@group(0) @binding(1) var smooth_light: sampler;

@vertex fn vs(@builtin(vertex_index) i: u32) -> @builtin(position) vec4f {
  let p = vec2f(f32((i << 1u) & 2u), f32(i & 2u));
  return vec4f(p * 2.0 - 1.0, 0.0, 1.0);
}

@fragment fn fs(@builtin(position) at: vec4f) -> @location(0) vec4f {
  return textureSampleLevel(light, smooth_light, at.xy / vec2f(textureDimensions(light)), 0.0);
}
