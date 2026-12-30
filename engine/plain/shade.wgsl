// The shadow pass: only where the corners are. Behind the sun's CAST_WGSL. After a change: node kit/plain/make-shader.mjs

@vertex fn vs(@location(0) corner: vec3f, @location(5) x: vec4f, @location(6) y: vec4f, @location(7) z: vec4f) -> @builtin(position) vec4f {
  let c = vec4f(corner, 1.0);
  return shadow_place(vec3f(dot(x, c), dot(y, c), dot(z, c)));
}
