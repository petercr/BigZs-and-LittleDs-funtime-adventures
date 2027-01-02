// Inside the critical angle we see the sky. Outside it the surface reflects the deep water.
fn below(s: Spot, there: f32) -> vec4f {
  let along = length(s.way);
  let surface = frame.sea_at.x / max(s.way.y, 0.00001);
  let clear = max(frame.sea_at.z, 0.05);
  let day = sun.sun_light.rgb / PI * max(sun.to_sun.y, 0.0) + ambient_from(vec3f(0, 1, 0));
  let deep = frame.sea.rgb * day;
  if (s.way.y <= 0.00001 || there <= surface) {
    return vec4f(deep, 1.0 - exp(-there * along / clear));
  }
  let ray = s.way / along;
  let far = surface * along;
  let pixel = far * length(frame.up.xyz) * frame.size.w / max(ray.y, 0.03);
  let slope = slope_at(s.way.xz * surface + sun.eye.xz, pixel);
  let normal = normalize(vec3f(-slope.x, 1.0, -slope.y));
  let air = refract(ray, -normal, 1.333);
  let facing = dot(ray, normal);
  let window = smoothstep(0.6615, 0.68, facing);
  let sky_at = air.xz / max(dot(abs(air), vec3f(1)), 0.001) * 0.5 + 0.5;
  let sky = textureSampleLevel(around, soft_, sky_at, 0.0).rgb;
  let reflected = deep + frame.sea.rgb * ambient_from(reflect(ray, normal));
  let light = mix(reflected, sky * vec3f(0.72, 0.96, 1.0), window);
  return vec4f(mix(deep, light, exp(-far / clear)), 1.0);
}
