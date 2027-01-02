struct Display {
  @builtin(position) at: vec4f,
  @location(0) uv: vec2f,
  @location(1) @interpolate(flat) light: vec4f,
  @location(2) @interpolate(flat) impact: vec4f,
  @location(3) place: vec3f,
  @location(4) @interpolate(flat) normal: vec3f,
}
@group(2) @binding(0) var feed: texture_2d<f32>;
@group(2) @binding(1) var smooth_feed: sampler;

@vertex fn vs(@builtin(vertex_index) i: u32, @location(0) middle: vec4f,
              @location(1) right: vec4f, @location(2) up: vec4f, @location(3) light: vec4f) -> Display {
  let x = select(-1.0, 1.0, i == 1u || i == 2u || i == 4u);
  let y = select(1.0, -1.0, i == 0u || i == 1u || i == 3u);
  let place = middle.xyz + x * right.xyz + y * up.xyz;
  return Display(frame.matrix * vec4f(place, 1.0), vec2f(0.5 + x * 0.5, 0.5 - y * 0.5), light,
                 vec4f(right.w, up.w, middle.w, length(right.xyz) / length(up.xyz)), place, normalize(cross(right.xyz, up.xyz)));
}
fn noise_pair(cell: vec2f) -> vec2f {
  let a = fract(vec3f(cell.xyx) * vec3f(0.1531, 0.1273, 0.1837));
  let b = a + dot(a, a.zxy + 23.71);
  return fract((b.xx + b.yz) * b.zy);
}

// Scatter seeds in rings. The gap between the nearest two distances marks a fracture.
fn shards(place: vec2f) -> vec3f {
  let angle = 12.0 * (atan2(place.y, place.x + 0.000001) / 6.2831853 + 0.5);
  let polar = vec2f(angle, sqrt(length(place)) * 6.0);
  var first = 9.0;
  var second = 9.0;
  var face = vec2f(0.0);
  var near_seed = vec2f(0.0);
  var next_seed = vec2f(0.0);
  for (var i = -1; i <= 1; i++) {
    for (var j = -1; j <= 1; j++) {
      let cell = floor(polar) + vec2f(f32(i), f32(j));
      let seed = noise_pair(vec2f(cell.x - 12.0 * floor(cell.x / 12.0), cell.y));
      let center = cell + 0.18 + 0.64 * seed;
      let d = dot(polar - center, polar - center);
      if (d < first) {
        second = first; next_seed = near_seed;
        first = d; near_seed = center; face = seed;
      } else if (d < second) {
        second = d; next_seed = center;
      }
    }
  }
  // Convert the distance to the bisector back from rings and turns to glass height.
  let radius = max(length(place), 0.00001);
  let scale = vec2f(12.0 / (6.2831853 * radius), 3.0 / sqrt(radius));
  let gap = (second - first) / (2.0 * length((near_seed - next_seed) * scale));
  return vec3f(face - 0.5, gap);
}

fn env_uv(r: vec3f) -> vec2f {
  var q = r.xz / (abs(r.x) + abs(r.y) + abs(r.z));
  if (r.y < 0.0) { q = (1.0 - abs(q.yx)) * select(vec2f(-1.0), vec2f(1.0), q >= vec2f(0.0)); }
  return q * 0.5 + 0.5;
}

@fragment fn fs(p: Display) -> @location(0) vec4f {
  let pixel = p.at.xy * frame.size.zw;
  var uv = vec2f(1.0 - pixel.x, pixel.y);
  let width = max(fwidth(p.uv.y), 0.0006);
  var edge = 0.0;
  if (p.light.w > 0.001) {
    let cell = shards((p.uv - p.impact.xy) * vec2f(p.impact.w, 1.0));
    uv += cell.xy * (0.035 * p.light.w);
    // A sliver about one pixel wide, even where the shards fan out.
    edge = p.light.w * (1.0 - smoothstep(0.0, width, cell.z));
  }
  var colour: vec3f;
  if (frame.right.w == 0.0) {
    let ray = reflect(normalize(p.place), p.normal);
    colour = textureSampleLevel(feed, smooth_feed, env_uv(ray) + uv - vec2f(1.0 - pixel.x, pixel.y), 0.0).rgb;
  } else {
    colour = textureSampleLevel(feed, smooth_feed, uv, 0.0).rgb;
    if (p.impact.z > 0.0) {
      let r = frame.size.zw * (6.0 * p.impact.z);
      let q = vec2f(r.x, -r.y);
      let sum = textureSampleLevel(feed, smooth_feed, uv + r, 0.0).rgb
              + textureSampleLevel(feed, smooth_feed, uv - r, 0.0).rgb
              + textureSampleLevel(feed, smooth_feed, uv + q, 0.0).rgb
              + textureSampleLevel(feed, smooth_feed, uv - q, 0.0).rgb;
      colour = mix(colour, sum * 0.25, 0.7 * p.impact.z);
    }
  }
  let glass = colour * p.light.rgb;
  let glint = dot(glass, vec3f(0.3, 0.6, 0.1)) * edge * 1.6;
  // The reflected scene already has the haze of the whole path. Only the
  // scratches on the surface and the sky map need the path to the glass.
  if (frame.right.w == 0.0) { return vec4f(in_haze(glass + glint, p.place), 1.0); }
  return vec4f(glass + glint * (1.0 - haze_at(p.place)), 1.0);
}
