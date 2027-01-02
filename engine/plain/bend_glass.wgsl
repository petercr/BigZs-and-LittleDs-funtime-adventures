@group(3) @binding(2) var reflected_sky: texture_2d<f32>;

struct Glass {
  @builtin(position) at: vec4f,
  @location(0) place: vec3f,
  @location(1) normal: vec3f,
  @location(2) @interpolate(flat) tint: vec4f,
}

@vertex fn vs(@location(0) corner: vec3f, @location(1) normal: vec3f, @location(2) uv: vec2f, @location(4) shine: vec4f,
              @location(5) x: vec4f, @location(6) y: vec4f, @location(7) z: vec4f,
              @location(8) colour: vec4f, @location(9) surface: vec4f) -> Glass {
  let c = vec4f(corner, 1.0);
  let still = vec3f(dot(x, c), dot(y, c), dot(z, c));
  let foot = vec3f(x.w, y.w, z.w);
  let place = still + swayed(corner, foot, still.y - foot.y, mark_of(uv.y, shine.x), sway_of(surface.w)).xyz;
  let a = vec3f(x.x, y.x, z.x);
  let b = vec3f(x.y, y.y, z.y);
  let d = vec3f(x.z, y.z, z.z);
  let n = a * (normal.x / dot(a, a)) + b * (normal.y / dot(b, b)) + d * (normal.z / dot(d, d));
  return Glass(frame.matrix * vec4f(place, 1.0), place, n, vec4f(colour.rgb, surface.y));
}

@fragment fn fs(p: Glass, @builtin(front_facing) front: bool) -> @location(0) vec4f {
  if (textureLoad(depth, vec2i(p.at.xy), 0) >= p.at.z) { discard; }
  let n = normalize(p.normal) * select(-1.0, 1.0, front);
  let way = vec2f(dot(n, normalize(frame.right.xyz)), -dot(n, normalize(frame.up.xyz)));
  // Project a bend in metres. The same pane takes up fewer pixels farther away.
  let scale = 0.5 * p.at.w / vec2f(length(frame.right.xyz), length(frame.up.xyz));
  let through = behind(p.at, p.at.xy * frame.size.zw + way * (0.15 * p.tint.w) * scale);
  let ray = normalize(p.place);
  let r = reflect(ray, n);
  var q = r.xz / (abs(r.x) + abs(r.y) + abs(r.z));
  if (r.y < 0.0) { q = (1.0 - abs(q.yx)) * select(vec2f(-1.0), vec2f(1.0), q >= vec2f(0.0)); }
  let sky = textureSampleLevel(reflected_sky, smooth_back, q * 0.5 + 0.5, 0.0).rgb;
  let shine = 0.04 + 0.96 * pow(1.0 - clamp(dot(-ray, n), 0.0, 1.0), 5.0);
  let tinted = mix(haze_before(through.rgb, p.place), through.rgb, mix(vec3f(1.0), p.tint.rgb, 0.32));
  return vec4f(mix(tinted, in_haze(sky, p.place), shine), mix(through.a, 1.0, shine));
}
