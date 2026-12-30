// Light becomes colours of the screen: glow, exposure, tone curve. How bright a pixel looks goes into alpha, for
// edges.wgsl. Behind frame.wgsl and tone.wgsl. After a change: node kit/plain/make-shader.mjs

@group(1) @binding(0) var light: texture_2d<f32>;
@group(1) @binding(1) var glow: texture_2d<f32>;
@group(1) @binding(2) var smooth_: sampler;

struct Spot {
  @builtin(position) at: vec4f,
  @location(0) uv: vec2f,
}

@vertex fn vs(@builtin(vertex_index) i: u32) -> Spot {
  // one triangle over the whole picture; uv from the top left
  let p = vec2f(f32((i << 1u) & 2u), f32(i & 2u));
  return Spot(vec4f(p * 2.0 - 1.0, 0.0, 1.0), vec2f(p.x, 1.0 - p.y));
}

fn on_screen(c: vec3f) -> vec3f { return select(1.055 * pow(c, vec3f(1.0 / 2.4)) - 0.055, c * 12.92, c < vec3f(0.0031308)); }

@fragment fn fs(p: Spot) -> @location(0) vec4f {
  let around = textureSampleLevel(glow, smooth_, p.uv, 0.0).rgb * frame.tone.y;
  // a little darker towards the corners, so that the eye stays in the middle
  let off = p.uv - 0.5;
  let gain = frame.tone.x * (1.0 - 0.45 * dot(off, off));
  // the light may be worked out larger than the screen. Each look goes through the tone curve before they are averaged:
  // a lamp's edge would stay jagged otherwise, because it is so much brighter than what is beside it
  let pixel = fwidth(p.uv);
  let apart = pixel * select(0.0, 0.25, pixel.x * frame.size.x > 1.1);
  var c = vec3f(0.0);
  if (pixel.x * frame.size.x < 0.95) {
    // worked out smaller than the screen: what is stretched gets its edges back
    let one = frame.size.zw;
    let mid = min(textureSampleLevel(light, smooth_, p.uv, 0.0).rgb, vec3f(60000.0));
    var beside = vec3f(0.0);
    for (var i = 0; i < 4; i++) {
      let o = vec2f(f32(i32(i == 0) - i32(i == 1)), f32(i32(i == 2) - i32(i == 3)));
      beside += min(textureSampleLevel(light, smooth_, p.uv + one * o, 0.0).rgb, vec3f(60000.0)) * 0.25;
    }
    c = 4.0 * toned(clamp((sharpened(mid, beside, 0.35) + around) * gain, vec3f(0.0), vec3f(60000.0)), frame.up.w);
  } else {
    for (var y = -1.0; y < 2.0; y += 2.0) {
      for (var x = -1.0; x < 2.0; x += 2.0) {
        c += toned(clamp((textureSampleLevel(light, smooth_, p.uv + apart * vec2f(x, y), 0.0).rgb + around) * gain, vec3f(0.0), vec3f(60000.0)), frame.up.w);
      }
    }
  }
  let s = on_screen(clamp(c * 0.25, vec3f(0.0), vec3f(1.0)));
  // half a step of the screen's 256, in a fixed pattern, or wide skies show bands
  let at = vec2u(p.at.xy);
  let grain = f32(((at.x * 7u + at.y * 11u + (at.x ^ at.y) * 5u) & 15u)) / 16.0 - 0.47;
  return vec4f(s + grain / 255.0, dot(s, vec3f(0.299, 0.587, 0.114)));
}
