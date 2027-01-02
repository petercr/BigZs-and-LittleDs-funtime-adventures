@group(3) @binding(6) var lamp_maps: texture_depth_2d_array;
@group(3) @binding(7) var lamp_look: sampler_comparison;

// Intersect the eye ray with the lamp's reach, then the forward half of the cone.
// For a ray parallel to the rim the quadratic becomes a line.
fn shaft(i: u32, ray: vec3f, end: f32, first: f32) -> vec3f {
  let lamp = frame.lamps[2u * i];
  let cone = frame.lamp_cones[i];
  let o = -lamp.xyz;
  let along = dot(o, ray);
  let radius2 = lamp.w * lamp.w - dot(o, o) + along * along;
  if (radius2 <= 0.0) { return vec3f(0); }
  var lo = max(0.0, -along - sqrt(radius2));
  var hi = min(end, -along + sqrt(radius2));
  let z = dot(o, cone.xyz);
  let v = dot(ray, cone.xyz);
  if (v > 0.0) { lo = max(lo, -z / v); }
  else if (v < 0.0) { hi = min(hi, -z / v); }
  else if (z <= 0.0) { return vec3f(0); }
  if (hi <= lo) { return vec3f(0); }

  // Inside when a*t*t + 2*b*t + c >= 0. For a positive a only one root faces forward.
  let k = cone.w * cone.w;
  let a = v * v - k;
  let b = v * z - k * along;
  let c = z * z - k * dot(o, o);
  let d = b * b - a * c;
  if (abs(a) < 0.000001) {
    if (b > 0.0) { lo = max(lo, -0.5 * c / b); }
    else if (b < 0.0) { hi = min(hi, -0.5 * c / b); }
    else if (c <= 0.0) { return vec3f(0); }
  } else if (d > 0.0) {
    if (a < 0.0 || v > 0.0) { lo = max(lo, (-b + sqrt(d)) / a); }
    if (a < 0.0 || v < 0.0) { hi = min(hi, (-b - sqrt(d)) / a); }
  } else if (a < 0.0) { return vec3f(0); }
  if (hi <= lo) { return vec3f(0); }

  let shade = frame.lamp_shades[i];
  let looks = 6 + 3 * i32(frame.right.w);
  let step_size = (hi - lo) / f32(looks);
  var sum = 0.0;
  for (var j = 0; j < looks; j++) {
    let place = ray * (lo + (f32(j) + first) * step_size);
    let delta = o + place;
    let r2 = dot(delta, delta);
    let edge = saturate(1.0 - pow(r2 / (lamp.w * lamp.w), 2.0));
    var lit = spot_light(i, delta * inverseSqrt(max(r2, 0.000001)));
    if (shade.x >= 0.0) {
      let q = spot_place(i, delta);
      let uv = q.xy / (max(q.z, 0.0001) * frame.lamp_soft[i].z) * 0.97 * vec2f(0.5, -0.5) + 0.5;
      lit *= textureSampleCompareLevel(lamp_maps, lamp_look, uv, i32(shade.x), shade.y + shade.z / max(q.z, 0.0001));
    }
    sum += lit * edge * edge * (1.0 - haze_at(place)) / (r2 + 0.15);
  }
  // Dust sends little light back to the person holding the flashlight.
  let back = smoothstep(0.0, 0.95, dot(cone.xyz, ray));
  let scatter = mix(0.035, 0.0007, back);
  return frame.lamps[2u * i + 1u].rgb * (sum * step_size * frame.lamp_soft[i].y * scatter);
}

fn shafts(way: vec3f, end: f32, first: f32) -> vec3f {
  var light = vec3f(0.0);
  if (frame.beams.w > 0.0) {
    for (var i = 0u; i < u32(frame.nebula.w); i++) {
      if (frame.lamp_soft[i].y > 0.0) { light += shaft(i, way, end, first); }
    }
  }
  return light;
}
