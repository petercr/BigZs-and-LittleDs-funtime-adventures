struct Patch {
  @builtin(position) at: vec4f,
  @location(0) local: vec2f,
  @location(1) @interpolate(flat) middle: vec2f,
  @location(2) @interpolate(flat) kind: vec3f,
  @location(3) @interpolate(flat) radius: vec2f,
  @location(4) place: vec3f,
}

@vertex fn vs(@builtin(vertex_index) i: u32, @location(0) origin: vec4f, @location(1) how: vec4f) -> Patch {
  let x = select(-1.0, 1.0, i == 1u || i == 2u || i == 4u);
  let y = select(1.0, -1.0, i == 0u || i == 1u || i == 3u);
  let place = origin.xyz + origin.w * (normalize(frame.right.xyz) * x + normalize(frame.up.xyz) * (y * how.x));
  let center = frame.matrix * vec4f(origin.xyz, 1.0);
  let uv = center.xy / max(0.00001, center.w) * vec2f(0.5, -0.5) + 0.5;
  let radius = 0.5 * origin.w / (max(0.00001, center.w) * vec2f(length(frame.right.xyz), length(frame.up.xyz)));
  return Patch(frame.matrix * vec4f(place, 1.0), vec2f(x, y), uv, how.yzw, radius, place);
}

@fragment fn fs(p: Patch) -> @location(0) vec4f {
  let r2 = dot(p.local, p.local);
  if (r2 >= 1.0 || textureLoad(depth, vec2i(p.at.xy), 0) >= p.at.z) { discard; }
  let here = p.at.xy * frame.size.zw;
  let strength = p.kind.x;
  if (p.kind.z > 0.5) {
    let uv = p.middle + (here - p.middle) / (1.0 + 1.2 * strength * (1.0 - r2));
    let rim = smoothstep(0.80, 0.98, r2) * strength;
    let seen = behind(p.at, uv);
    return vec4f(seen.rgb + (seen.rgb - haze_before(seen.rgb, p.place)) * rim * vec3f(0.35, 0.4, 0.45), seen.a);
  }
  let t = p.local.y * 14.0 - p.kind.y * 6.2831853;
  let ripple = vec2f(sin(t + sin(p.local.x * 8.0)), 0.4 * sin(1.7 * t + p.local.x * 13.0));
  let drift = ripple * p.radius * (0.065 * strength * (1.0 - r2) * (1.0 - r2));
  return behind(p.at, here + drift);
}
