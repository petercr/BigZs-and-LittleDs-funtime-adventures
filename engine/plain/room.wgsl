// A wall hit seen from the point where the room picture was taken.
// Parallel rays never meet that pair of walls, even on a face of the box.
fn wall_ray(place: vec3f, ray: vec3f) -> vec3f {
  let wall = select(frame.room_low.xyz, frame.room_high.xyz, ray >= vec3f(0.0));
  let along_wall = abs(ray) < vec3f(0.000001);
  let times = select((wall - place) / select(ray, vec3f(1.0), along_wall), vec3f(1e30), along_wall);
  let hit = place + ray * min(times.x, min(times.y, times.z));
  return hit - frame.room_at.xyz;
}

// w: whether this place is in the room, and not what a wet floor mirrors.
fn room_ray(place: vec3f, r: vec3f) -> vec4f {
  // A floor or wall on the box can fall just outside it after rounding.
  let edge = clamp(place, frame.room_low.xyz, frame.room_high.xyz);
  if (frame.room_low.w > 0.0 && mirrored.a == 0.0 && all(abs(place - edge) <= vec3f(0.02))) { return vec4f(wall_ray(edge, r), 1.0); }
  return vec4f(r, 0.0);
}

// Brings a blurred reflection towards the light at this place. Sharp mirrors stay alone.
fn room_gain(s: Surface, place: vec3f, shade: f32, given: vec3f, diffuse: vec3f) -> f32 {
  if (s.roughness <= 0.045) { return 1.0; }
  let weights = vec3f(0.3, 0.5, 0.2);
  let direct = given + sun.sun_light.rgb * shade * saturate(dot(s.normal, sun.to_sun.xyz)) / PI;
  let here = dot(diffuse * s.occlusion + 0.3 * direct, weights);
  let gain = clamp(here / max(0.0001, frame.room_high.w), 0.15, 2.5);
  return mix(1.0, gain, smoothstep(0.045, 0.3, s.roughness) * frame.room_low.w);
}
