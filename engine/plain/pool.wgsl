// Bounded patches of liquid. The rim stays put while the surface moves past it.
struct Patch {
  @builtin(position) at: vec4f,
  @location(0) place: vec3f,
  @location(1) uv: vec2f,
  @location(2) @interpolate(flat) shape: vec3f,
  @location(3) @interpolate(flat) color: vec4f,
  @location(4) @interpolate(flat) flow: vec3f,
}

@vertex fn vs(@builtin(vertex_index) i: u32, @location(0) at: vec4f, @location(1) size: vec4f,
              @location(2) color: vec4f, @location(3) flow: vec4f) -> Patch {
  let uv = array<vec2f, 6>(vec2f(-1,-1), vec2f(1,-1), vec2f(-1,1), vec2f(-1,1), vec2f(1,-1), vec2f(1,1))[i];
  let side = uv * size.xy * 0.5;
  let place = at.xyz + vec3f(dot(side, size.zw), 0.0, side.y * size.z - side.x * size.w);
  return Patch(frame.matrix * vec4f(place, 1.0), place, uv, vec3f(size.xy, at.w), color, flow.xyz);
}

@fragment fn fs(p: Patch) -> @location(0) vec4f {
  let t = frame.more.w;
  let q = (p.place.xz + sun.eye.xz - t * p.flow.xy) * 4.0;
  let bend = sin(q.yx * 0.78 + t * vec2f(0.9, -0.7)) + 0.42 * cos(q * 2.3 - t);
  let rolls = sin(q + bend * 1.7 + sin(q.yx * 2.9 + bend) * 0.42);
  let normal = normalize(vec3f(rolls.x * p.flow.z * 0.32, 1.0, rolls.y * p.flow.z * 0.32));
  let shade = sun_shadow(p.place, vec3f(0, 1, 0), p.at.xy) * cloud_shade(p.place);
  let day = sun.sun_light.rgb * shade;
  let edge = (1.0 - abs(p.uv)) * p.shape.xy;
  let margin = select(min(edge.x, edge.y), (1.0 - length(p.uv)) * min(p.shape.x, p.shape.y), p.shape.z > 0.5);
  let foam = 1.0 - smoothstep(0.0, 0.13 + 0.06 * bend.x, margin);
  let view = -p.place / max(length(p.place), 0.001);
  let sky = reflect(-view, normal);
  let bright = pow(saturate(dot(sky, sun.to_sun.xyz)), 110.0);
  let sheen = 0.08 + 0.84 * pow(saturate(1.0 - abs(dot(view, normal))), 4.0);
  let light = ambient_from(normal) + day * saturate(dot(normal, sun.to_sun.xyz)) / PI;
  var c = mix(p.color.rgb * light, ambient_from(sky), sheen) + day * bright;
  c = mix(c, light, foam * 0.64);
  let glow = p.color.a;
  if (glow > 0.0) {
    let heat = abs(rolls.x + rolls.y + 0.24 * sin(4.0 * q.y + bend.y));
    let molten = 1.0 - smoothstep(0.1, 1.4, heat);
    // Hot cracks in red lava go from orange to yellow. Cold crust stays dark.
    let hot = saturate(molten + 0.3 * foam);
    let red = max(0.0, p.color.r - max(p.color.g, p.color.b));
    let fire = p.color.rgb + vec3f(0.0, red * 0.68 * hot * hot, 0.0);
    c = mix(c, c * 0.045 + fire * glow * (0.012 + hot * hot), saturate(glow));
  }
  if (margin < 0.0) { discard; }
  return vec4f(in_haze(c, p.place), mix(0.86, 0.99, saturate(glow)));
}
