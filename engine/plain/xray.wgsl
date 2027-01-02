struct Mark {
  @invariant @builtin(position) at: vec4f,
  @location(0) place: vec3f,
  @location(1) normal: vec3f,
  @location(2) @interpolate(flat) ink: vec4f,
}

// Zero is the clear value. All parts of one body share the same nonzero number.
@fragment fn visible_id(p: Mark) -> @location(0) vec4f {
  return unpack4x8unorm(u32(p.ink.w));
}

@group(1) @binding(0) var visible: texture_2d<f32>;

@fragment fn silhouette(p: Mark) -> @location(0) vec4f {
  let front = pack4x8unorm(textureLoad(visible, vec2i(p.at.xy), 0));
  if (front == u32(p.ink.w)) { discard; }
  let facing = dot(normalize(p.normal), normalize(-p.place));
  // Otherwise the far side of a visible ball would shine through its own front.
  if (facing < 0.0) { discard; }
  let rim = 1.0 - clamp(facing, 0.0, 1.0);
  return vec4f(p.ink.rgb * 1.4, 0.18 + 0.65 * rim * rim);
}
