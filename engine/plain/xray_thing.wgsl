@vertex fn vs(@location(0) corner: vec3f, @location(1) normal: vec3f, @location(2) uv: vec2f,
              @location(4) shine: vec4f, @location(5) x: vec4f, @location(6) y: vec4f, @location(7) z: vec4f,
              @location(9) surface: vec4f, @location(15) mark: vec4f) -> Mark {
  let c = vec4f(corner, 1.0);
  let still = vec3f(dot(x, c), dot(y, c), dot(z, c));
  let foot = vec3f(x.w, y.w, z.w);
  let wind = swayed(corner, foot, still.y - foot.y, mark_of(uv.y, shine.x), sway_of(surface.w));
  let place = still + wind.xyz;
  let a = vec3f(x.x, y.x, z.x);
  let b = vec3f(x.y, y.y, z.y);
  let d = vec3f(x.z, y.z, z.z);
  let n = a * (normal.x / dot(a, a)) + b * (normal.y / dot(b, b)) + d * (normal.z / dot(d, d));
  return Mark(frame.matrix * vec4f(place, 1.0), place, n, mark);
}
