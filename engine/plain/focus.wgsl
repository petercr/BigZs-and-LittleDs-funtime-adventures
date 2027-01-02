// Half-size colour for the room behind a held thing. Only the last pass writes to the light.
@group(1) @binding(0) var source: texture_2d<f32>;
@group(1) @binding(1) var smooth_: sampler;
@group(2) @binding(0) var depth_picture: texture_depth_2d;

struct FocusPoint {
  @builtin(position) at: vec4f,
  @location(0) uv: vec2f,
  @location(1) @interpolate(flat) stage: u32,
}

@vertex fn vs(@builtin(vertex_index) i: u32, @builtin(instance_index) stage: u32) -> FocusPoint {
  let p = vec2f(f32((i << 1u) & 2u), f32(i & 2u));
  return FocusPoint(vec4f(p * 2.0 - 1.0, 0.0, 1.0), vec2f(p.x, 1.0 - p.y), stage);
}

// Reversed depth is near / distance. Leave the near side of the focal plane alone.
fn circle(at: vec2i, reach: f32) -> f32 {
  let depth = textureLoad(depth_picture, at, 0);
  return reach * max(0.0, 1.0 - frame.focus.x * depth / frame.matrix[3].z);
}

@fragment fn fs(p: FocusPoint) -> @location(0) vec4f {
  let last = vec2i(textureDimensions(depth_picture)) - 1;
  let reach = 0.017 * frame.size.y;
  if (p.stage == 0u) {
    // Remove sharp samples before averaging. Alpha counts the share left in each texel.
    var sum = vec4f(0.0);
    let base = vec2i(p.at.xy) * 2;
    for (var i = 0; i < 4; i++) {
      let at = min(base + vec2i(i & 1, i >> 1u), last);
      let part = smoothstep(0.6, 2.4, circle(at, reach));
      sum += vec4f(textureLoad(source, at, 0).rgb, 1.0) * part;
    }
    return sum * 0.25;
  }
  if (p.stage == 1u) {
    return textureSampleLevel(source, smooth_, p.uv, 0.0);
  }
  let own = circle(min(vec2i(p.uv * frame.size.xy), last), reach);
  if (p.stage == 2u) {
    let lod = clamp(log2(max(1.0, reach * 0.08)), 0.0, 1.0);
    var sum = textureSampleLevel(source, smooth_, p.uv, 0.0);
    // Forty points on a spiral. Each place spreads only as far as its own blur permits.
    for (var i = 0; i < 40; i++) {
      let r = sqrt((f32(i) + 0.7) / 40.0) * reach;
      let angle = f32(i) * 2.39996;
      let uv = p.uv + vec2f(cos(angle), sin(angle)) * r * frame.size.zw;
      let radius = circle(clamp(vec2i(uv * frame.size.xy), vec2i(0), last), reach);
      let weight = clamp(max(radius, min(own, radius * 1.5)) - r + 1.0, 0.0, 1.0);
      sum += textureSampleLevel(source, smooth_, uv, lod) * weight;
    }
    return sum / max(sum.a, 1.0);
  }
  // Fill the gaps between spiral samples. Read depth at full size to keep the silhouette sharp.
  let step = frame.size.zw * max(1.0, own * 0.14);
  let a = step * vec2f(1.0, 0.5);
  let b = step * vec2f(-0.5, 1.0);
  var sum = textureSampleLevel(source, smooth_, p.uv, 0.0) * 2.0;
  sum += textureSampleLevel(source, smooth_, p.uv + a, 0.0) + textureSampleLevel(source, smooth_, p.uv - a, 0.0);
  sum += textureSampleLevel(source, smooth_, p.uv + b, 0.0) + textureSampleLevel(source, smooth_, p.uv - b, 0.0);
  return vec4f(sum.rgb / max(sum.a, 0.00001), smoothstep(0.6, 2.4, own) * min(sum.a, 1.0));
}
