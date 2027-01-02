// Where the edge of an old box has broken away: its outline isn't straight any more. Stands before the pass that makes the depth (form.wgsl) and
// before wear.wgsl, because both have to come to the same answer. After a change: node kit/plain/make-shader.mjs
//
// An edge is cut off by a slanting plane whose depth changes along it. Where the eye's way goes into the piece that is gone, it goes on until it
// meets that plane, or it leaves the box again without meeting anything: then one sees what stands behind.

// RECORD for each worn thing: age, rain, touch, damp; knocks, foot, top, pattern; crown and the lists of its first three sides; how far from
// the first piece and the list of the fourth; the lists of the last two. Then two for each box that a side has to know of: where it begins and
// ends along u and v; how far it stands out, and whether an edge goes on in it (wear_records in wear.blood).
@group(0) @binding(1) var<storage, read> wears: array<vec4f>;
@group(0) @binding(2) var patterns: texture_2d_array<f32>;
@group(0) @binding(3) var pattern_sampler: sampler;

const RECORD = 5u;
// From where this is seen: the main camera is the middle of all. Mirrored in the floor its eye is as far below as it is above, mirrored in a wall as far
// behind it, and a monitor's camera stands where it stands. As in thing.wgsl.
fn eye_here() -> vec3f {
  if (frame.wet.z > 2.5) { return -2.0 * frame.see.w * frame.see.xyz; }
  return select(vec3f(0.0, select(0.0, 2.0 * frame.wet.x, frame.wet.z > 1.5), 0.0), frame.see.xyz, frame.see.w < 0.0);
}
// Where the list of a side begins and how many are in it. `which`: across x, y or z, and 3 more on the far side.
fn list_of(number: u32, which: i32) -> vec2u {
  let r = number * RECORD;
  let a = wears[r + 2u]; let b = wears[r + 3u].w; let c = wears[r + 4u];
  var codes = array<f32, 6>(a.y, a.z, a.w, b, c.x, c.y);
  let code = u32(codes[which]);
  return vec2u(code >> 3u, code & 7u);
}
// Whether the edges that `over_u` and `over_v` lie just beyond stand free there. An edge that another box goes on from isn't one, but boards lie side by
// side and stay boards. Only here, because the depth and every light have to come to the same answer.
fn free_of(kind: u32, list: vec2u, over_u: vec2f, over_v: vec2f) -> vec2f {
  var free = vec2f(1.0);
  if (kind == 4u) { return free; }
  for (var i = 0u; i < list.y; i++) {
    // those come first in the list
    if (wears[list.x + i * 2u + 1u].y <= 0.0) { break; }
    let r = wears[list.x + i * 2u];
    if (all(over_u > r.xy) && all(over_u < r.zw)) { free.x = 0.0; }
    if (all(over_v > r.xy) && all(over_v < r.zw)) { free.y = 0.0; }
  }
  return free;
}

// No edge loses more than this, metres.
const MOST_CUT = 0.075;

struct Cut {
  // nothing is left here, or the plane is met: how far off the edge it lies there, metres
  gone: bool,
  hit: bool,
  deep: f32,
  // the way out of the broken place, along the thing's own sides
  out: vec3f,
}
fn chance_of(a: f32, b: f32) -> f32 { return fract(sin(a * 127.1 + b * 311.7) * 43758.547); }

// How much is gone at a place along an edge. `id`: another number for each edge; `ends`: 1 where the end of the grain looks out.
fn bitten(t: f32, id: f32, kind: u32, how: f32, ends: f32, pixel: f32) -> f32 {
  let levels = f32(textureNumLevels(patterns));
  // from afar only what is wider than a pixel
  let size = clamp(log2(max(pixel, 0.0002) * 0.9 * exp2(levels - 1.0)), 0.0, levels - 3.0);
  let a = textureSampleLevel(patterns, pattern_sampler, vec2f(t * 0.90 + id * 0.377, id * 0.613 + 0.13), 0, size);
  let b = textureSampleLevel(patterns, pattern_sampler, vec2f(id * 0.271, t * 2.70 + id * 0.519), 0, min(size + 1.5, levels - 3.0));
  let rough = 0.0010 + 0.0050 * b.x * b.x;
  var c = 0.0;
  switch kind {
    // brick by brick, and the mortar between them stands back
    case 2u: {
      let high = 0.08; let row = floor(t / high); let from_joint = min(fract(t / high), 1.0 - fract(t / high)) * high;
      let own = chance_of(row, id);
      c = rough + 0.004 * (1.0 - smoothstep(0.004, 0.018, from_joint)) + select(0.0, 0.010 + 0.034 * chance_of(row + 7.0, id) * (0.4 + b.x), own > 0.72);
      c = max(c, 0.013 * (1.0 - smoothstep(0.0045, 0.0075, from_joint)));
    }
    case 1u, 12u, 15u: { c = rough * 1.3 + 0.010 * smoothstep(0.58, 0.72, a.x) + 0.055 * smoothstep(0.62, 0.72, a.y) * (0.5 + b.x); }
    case 16u: { c = rough * 1.6 + 0.018 * smoothstep(0.47, 0.60, a.x) + 0.048 * smoothstep(0.55, 0.66, a.y) * (0.5 + b.x); }
    case 3u: { c = rough + 0.022 * smoothstep(0.58, 0.70, a.y); }
    case 4u: {
      // the ends of boards are frayed, their sides only a little worn
      let fray = textureSampleLevel(patterns, pattern_sampler, vec2f(t * 1.667 + id * 0.377, id * 0.613), 4, max(size - 1.0, 0.0)).y;
      c = mix(rough * 0.7 + 0.010 * smoothstep(0.60, 0.72, a.y), 0.003 + 0.020 * fray * fray + 0.030 * smoothstep(0.58, 0.72, a.y), ends);
    }
    case 0u: { c = rough * 0.6 + 0.014 * smoothstep(0.58, 0.70, a.y); }
    default: {}
  }
  // and a wall was never built along a ruler
  return min((c * 1.35 + 0.010 * max(a.x - 0.42, 0.0)) * how, MOST_CUT);
}

// `slack`: a hair, metres, by which the pass for the light keeps more than the one for the depth. If the two differ in their last digit there is
// then a point of wall too much, which nobody sees, and never a hole through to nothing.
// `known`: which edges stand free, along u and v, or below 0 if that has still to be found out.
// `at`: metres from the middle; `d`: the eye's way, one metre long, both by the thing's own sides; `u`, `v`, `out`: its side here; `own`: its number.
fn cut_at(at: vec3f, h: vec3f, d: vec3f, u: vec3f, v: vec3f, out: vec3f, known: vec2f, which: i32, number: u32, kind: u32, pixel: f32, slack: f32) -> Cut {
  var cut = Cut(false, false, 0.0, out);
  let one = wears[number * RECORD]; let two = wears[number * RECORD + 1u];
  let how = one.x * (0.30 + 0.95 * two.x) * step(0.001, two.x);
  if (how <= 0.0 || kind == 5u || kind == 6u || kind == 11u) { return cut; }
  let su = u * select(-1.0, 1.0, dot(at, u) >= 0.0); let sv = v * select(-1.0, 1.0, dot(at, v) >= 0.0);
  let eu = dot(h, u) - dot(at, su); let ev = dot(h, v) - dot(at, sv);
  // from something thin only little can break
  let most = 0.30 * min(h.x, min(h.y, h.z)) + 0.001;
  if (min(eu, ev) > min(MOST_CUT, most)) { return cut; }
  let moved = wears[number * RECORD + 3u].xyz;
  var free = known;
  if (known.x < 0.0) {
    let here = vec2f(dot(at, u), dot(at, v));
    free = free_of(kind, list_of(number, which), here + vec2f(dot(su, u) * (eu + 0.003), 0.0), here + vec2f(0.0, dot(sv, v) * (ev + 0.003)));
  }
  // wood: along its longest side runs the grain
  let long = select(select(vec3f(0.0, 0.0, 1.0), vec3f(1.0, 0.0, 0.0), h.x > h.z), vec3f(0.0, 1.0, 0.0), h.y >= max(h.x, h.z));
  for (var i = 0; i < 2; i++) {
    let s = select(sv, su, i == 0); let along = select(u, v, i == 0); let e = select(ev, eu, i == 0);
    if (select(free.y, free.x, i == 0) <= 0.0 || e > most) { continue; }
    // the same number from both sides that meet here
    let id = fract((dot(out + s, vec3f(1.0, 3.0, 9.0)) + 13.0) * 0.0371 + (two.w % 1024.0) * 0.618034 + floor(two.w / 1024.0) * 0.381966) * 17.0;
    let ends = step(0.5, max(abs(dot(out, long)), abs(dot(s, long))));
    let c = min(bitten(dot(at + moved, along), id, kind, how, ends, pixel), most);
    if (e >= c - slack) { continue; }
    // from here on into the box: how fast it goes away from the edge, and how fast it goes deeper
    let off = -dot(d, s); let into = max(-dot(d, out), 0.0001);
    let far = (c - e) / max(off + into, 0.0001);
    if (off + into <= 0.0001 - slack || e + off * far < -0.0002 - slack) { cut.gone = true; return cut; }
    if (c > cut.deep) { cut.hit = true; cut.deep = c; cut.out = normalize(out + 0.55 * s); }
  }
  return cut;
}
