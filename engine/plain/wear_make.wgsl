// The patterns of old surfaces, drawn once into a texture of seven layers when the first worn thing comes (wear.blood). Each goes on without a
// seam on every side, and wear.wgsl lays them over each other in sizes that never meet again. After a change: node kit/plain/make-shader.mjs
//
// 0 clouds: large, others as large, fine, single grains. 1 pieces: how far from the middle of a stone, how far from a crack, a chance for
// each piece, pits. 2 what runs lengthwise (upwards in the picture): streaks, fibres, splits, drops that ran. 3 what comes off: in which
// order, how far from a crack in the skin, a chance for each plate, round spots. 4 boards, 0.6 m across and 2.4 m along the grain: rings, fibres,
// how far from a split, knots. 5 hewn stone, 0.9 m: how high, how light, pores, in which order it scales off. 6 paint, 0.45 m: strokes of the
// brush, how far from a hair crack, crystals of salt, specks.
// 9: the four of them that are as thin as a hair (1.y, 3.y, 6.y, 4.z), for a texture of their own that stays sharp where the others are small.
const LAYER = 0u;
// Pixels on a side.
const SIDE = 1024.0;

struct Drawn { @builtin(position) at: vec4f, @location(0) @interpolate(flat) side: f32 }
// In sixteen strips, for no picture should have to wait for all of them. Instance 1 draws it small, 128 pixels on a side.
@vertex fn vs(@builtin(vertex_index) i: u32, @builtin(instance_index) small: u32) -> Drawn {
  let c = vec2f(f32((0x1Au >> (i % 6u)) & 1u), f32((0x34u >> (i % 6u)) & 1u));
  return Drawn(vec4f(c.x * 2.0 - 1.0, 1.0 - (f32(i / 6u) + c.y) * 0.125, 0.0, 1.0), select(SIDE, 128.0, small == 1u));
}

fn round_(c: vec2i, many: vec2i) -> vec2i { return ((c % many) + many) % many; }
fn dice(c: vec2i, seed: u32) -> vec3f {
  var h = u32(c.x) * 0x8da6b343u + u32(c.y) * 0xd8163841u + seed * 0xcb1ab31fu;
  h = (h ^ (h >> 13u)) * 0x5bd1e995u;
  h = (h ^ (h >> 15u)) * 0x27d4eb2du;
  h ^= h >> 14u;
  return vec3f(f32(h & 1023u), f32((h >> 10u) & 1023u), f32((h >> 20u) & 1023u)) / 1023.0;
}
// Soft hills between whole numbers, about -1 to 1.
fn hills(p: vec2f, many: vec2i, seed: u32) -> f32 {
  let c = vec2i(floor(p));
  let f = p - floor(p);
  let k = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
  var v: array<f32, 4>;
  for (var i = 0; i < 4; i++) {
    let o = vec2i(i & 1, i >> 1);
    let turn = dice(round_(c + o, many), seed).x * 6.2831853;
    v[i] = dot(vec2f(cos(turn), sin(turn)), f - vec2f(o));
  }
  return mix(mix(v[0], v[1], k.x), mix(v[2], v[3], k.x), k.y) * 1.5;
}
fn clouds(at: vec2f, many: vec2i, sizes: i32, keeps: f32, seed: u32) -> f32 {
  var sum = 0.0; var most = 0.0; var part = 1.0; var n = many;
  for (var i = 0; i < sizes; i++) {
    sum += part * hills(at * vec2f(n), n, seed + u32(i));
    most += part * part;
    part *= keeps; n *= 2;
  }
  // as wide for any number of sizes
  return clamp(0.5 + 0.42 * sum / sqrt(most), 0.0, 1.0);
}
// Middle of the nearest piece, of the second nearest, a chance for it, and another one.
fn pieces(at: vec2f, many: vec2i, seed: u32, loose: f32) -> vec4f {
  let p = at * vec2f(many);
  let c = vec2i(floor(p));
  var first = 9.0; var second = 9.0; var own = vec2f(0.0);
  for (var y = -1; y < 2; y++) { for (var x = -1; x < 2; x++) {
    let o = c + vec2i(x, y);
    let r = dice(round_(o, many), seed);
    let far = length(vec2f(o) + 0.5 + (r.xy - 0.5) * loose - p);
    if (far < first) { second = first; first = far; own = vec2f(r.z, fract(r.x * 7.0 + r.y * 13.0)); } else if (far < second) { second = far; }
  } }
  return vec4f(first, second, own);
}
// 0 on a line that wanders and never closes to a net. A crack in something brittle has corners, so its small bends count much.
fn lines(at: vec2f, many: i32, seed: u32) -> f32 {
  return abs(hills(at * f32(many), vec2i(many), seed) + 0.42 * hills(at * f32(many * 2), vec2i(many * 2), seed + 1u)
    + 0.20 * hills(at * f32(many * 5), vec2i(many * 5), seed + 2u) + 0.08 * hills(at * f32(many * 13), vec2i(many * 13), seed + 3u));
}
fn bent(at: vec2f, many: i32, much: f32, seed: u32) -> vec2f {
  return at + much * vec2f(clouds(at, vec2i(many), 4, 0.55, seed) - 0.5, clouds(at, vec2i(many), 4, 0.55, seed + 40u) - 0.5);
}

fn made(layer: u32, at: vec2f) -> vec4f {
  if (layer == 0u) {
    return vec4f(clouds(at, vec2i(4), 8, 0.56, 1u), clouds(at, vec2i(6), 7, 0.60, 21u), clouds(at, vec2i(40), 4, 0.62, 41u), clouds(at, vec2i(170), 2, 0.8, 61u));
  }
  if (layer == 1u) {
    let round = pieces(bent(at, 9, 0.030, 3u), vec2i(11), 5u, 0.9);
    let broken = pieces(bent(at, 6, 0.075, 7u), vec2i(5), 9u, 0.95);
    // a crack runs out where the clouds say so, and small ones leave it only close by
    let w = bent(at, 5, 0.040, 11u);
    let here = clouds(at, vec2i(3), 4, 0.55, 17u);
    // along the borders of pieces, which meet in corners, but only some of them
    let torn = pieces(bent(bent(at, 7, 0.050, 11u), 41, 0.012, 195u), vec2i(4), 9u, 0.95);
    let main = (torn.y - torn.x) * 1.1;
    let part = pieces(bent(at, 31, 0.016, 197u), vec2i(11), 13u, 0.95);
    let twig = (part.y - part.x) * 0.5 + 0.5 * smoothstep(0.0, 0.30, main);
    let crack = min(main + 2.5 * saturate(0.50 - here), twig + 2.0 * saturate(0.56 - here));
    let pit = pieces(at, vec2i(54), 15u, 0.8);
    let hole = (1.0 - smoothstep(0.10, 0.22 + 0.25 * pit.w, pit.x)) * step(0.62, pit.z);
    return vec4f(saturate(round.x), saturate(crack * 5.0), broken.z, hole);
  }
  if (layer == 2u) {
    let sway = (clouds(at, vec2i(5), 4, 0.5, 71u) - 0.5) * 0.030;
    let x = at + vec2f(sway, 0.0);
    let streak = clouds(x, vec2i(26, 1), 5, 0.72, 73u);
    let fibre = clouds(at + vec2f(sway * 0.35, 0.0), vec2i(110, 3), 3, 0.75, 77u);
    // a split opens and closes again on its way
    let ridge = abs(hills((at + vec2f(sway * 0.4, 0.0)) * vec2f(26.0, 2.0), vec2i(26, 2), 81u) + 0.35 * hills(at * vec2f(60.0, 6.0), vec2i(60, 6), 82u));
    let split = saturate(ridge * 2.2 + 0.9 * saturate(clouds(at, vec2i(9, 2), 3, 0.6, 85u) - 0.42) * 2.0);
    // drops that ran: each in its own lane, thin, thick at its end
    let lane = at.x * 34.0; let n = i32(floor(lane)); let d = dice(vec2i(n, 3), 87u);
    let far = fract(at.y - d.x);
    let long = 0.12 + 0.5 * d.y;
    let thin = abs(fract(lane) - 0.5 + (clouds(at, vec2i(8), 3, 0.5, 89u) - 0.5) * 0.35);
    let drop = step(0.35, d.z) * (1.0 - smoothstep(0.05, 0.16 + 0.10 * d.z, thin)) * smoothstep(0.0, 0.02, far) * (1.0 - smoothstep(long * 0.7, long, far));
    return vec4f(streak, fibre, split, drop);
  }
  if (layer == 4u) {
    // the grain goes round a knot as water round a stone
    var g = at.x + (clouds(at, vec2i(2, 3), 3, 0.5, 111u) - 0.5) * 0.040;
    var knot = 0.0; var inner = 9.0;
    // knots only in the left half: most boards have none (timber in wear.wgsl)
    for (var i = 0; i < 5; i++) {
      let a = dice(vec2i(i, 1), 113u) * vec3f(0.34, 1.0, 1.0) + vec3f(0.08, 0.0, 0.0); let b = dice(vec2i(i, 2), 113u);
      let size = 0.008 + 0.017 * b.x * b.x;
      var d = at - a.xy; d -= round(d);
      let way = d * vec2f(0.6, 2.4);
      let far = length(vec2f(way.x, way.y * (0.32 + 0.30 * b.y))) / size;
      g -= d.x * min(1.0 / max(far * far, 0.0001), 1.0) * exp(-max(far - 1.0, 0.0) * 0.16);
      knot = max(knot, 1.0 - smoothstep(0.80, 1.12, far));
      inner = min(inner, far);
    }
    let ring = fract(g * 78.0 + (clouds(at, vec2i(4, 1), 2, 0.5, 115u) - 0.5) * 20.0);
    let tone = smoothstep(0.08, 0.78, ring) * (1.0 - smoothstep(0.82, 1.0, ring));
    let eye = 0.55 + 0.35 * clouds(at, vec2i(37, 60), 3, 0.7, 187u);
    let loose = 0.35 + 1.1 * clouds(at, vec2i(14, 3), 3, 0.6, 189u);
    let fibre = 0.5 + loose * (0.50 * hills(vec2f(g * 230.0, at.y * 17.0), vec2i(230, 17), 117u) + 0.42 * hills(vec2f(g * 97.0, at.y * 7.0), vec2i(97, 7), 119u) + 0.25 * hills(vec2f(g * 31.0, at.y * 4.0), vec2i(31, 4), 191u));
    // a split runs straight, whatever the grain does round a knot
    let line_ = at.x + (clouds(at, vec2i(3, 2), 3, 0.6, 199u) - 0.5) * 0.030;
    let split = abs(hills(vec2f(line_ * 7.0, at.y * 1.0), vec2i(7, 1), 121u) + 0.16 * hills(vec2f(line_ * 23.0, at.y * 7.0), vec2i(23, 7), 123u)) + 1.5 * saturate(0.52 - clouds(at, vec2i(5, 3), 3, 0.6, 125u));
    return vec4f(mix(tone, eye, knot), saturate(fibre), saturate(split * 4.0), knot);
  }
  if (layer == 5u) {
    // blows of the chisel in some places, beds in others, and what rain left between them
    let blows = hills(bent(at, 7, 0.030, 131u) * vec2f(34.0, 9.0), vec2i(34, 9), 133u) * smoothstep(0.40, 0.62, clouds(at, vec2i(4), 3, 0.5, 137u));
    let beds = hills(bent(at, 4, 0.030, 141u) * vec2f(4.0, 31.0), vec2i(4, 31), 143u) * smoothstep(0.60, 0.40, clouds(at, vec2i(4), 3, 0.5, 137u));
    let high = clouds(at, vec2i(5), 8, 0.62, 135u) + 0.13 * blows + 0.10 * beds;
    let crowd = clouds(at, vec2i(6), 5, 0.6, 145u);
    var pore = 0.0;
    for (var i = 0; i < 3; i++) {
      let many = select(select(118, 61, i == 1), 29, i == 0);
      let c = pieces(at, vec2i(many), 147u + u32(i), 0.9);
      let size = 0.05 + 0.24 * c.w * c.w;
      pore = max(pore, (1.0 - smoothstep(size * 0.55, size, c.x + 0.42 * (clouds(at, vec2i(47), 3, 0.7, 193u) - 0.5))) * step(0.93 - 0.62 * smoothstep(0.42, 0.68, crowd), c.z));
    }
    return vec4f(saturate(high), clouds(at, vec2i(84), 3, 0.85, 151u), pore, clouds(bent(at, 9, 0.060, 153u), vec2i(3), 8, 0.66, 155u));
  }
  if (layer == 6u) {
    let stroke = 0.5 + 0.40 * hills(vec2f(at.x * 74.0 + 6.0 * hills(at * 3.0, vec2i(3), 159u), at.y * 7.0), vec2i(74, 7), 161u) + 0.32 * hills(at * 41.0, vec2i(41), 163u) + 0.18 * hills(at * 120.0, vec2i(120), 165u);
    let net = pieces(bent(at, 16, 0.012, 167u), vec2i(42), 169u, 0.95);
    let grain = pieces(at, vec2i(140), 181u, 0.9);
    let heap = smoothstep(0.46, 0.62, clouds(at, vec2i(9), 7, 0.72, 183u));
    let salt = heap * (0.30 + 0.70 * (1.0 - smoothstep(0.18, 0.46, grain.x)) * step(0.25, grain.z));
    let speck = pieces(at, vec2i(31), 185u, 0.9);
    return vec4f(saturate(stroke), saturate((net.y - net.x) * 1.6), salt, step(0.66, speck.z) * (1.0 - smoothstep(0.02, 0.04 + 0.13 * speck.w * speck.w, speck.x)));
  }
  let q = bent(at, 8, 0.045, 91u);
  let plate = pieces(q, vec2i(15), 93u, 0.95);
  let order = clouds(at, vec2i(4), 8, 0.60, 95u) * 0.80 + 0.20 * plate.z;
  let skin = pieces(bent(at, 20, 0.018, 97u), vec2i(26), 99u, 0.95);
  let spot = pieces(bent(at, 24, 0.014, 101u), vec2i(17), 103u, 0.7);
  let size = 0.16 + 0.30 * spot.w;
  return vec4f(order, saturate((skin.y - skin.x) * 1.6), skin.z, step(0.45, spot.z) * (1.0 - smoothstep(size * 0.75, size, spot.x)));
}
@fragment fn fs(drawn: Drawn) -> @location(0) vec4f {
  let at = drawn.at.xy / drawn.side;
  if (LAYER == 9u) { return vec4f(made(1u, at).y, made(3u, at).y, made(6u, at).y, made(4u, at).z); }
  return made(LAYER, at);
}
