// Depth at the same sample centres as the normals used for corner shading.
// Keep reversed depth, including zero for sky, and the full 32 bits.
@group(1) @binding(0) var depth: texture_depth_2d;
@fragment fn fs(i: Screen) -> @builtin(frag_depth) f32 {
  return textureLoad(depth, vec2i(i.uv * vec2f(textureDimensions(depth))), 0);
}
