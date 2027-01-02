fn light_net(q: vec2f, t: f32) -> f32 {
  let a = sin(q.x * 2.1 + t * 1.1 + sin(q.y * 1.7 - t * 0.8) * 1.6);
  let b = cos(q.y * 2.4 - t * 0.9 + cos(q.x * 1.9 + t * 0.7) * 1.5);
  return pow(saturate(1.0 - abs(a + b) * 0.5), 4.0);
}

// Above the water only a little of the light bounces back onto a wall.
fn caustic(place: vec3f, n: vec3f) -> vec3f {
  let depth = frame.sea_at.x - place.y;
  let up = sun.to_sun.y;
  if (depth < -1.0 || up <= 0.0) { return vec3f(0.0); }
  let world = place.xz + sun.eye.xz;
  let slope = sun.to_sun.xz / max(up, 0.16);
  let t = frame.more.w;
  var ripple = 0.0;
  if (depth < 0.05) {
    let wall = (1.0 - abs(n.y)) * (1.0 - smoothstep(0.0, 1.0, -depth));
    ripple = 0.3 * wall * light_net((world - depth * slope) * 2.6 + 1.9, -t * 0.7);
  }
  if (depth > -0.05) {
    let below = light_net((world + depth * slope) * 1.5, t);
    ripple = mix(ripple, below, smoothstep(-0.05, 0.05, depth));
  }
  let tint = exp(-max(depth, 0.0) / frame.sea_at.z * vec3f(1.7, 1.0, 0.9));
  return tint * (0.35 * ripple * up);
}
