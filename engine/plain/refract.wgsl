@group(3) @binding(0) var backdrop: texture_2d<f32>;
@group(3) @binding(1) var smooth_back: sampler;
@group(2) @binding(0) var depth: texture_depth_2d;

// Reversed depth. Keep even the neighbours of the filtered sample from pulling a nearer object into the glass.
// Its alpha goes along, for that is how warm it is there (heat.blood).
fn behind(at: vec4f, towards: vec2f) -> vec4f {
  let here = at.xy * frame.size.zw;
  var uv = clamp(towards, 0.5 * frame.size.zw, vec2f(1.0) - 0.5 * frame.size.zw);
  let pixel = vec2i(floor(uv * frame.size.xy - 0.5));
  let end = vec2i(frame.size.xy) - 1;
  for (var y = 0; y <= 1; y++) {
    for (var x = 0; x <= 1; x++) {
      if (textureLoad(depth, clamp(pixel + vec2i(x, y), vec2i(0), end), 0) > at.z) { uv = here; }
    }
  }
  return textureSampleLevel(backdrop, smooth_back, uv, 0.0);
}
// The haze between the eye and the glass. Glass changes only the light from behind it, or one would still see it in the thickest fog.
// Never more than all that is seen there: clouds darken the haze, and the sky has none.
fn haze_before(seen: vec3f, place: vec3f) -> vec3f { return min(in_haze(vec3f(0.0), place), seen); }
