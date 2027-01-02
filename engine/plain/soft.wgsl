// A fixed disk in the lamp's map keeps the edge still when the eye moves.
const LAMP_DISK = array<vec2f, 12>(
  vec2f(0.20412, 0.00000), vec2f(-0.26071, 0.23881), vec2f(0.03994, -0.45468),
  vec2f(0.32855, 0.42863), vec2f(-0.60300, -0.10675), vec2f(0.57129, -0.36326),
  vec2f(-0.19122, 0.71070), vec2f(-0.36420, -0.70168), vec2f(0.79047, 0.28894),
  vec2f(-0.82255, 0.33922), vec2f(0.39678, -0.84709), vec2f(0.29260, 0.93419));

// Older phones can only compare against a lamp map. Depth is linear in reciprocal distance,
// so each step towards the lamp adds the same width to the edge of the shadow.
fn soft_lamp(uv: vec2f, layer: i32, how: vec4f, near: f32, slope: f32, size: f32, texel: f32, narrow: f32) -> f32 {
  let deep = how.y + how.z / max(near - (0.0007 + 0.0016 * slope), 0.001);
  let least = 1.15 + 2.45 * smoothstep(0.03, 0.36, slope);
  let width = (9.0 - least) * 0.5;
  let per_pixel = -how.z * 2.0 * texel / max(size * narrow, 0.000001);
  var sum = 0.0;
  var hits = 0.0;
  for (var k = 0u; k < 8u; k++) {
    // as far as the widest edge, or its rim would end too soon
    let at = clamp(uv + LAMP_DISK[k] * (12.6 * texel), vec2f(texel), vec2f(1.0 - texel));
    hits += 1.0 - textureSampleCompareLevel(lamp_maps, lamp_look, at, layer, deep);
    // Stagger the two probes across the disk so the edge widens without large steps.
    let first = least + width * (f32(k) + 0.5) / 8.0;
    sum += 1.0 - textureSampleCompareLevel(lamp_maps, lamp_look, at, layer, deep - per_pixel * first);
    sum += 1.0 - textureSampleCompareLevel(lamp_maps, lamp_look, at, layer, deep - per_pixel * (first + width));
  }
  let radius = least + width * (sum / max(hits, 1.0)) * smoothstep(0.0, 1.5, hits);
  var open = 0.0;
  for (var k = 0u; k < 12u; k++) {
    open += textureSampleCompareLevel(lamp_maps, lamp_look, uv + LAMP_DISK[k] * (radius * texel), layer, deep);
  }
  // Where the edge is wide these lie more than a point of the map apart, and each would show as a band.
  // The same looks turned halfway round fall between them.
  let wide = smoothstep(2.5, 4.0, radius);
  if (wide <= 0.0) { return open / 12.0; }
  var more = 0.0;
  for (var k = 0u; k < 12u; k++) {
    more += textureSampleCompareLevel(lamp_maps, lamp_look, uv - LAMP_DISK[k] * (radius * texel), layer, deep);
  }
  return mix(open / 12.0, (open + more) / 24.0, wide);
}
