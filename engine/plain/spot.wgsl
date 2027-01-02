// Same axes as the spot's one shadow map (spots.blood).
fn spot_place(i: u32, delta: vec3f) -> vec3f {
  let aim = frame.lamp_cones[i].xyz;
  let pole = select(vec3f(0, 1, 0), vec3f(1, 0, 0), abs(aim.y) > 0.99);
  let right = normalize(cross(aim, pole));
  return vec3f(dot(delta, right), dot(delta, cross(right, aim)), dot(delta, aim));
}

fn spot_light(i: u32, way: vec3f) -> f32 {
  let cone = frame.lamp_cones[i];
  return smoothstep(cone.w, frame.lamp_soft[i].x, dot(way, cone.xyz));
}

// The place in its one map, and how wide that is. Nothing for a lamp that lights all round.
fn spot_map(i: u32, p: vec3f) -> vec4f {
  if (frame.lamp_cones[i].w <= -1.5) { return vec4f(0.0); }
  return vec4f(spot_place(i, p), frame.lamp_soft[i].z);
}

fn spot_weight(i: u32, way: vec3f) -> f32 {
  if (frame.lamp_cones[i].w <= -1.5) { return 1.0; }
  return spot_light(i, way);
}
