struct Display {
  @builtin(position) at: vec4f,
  @location(0) uv: vec2f,
  @location(2) place: vec3f,
  @location(1) @interpolate(flat) light: vec4f,
}
@group(2) @binding(0) var feed: texture_2d<f32>;
@group(2) @binding(1) var smooth_feed: sampler;

@vertex fn vs(@builtin(vertex_index) i: u32, @location(0) middle: vec4f,
              @location(1) right: vec4f, @location(2) up: vec4f, @location(3) light: vec4f) -> Display {
  let x = select(-1.0, 1.0, i == 1u || i == 2u || i == 4u);
  let y = select(1.0, -1.0, i == 0u || i == 1u || i == 3u);
  let place = middle.xyz + x * right.xyz + y * up.xyz;
  return Display(frame.matrix * vec4f(place, 1.0), vec2f(0.5 + x * 0.5, 0.5 - y * 0.5), place, light);
}

@fragment fn fs(p: Display) -> @location(0) vec4f {
  let feed_light = textureSample(feed, smooth_feed, p.uv).rgb;
  // Fade before the rows grow finer than two pixels and beat against the display.
  let row = p.uv.y * f32(textureDimensions(feed).y) * 0.25;
  let lines = p.light.w * (1.0 - smoothstep(0.25, 0.5, fwidth(row)));
  let scan = 1.0 - lines * (0.5 + 0.5 * cos(row * 6.2831853));
  return vec4f(min(in_haze(feed_light * p.light.rgb * scan, p.place), vec3f(20000.0)), 1.0);
}
