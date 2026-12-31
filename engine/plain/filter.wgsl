// A filter over the whole picture: drops on the lens, night vision, a tint, less colour, dark edges. Only games that say `filters` have it
// (filter.blood puts it into finish.wgsl). After a change: node kit/plain/make-shader.mjs

// A moving grid of beads. Each one fades out before its cell edge. Its slope bends the view,
// the lip darkens it and the curved face catches a small reflection of the scene.
fn bead(place: vec2f, rain: f32, time: f32) -> vec4f {
  let lane = fract(floor(place.x) * 0.7548777);
  let grid = place + vec2f(0.0, 17.0 * lane - time * (0.3 + lane * lane * 2.4));
  let seed = fract(dot(floor(grid), vec2f(0.3183, 0.6735)));
  let centre = 0.5 + 0.34 * (fract(seed * vec2f(31.7, 53.9)) - 0.5);
  let radius = 0.105 + 0.22 * fract(seed * 71.57);
  let d = (fract(grid) - centre) / radius;
  let r = length(d);
  let wet = smoothstep(0.0, 0.22, rain - fract(seed * 97.13));
  let skin = wet * (1.0 - smoothstep(0.86, 1.0, r));
  let rim = smoothstep(0.42, 0.88, r);
  let spot = 1.0 - smoothstep(0.055, 0.23, length(d - vec2f(-0.30, -0.46)));
  let arc = smoothstep(0.25, 0.92, d.y) * (1.0 - smoothstep(0.0, 0.24, abs(r - 0.76)));
  return skin * vec4f(-d, rim * 0.73, spot * 5.5 + arc * 1.8);
}

fn on_lens(uv: vec2f, rain: f32, calm: bool) -> vec4f {
  let shape = frame.size.xy / min(frame.size.x, frame.size.y);
  let time = select(frame.more.w, 0.0, calm);
  let small = bead(uv * shape * 14.0, rain, time);
  let large = bead(uv * shape * 5.5 + vec2f(7.6, 2.8), rain * 0.75, time * 0.55);
  let bend = 0.58 * small.xy + large.xy;
  let strength = select(1.0, 0.5, calm);
  let shift = 0.015 * bend / (shape * max(1.0, length(bend)));
  return strength * vec4f(shift, max(small.zw, large.zw));
}

fn filtered(light_rgb: vec3f, off: vec2f, pixel: vec2f) -> vec3f {
  let strength = frame.filter_a;
  let luma = vec3f(0.2126, 0.7152, 0.0722);
  let tint = frame.filter_c.rgb;
  var c = light_rgb;
  if (strength.w > 0.0) {
    let phosphor = select(tint, vec3f(0.12, 1.0, 0.23), all(tint == vec3f(1.0)));
    var value = dot(c, luma);
    if (frame.filter_c.w < 0.5) {
      let noise = fract(52.9829189 * fract(dot(floor(pixel), vec2f(0.06711056, 0.00583715))));
      value += (noise - 0.5) * 0.024;
    }
    c = mix(c, phosphor * max(value, 0.0), strength.w);
  }
  c = mix(c, vec3f(dot(c, luma)), strength.y);
  c = mix(c, tint, strength.z);
  let edge = smoothstep(0.055, 0.38, dot(off, off));
  return mix(c, frame.filter_b.rgb, edge * strength.x);
}

