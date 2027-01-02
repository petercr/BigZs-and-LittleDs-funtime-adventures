// Draws pieces of old surfaces into tiles, seen straight on, by what stands in wear.wgsl (stored.blood, store_fill.blood). Behind the first part of
// the worn things' text. After a change: node kit/plain/make-shader.mjs

@group(0) @binding(4) var cracks: texture_2d<f32>;
// The patterns are small here. What is as thin as a hair in them has a texture of its own (wear_make.wgsl).
fn sharp(at: vec2f, layer: i32, x: vec2f, y: vec2f) -> vec4f {
  var c = textureSampleGrad(patterns, pattern_sampler, at, layer, x, y);
  if (layer == 1 || layer == 3 || layer == 4 || layer == 6) {
    let thin = textureSampleGrad(cracks, pattern_sampler, at, x, y);
    if (layer == 4) { c.z = thin.w; } else { c.y = select(select(thin.z, thin.y, layer == 3), thin.x, layer == 1); }
  }
  return c;
}

// Filling begins here.
@vertex fn vs(
  @builtin(vertex_index) i: u32,
  // the thing as thing.wgsl has it
  @location(5) x: vec4f, @location(6) y: vec4f, @location(7) z: vec4f, @location(8) color: vec4f, @location(9) surface: vec4f,
  // which side; where the piece begins on it, metres from its middle; how wide it is
  @location(10) piece: vec4f,
  // where it is drawn, in tiles
  @location(11) spot: vec4f,
) -> Point {
  let c = vec2f(f32((0x1Au >> i) & 1u), f32((0x34u >> i) & 1u));
  let a = vec3f(x.x, y.x, z.x); let b = vec3f(x.y, y.y, z.y); let d = vec3f(x.z, y.z, z.z);
  let long = vec3f(length(a), length(b), length(d));
  let which = i32(piece.x); let across = which % 3; let far = select(-1.0, 1.0, which < 3);
  let on = piece.yz + (c * 64.0 - 2.0) / 60.0 * piece.w;
  var out: Point;
  out.face = 2u;
  out.at = vec4f((spot.x + c.x) * 0.5 - 1.0, 1.0 - (spot.y + c.y) * 0.5, 0.0, 1.0);
  out.side_x = a / long.x; out.side_y = b / long.y; out.side_z = d / long.z;
  out.half_size = long * 0.5;
  if (across == 0) { out.within = vec3f(far * out.half_size.x, on.y, on.x); out.normal = out.side_x * far; }
  else if (across == 1) { out.within = vec3f(on.x, far * out.half_size.y, on.y); out.normal = out.side_y * far; }
  else { out.within = vec3f(on.x, on.y, far * out.half_size.z); out.normal = out.side_z * far; }
  out.place = -out.normal;
  out.color = color.rgb;
  out.glow = vec3f(0.0);
  out.uv = vec2f(0.0);
  out.surface = surface.xy;
  out.kind = vec4u(BOX, u32(surface.w) & 31u, u32(surface.z) >> 2u, 0u);
  return out;
}

struct Kept { @location(0) a: vec4f, @location(1) b: vec4f }
@fragment fn fs(p: Point) -> Kept {
  let right = dpdx(p.within); let down = dpdy(p.within); let w = normalize(p.normal);
  let n = edged(p, w);
  let side = vec3f(dot(n, p.side_x), dot(n, p.side_y), dot(n, p.side_z)); let h = p.half_size;
  let long = select(select(vec3f(0.0, 0.0, 1.0), vec3f(1.0, 0.0, 0.0), h.x > h.z), vec3f(0.0, 1.0, 0.0), h.y >= max(h.x, h.z));
  let made = aged(p, p.kind.y, side, long, right, down, length(abs(right) + abs(down)), false);
  let much = select(1.0, smoothstep(0.1, 0.5, p.surface.x), p.kind.y == 0u);
  let lean = clamp(vec2f(dpdxFine(made.high), dpdyFine(made.high)) / length(right) * much, vec2f(-1.0), vec2f(1.0));
  return Kept(vec4f(sqrt(clamp(made.over.rgb, vec3f(0.0), vec3f(1.0))), saturate(made.rough + p.surface.x)),
    vec4f(lean * 0.5 + 0.5, saturate(made.open), saturate(sunk) * 0.5 + saturate(made.metal) * 0.5));
}
