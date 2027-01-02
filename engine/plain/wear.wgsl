// Old surfaces: what the years do to brick, stone, wood, metal, paint and plaster (kit/wear.blood, wear.blood). Behind stuff.wgsl and before
// the text of thing.wgsl, which asks `aged` in place of `made_of`. After a change: node kit/plain/make-shader.mjs
//
// Two things come from here. First what the shape says: how far an edge that stands free is, whether another thing touches here, whether water
// runs down from above, how high it is above the ground. Then each stuff makes its own of that. All chance comes from the patterns of
// wear_make.wgsl, looked at in sizes that don't go into each other and turned another way for each side of each thing, so nothing is seen to
// come again. How an outline breaks stands in wear_edge.wgsl.

const PLASTER = 16u;
// Strokes and hair cracks in what is whole, and the lip and the shade at the edge of each flake: only on the high level.
const FINE = true;
// How much of the sun comes into a joint or below the edge of a plate.
var<private> sunk: f32 = 1.0;
// The place on this side in metres, and how it changes from pixel to pixel.
var<private> spot: vec2f;
var<private> spot_x: vec2f;
var<private> spot_y: vec2f;
// How the patterns of this side are turned: cosine and sine.
var<private> turned: vec2f = vec2f(1.0, 0.0);
// Strokes, hair cracks, salt and specks of this place, and how much of it is mortar.
var<private> skin_: vec4f;
var<private> joint_: f32 = 0.0;
// By how much the patterns of middle size are moved here, metres.
var<private> drift_: vec2f;
var<private> cut_: Cut;

fn aging(kind: u32) -> bool { return kind < 7u || kind == CLOTH || kind == LIMESTONE || kind == OLD_STONE || kind == PLASTER; }
// The game's own number; above it stands one for the size, so that two walls of one seed aren't alike.
fn seed_of(p: Point) -> i32 { return i32(wears[p.kind.z * RECORD + 1u].w) % 1024; }

// Three chances for a pair of numbers. `three` in stuff.wgsl gives numbers that follow each other answers that do so too: the boards of a fence,
// counted 1, 2, 3, would show the same knots, each a little further along.
fn lots(a: u32, b: u32) -> vec3f {
  var h = a * 747796405u + b * 2891336453u + 1013904223u;
  h = ((h >> ((h >> 28u) + 4u)) ^ h) * 277803737u; h ^= h >> 22u;
  var k = (h ^ b) * 747796405u + 2891336453u;
  k = ((k >> ((k >> 28u) + 4u)) ^ k) * 277803737u; k ^= k >> 22u;
  return vec3f(f32(h & 65535u), f32(h >> 16u), f32(k & 65535u)) / 65535.0;
}

fn pattern_at(layer: i32, often: vec2f, by: vec2f, moved: vec2f) -> vec4f {
  return textureSampleGrad(patterns, pattern_sampler, (spot + moved) * often + by, layer, spot_x * often, spot_y * often);
}
fn pattern(layer: i32, often: vec2f, by: vec2f) -> vec4f { return pattern_at(layer, often, by, vec2f(0.0)); }

// The same, turned by an odd angle: a pattern that comes again beside itself, in line with a wall, is seen at once; askew it isn't.
fn askew(layer: i32, often: f32, by: vec2f, moved: vec2f, c0: f32, s0: f32) -> vec4f {
  let c = c0 * turned.x - s0 * turned.y; let s = s0 * turned.x + c0 * turned.y;
  let m = mat2x2f(c, s, -s, c) * often;
  return textureSampleGrad(patterns, pattern_sampler, m * (spot + moved) + by, layer, m * spot_x, m * spot_y);
}

// What is broad comes from a small size of a pattern: one look at four points, whatever the angle. `size`: 8 is 128 points on a side.
fn broad(layer: i32, at: vec2f, size: f32) -> vec4f { return textureSampleLevel(patterns, pattern_sampler, at, layer, f32(textureNumLevels(patterns)) - size); }
fn broad_askew(layer: i32, often: f32, by: vec2f, c0: f32, s0: f32, size: f32) -> vec4f {
  let c = c0 * turned.x - s0 * turned.y; let s = s0 * turned.x + c0 * turned.y;
  return broad(layer, mat2x2f(c, s, -s, c) * often * spot + by, size);
}

// What the shape and its neighbours say about a place.
// Which of the two nearest edges stand free, found out before the edges are bent.
var<private> lie: Lie;
struct Lie {
  // metres to the nearest edge that stands free, and to the next one round a corner
  edge: f32,
  corner: f32,
  // 1 where another thing touches
  seam: f32,
  // how much water runs down here, and how much a ledge keeps away
  run: f32,
  dry: f32,
  free: vec2f,
}
fn lie_of(p: Point, at: vec3f, h: vec3f, out: vec3f, up: vec3f, u: vec3f, v: vec3f, high: f32, top: f32, wall_top: f32, steep: f32, list: vec2u) -> Lie {
  var l = Lie(9.0, 9.0, 0.0, 0.0, 0.0, vec2f(1.0));
  let is_box = p.kind.x == BOX;
  let su = u * select(-1.0, 1.0, dot(at, u) >= 0.0); let sv = v * select(-1.0, 1.0, dot(at, v) >= 0.0);
  let hu = dot(h, u); let hv = dot(h, v);
  let eu = hu - dot(at, su); let ev = hv - dot(at, sv);
  let here = vec2f(dot(at, u), dot(at, v)); let up2 = vec2f(dot(up, u), dot(up, v));
  var free = vec2f(1.0);
  // further in nobody asks for it
  if (is_box && min(eu, ev) < 0.40) { free = free_of(p.kind.y, list, here + vec2f(dot(su, u) * (eu + 0.003), 0.0), here + vec2f(0.0, dot(sv, v) * (ev + 0.003))); }
  // along the ground on this side
  let level = select(vec2f(1.0, 0.0), vec2f(0.0, 1.0), abs(up2.y) < abs(up2.x));
  for (var i = 0u; i < list.y; i++) {
    let r = wears[list.x + i * 2u];
    let middle = (r.xy + r.zw) * 0.5; let half = (r.zw - r.xy) * 0.5;
    let past = abs(here - middle) - half;
    let away = length(max(past, vec2f(0.0)));
    let gap = dot(middle - here, up2) - dot(half, abs(up2));
    let falls = steep > 0.0 && gap > -0.004;
    // most places are far from most boxes
    if (away > 0.16 && (!falls || dot(past, level) > 0.20)) { continue; }
    let stands = wears[list.x + i * 2u + 1u].x;
    if (stands < 0.004) { continue; }
    l.seam = max(l.seam, 1.0 - smoothstep(0.0, clamp(stands * 3.0, 0.02, 0.16), away));
    // below something that stands out: water comes down from it, most at its ends
    if (falls) {
      let beside = dot(past, level) + 0.05 * sin(gap * 7.0 + middle.x * 9.0) * saturate(gap * 3.0);
      let below = 1.0 - smoothstep(-0.02, 0.05 + 0.10 * saturate(gap), beside);
      let end = 1.0 - smoothstep(0.0, 0.11, abs(beside + 0.02));
      l.run = max(l.run, below * (0.40 + 0.85 * end) * exp(-gap * 0.75) * smoothstep(0.0, 0.03, stands));
      l.dry = max(l.dry, below * saturate(stands / (gap + 0.10) - 0.15));
    }
  }
  if (is_box) {
    let a = select(9.0, eu, free.x > 0.0); let b = select(9.0, ev, free.y > 0.0);
    l.edge = min(a, b); l.corner = max(a, b);
  } else if (p.kind.x == CYLINDER) {
    l.edge = select(h.y - abs(at.y), h.x - length(at.xz), abs(out.y) > 0.5);
  }
  l.free = free;
  // from its own top, or that of the piece of wall above it
  // beside a joint both pieces have to say the same, so there the whole wall's top counts
  let upright = abs(dot(v, up)) < abs(dot(u, up));
  let joined = select(9.0, select(eu, ev, upright), select(free.x, free.y, upright) <= 0.0);
  l.run = max(l.run, mix(exp(-max(wall_top - high, 0.0) * 0.8), exp(-max(top - high, 0.0) * 0.8), smoothstep(0.0, 0.16, joined)) * 0.75 * (1.0 - l.dry));
  return l;
}

// What a coat of paint or plaster is like at a place: above 0 it is there, below it is gone, and by how much. The broad part of it and its
// finest are worked out once; whoever asks for a place close by (`moved`) looks only once more.
var<private> coat_broad: f32;
var<private> coat_fine: f32;
fn coat(gone: f32, moved: vec2f, by: vec2f, rough: f32) -> f32 {
  return coat_broad + (askew(3, 0.97, by.yx + 0.31, moved + drift_, 0.543, -0.840).x - 0.5) * 0.62 + coat_fine * rough + 0.62 - gone * 1.24;
}

// Brick: how far inside of one a place is, in metres; below 0 in the joint. Then which one.
struct Course { inside: f32, cell: vec2i }
fn course(q: vec2f, lost: f32, small: f32) -> Course {
  let size = vec2f(0.25, 0.08);
  var p = q / size;
  p.x += 0.5 * f32(i32(floor(p.y)) & 1);
  let cell = vec2i(floor(p));
  let own = lots(u32(cell.x + 30000), u32(cell.y + 70000));
  let d = (0.5 - abs(fract(p) - 0.5)) * size - 0.0052;
  // round corners, rounder with the years, and each its own way
  let round_ = 0.003 + lost * (0.003 + 0.030 * own.x * own.x * own.x);
  let c = max(vec2f(round_) - d, vec2f(0.0));
  return Course(min(min(d.x, d.y), round_ - length(c)) - lost * (small - 0.36) * (0.016 + 0.024 * own.y), cell);
}

struct Coat { color: vec3f, rough: f32, high: f32, open: f32, metal: f32 }
fn mixed(a: Coat, b: Coat, k: f32) -> Coat { return Coat(mix(a.color, b.color, k), mix(a.rough, b.rough, k), mix(a.high, b.high, k), mix(a.open, b.open, k), mix(a.metal, b.metal, k)); }

const LIME = vec3f(0.60, 0.555, 0.475);
const SOOT = vec3f(0.060, 0.053, 0.047);

// A wall of brick. `clay`: its colour; `slant`: how the place moves on for each metre further in; `light`: the same towards the sun.
fn brickwork(clay: vec3f, age: f32, knocks: f32, slant: vec2f, light: vec3f, by: vec2f, n: vec4f, f: vec4f, g: vec4f, near: f32) -> Coat {
  let lost = age * (0.35 + 0.65 * knocks) * (0.55 + 0.9 * n.y);
  let rag = f.x * 0.55 + f.z * 0.45;
  let top = course(spot, lost, rag);
  // joints lie deeper where the mortar washed out
  let washed = smoothstep(0.40, 0.70, n.x * 0.55 + g.y * 0.45 + age * 0.22 - 0.06) * age;
  let deep = 0.0035 + 0.012 * washed + 0.018 * age * smoothstep(0.54, 0.62, g.y * 0.6 + f.x * 0.4);
  let q = spot + slant * deep;
  let low = course(q, lost, rag);
  let blur = max(length(spot_x) + length(spot_y), 0.0006);
  let on_top = smoothstep(-0.5 * blur, 0.5 * blur + 0.0004, top.inside);
  let down = smoothstep(0.5 * blur + 0.0004, -0.5 * blur, low.inside);
  // the brick that one looks at: from the side or from the front
  var own = lots(u32(top.cell.x + 30000), u32(top.cell.y + 30000));
  if (on_top < 0.5 && down < 0.5) { own = lots(u32(low.cell.x + 30000), u32(low.cell.y + 30000)); }
  let burnt = smoothstep(0.80, 0.97, own.z);
  var face = clay * (0.70 + 0.55 * own.x) * mix(vec3f(1.10, 0.95, 0.88), vec3f(0.92, 1.0, 1.08), own.y) * mix(vec3f(1.0), vec3f(0.42, 0.40, 0.46), burnt);
  face = mix(face, vec3f(dot(face, vec3f(0.33, 0.45, 0.22))) * vec3f(1.22, 1.0, 0.84), age * (0.10 + 0.40 * n.y));
  face *= 0.74 + 0.52 * f.y;
  let sand = clamp((f.w - 0.5) * near, -0.5, 0.5);
  face *= 1.0 + 0.55 * sand;
  // its fired skin has come off: softer, brighter clay behind it, deeper in
  let frost = saturate((own.z * 0.5 + own.x * 0.5 - 0.92 + age * 0.62 * (0.4 + n.x)) * 5.0) * smoothstep(0.42, 0.55, g.x + (f.x - 0.5) * 0.5);
  let raw = mix(clay * vec3f(1.30, 1.12, 0.98) + 0.030, clay * vec3f(1.0, 0.80, 0.68), f.y) * (0.72 + 0.55 * f.x);
  // small holes, where a grain fell out
  let pit = smoothstep(0.64, 0.76, f.z) * (0.4 + 0.6 * age) * near;
  face *= 1.0 - 0.45 * pit;
  // a worn rim is paler
  let rim = (1.0 - smoothstep(0.0, 0.010, top.inside)) * age;
  face = mix(face, raw, max(frost * 0.85, rim * 0.40));
  let soot = smoothstep(0.42, 0.72, n.x * 0.6 + g.x * 0.4) * age;
  face = mix(face, face * vec3f(0.36, 0.35, 0.36) + 0.006, soot * (1.0 - frost) * 0.72);
  // lime that ran out of the joints and lies on the bricks
  let bloom = smoothstep(0.60, 0.66, g.y * 0.45 + f.x * 0.30 + f.z * 0.25 + 0.10 * (1.0 - smoothstep(0.0, 0.016, top.inside)) + 0.03 * age + 0.34 * (n.x - 0.62) + 0.10 * (own.x - 0.5)) * (0.25 + 0.55 * age);
  face = mix(face, LIME * (0.60 + 0.3 * f.y + 0.4 * f.z), bloom * 0.72 * (1.0 - frost * 0.6));
  let brick = Coat(face, 0.88 - 0.10 * (1.0 - age), 0.0015 * (own.x - 0.5) - frost * (0.0045 + 0.004 * f.x) + (f.x - 0.5) * (0.0022 + 0.0022 * age) + (f.z - 0.5) * 0.0016 + sand * 0.0008 - pit * 0.0016 - rim * 0.0010, 1.0 - 0.25 * frost * (1.0 - f.x), 0.0);
  let bed = mix(LIME * 0.98, LIME * vec3f(0.46, 0.43, 0.38), saturate(0.25 + 0.55 * washed + (n.y - 0.5)));
  let mortar = Coat(bed * (0.50 + 0.50 * f.y + 0.40 * f.z) * (1.0 + 0.7 * sand), 0.95, -deep * (0.15 + 0.35 * near) + (f.x - 0.5) * 0.0035 + (f.z - 0.5) * 0.0036 * near + sand * 0.0012, mix(0.78, 0.40, washed), 0.0);
  let side = Coat(raw * 0.55, 0.95, -deep * 0.2, 0.60, 0.0);
  // does the brick above keep the sun off the joint?
  let shade = smoothstep(-blur, blur, course(q + light.xy * deep, lost, rag).inside) * light.z * near;
  let under = mixed(side, mortar, down);
  sunk = mix(sunk, sunk * (1.0 - shade * 0.9), (1.0 - on_top) * down);
  joint_ = 1.0 - on_top;
  return mixed(under, brick, on_top);
}

// The side of a thing that a place lies on: two ways along it and one out of it, by its own axes.
struct Face { u: vec3f, v: vec3f, out: vec3f, up: vec3f, which: i32, world: vec3f }
var<private> face_: Face;
fn face_of(p: Point) -> Face {
  let world = normalize(p.normal);
  let side = vec3f(dot(world, p.side_x), dot(world, p.side_y), dot(world, p.side_z));
  let a = abs(side);
  // the side that it faces most; on what is round, one goes over into the next in spots
  let flip = 0.16 * (three(vec3i(floor(p.within * 90.0))).x - 0.5) * select(1.0, 0.0, p.kind.x == BOX);
  var u = vec3f(1.0, 0.0, 0.0); var v = vec3f(0.0, 1.0, 0.0); var which = 2;
  if (a.y > max(a.x, a.z) + flip) { v = vec3f(0.0, 0.0, 1.0); which = 1; } else if (a.x > a.z + flip) { u = vec3f(0.0, 0.0, 1.0); which = 0; }
  let axis = vec3f(1.0) - u - v;
  let back = dot(side, axis) < 0.0;
  return Face(u, v, axis * select(1.0, -1.0, back), vec3f(p.side_x.y, p.side_y.y, p.side_z.y), which + select(0, 3, back), world);
}
// In place of `worn` in thing.wgsl, for boxes and cylinders: only edges that stand free are bent, not the joints of a wall made of pieces.
fn edged(p: Point, n: vec3f) -> vec3f {
  if (!aging(p.kind.y)) { return worn(p, n); }
  look_round(p);
  if (p.kind.x != BOX) { return worn(p, n); }
  let from_eye = p.place - eye_here(); let way = normalize(from_eye);
  let d = vec3f(dot(way, p.side_x), dot(way, p.side_y), dot(way, p.side_z));
  cut_ = cut_at(p.within, p.half_size, d, face_.u, face_.v, face_.out, lie.free, face_.which, p.kind.z, p.kind.y, length(from_eye) * 0.0011, 0.00003);
  if (cut_.hit) { return normalize(p.side_x * cut_.out.x + p.side_y * cut_.out.y + p.side_z * cut_.out.z); }
  let h = p.half_size; let b = min(0.006, 0.20 * min(h.x, min(h.y, h.z)));
  let bend = sign(p.within) * clamp((abs(p.within) - h + b) / b, vec3f(0.0), vec3f(1.0));
  let own = bend * (abs(face_.out) + face_.u * lie.free.x + face_.v * lie.free.y);
  let turned = p.side_x * own.x + p.side_y * own.y + p.side_z * own.z;
  let size = length(turned);
  if (size < 0.5) { return n; }
  return normalize(mix(n, turned / size, clamp(1.6 - length(from_eye) * 0.02, 0.0, 1.0)));
}
fn look_round(p: Point) {
  cut_ = Cut(false, false, 0.0, vec3f(0.0));
  let r = p.kind.z * RECORD;
  face_ = face_of(p);
  let steep = 1.0 - smoothstep(0.45, 0.80, abs(face_.world.y));
  lie = lie_of(p, p.within, p.half_size, face_.out, face_.up, face_.u, face_.v, dot(p.within, face_.up), wears[r + 1u].z, wears[r + 2u].x, steep, list_of(p.kind.z, face_.which));
}

fn aged(p: Point, kind: u32, bent: vec3f, long: vec3f, right: vec3f, down: vec3f, pixel: f32, painted: bool) -> Made {
  // boxes and cylinders have looked round already
  if ((p.kind.x != BOX && p.kind.x != CYLINDER) || !aging(p.kind.y)) { look_round(p); }
  let r = p.kind.z * RECORD;
  let one = wears[r]; let two = wears[r + 1u]; let moved = wears[r + 3u].xyz;
  let age = one.x; let knocks = two.x;
  let world = face_.world; let up = face_.up; let u = face_.u; let v = face_.v; let l = lie;
  let side = vec3f(dot(world, p.side_x), dot(world, p.side_y), dot(world, p.side_z));
  let at = p.within; let h = p.half_size;
  let anchored = at + moved;
  spot = vec2f(dot(anchored, u), dot(anchored, v)); spot_x = vec2f(dot(right, u), dot(right, v)); spot_y = vec2f(dot(down, u), dot(down, v));
  let high = dot(at, up);
  let steep = 1.0 - smoothstep(0.45, 0.80, abs(world.y));
  let flat_up = smoothstep(0.60, 0.95, world.y);
  // another part of the patterns for each seed and each side
  let by = lots(u32(two.w), u32(face_.which) + 5u).xy;
  let near = 1.0 - smoothstep(0.005, 0.020, pixel);
  let round_about = by.x * 41.0 + by.y * 17.0;
  turned = vec2f(cos(round_about), sin(round_about));

  let n = broad(0, spot * vec2f(0.137, 0.149) + by, 8.0);
  drift_ = (broad(0, spot * 0.11 + by.yx + 0.7, 3.0).xy - 0.5) * 0.7;
  if (kind == BRICK) { let c = course(spot, 0.0, 0.0).cell; drift_ += (lots(u32(c.x + 30000), u32(c.y + 90000)).xy - 0.5) * 9.0; }
  let g = askew(0, 0.61, by.yx + 0.17, drift_, 0.848, 0.530);
  let f = askew(0, 2.97, by + 0.43, drift_, 0.454, -0.891);
  let skinned = kind == 0u || kind == PLASTER || kind == METAL || kind == RUST;
  if (skinned) {
    if (FINE) { skin_ = askew(6, 2.22, by.yx + 0.29, vec2f(0.0), 0.988, 0.156); } else { skin_ = vec4f(0.5, 1.0, smoothstep(0.50, 0.62, f.z), 0.0); }
    coat_broad = (broad_askew(3, 0.293, by, 0.788, 0.616, 9.0).x - 0.5) * 1.45;
    coat_fine = f.x - 0.5;
  }
  // upwards in the picture of what runs lengthwise is upwards in the world, whichever way the side lies
  let up_u = abs(dot(up, u)) > abs(dot(up, v));
  let water = one.y * steep;

  // where the eye's and the sun's way go on this side, for each metre further in
  let eye = -normalize(p.place);
  let eye_in = max(abs(dot(eye, world)), 0.22);
  let slant = -vec2f(dot(eye, axis_world(p, u)), dot(eye, axis_world(p, v))) / eye_in * near;
  let sun_in = dot(sun.to_sun.xyz, world);
  let light = vec3f(vec2f(dot(sun.to_sun.xyz, axis_world(p, u)), dot(sun.to_sun.xyz, axis_world(p, v))) / max(sun_in, 0.18), smoothstep(0.02, 0.10, sun_in));

  // what is knocked off at the edges: many small bits, few large ones
  // only paint and metal are chipped without the shape giving way; elsewhere it is the cut that says so
  let bite = 0.0020 + 0.020 * smoothstep(0.50, 0.66, g.x * 0.6 + f.x * 0.4) + 0.045 * smoothstep(0.60, 0.74, g.y * 0.72 + f.x * 0.28);
  let scraped = age * (0.35 + 0.90 * knocks) * min(bite, 0.26 * min(dot(h, u), dot(h, v)) + 0.001) * (0.20 + 0.9 * f.x + 0.7 * f.z) * select(1.0, 0.0, knocks <= 0.0) - l.edge;
  var broken = select(-1.0, scraped, kind == 0u || kind == METAL || kind == RUST || kind == TILE);
  if (cut_.hit) { broken = max(0.02, cut_.deep); }

  let kin = lots(u32(two.w), 91u);
  var own = p.color;
  if (kind == STONE || kind == WOOD || kind == LIMESTONE || kind == OLD_STONE) { own *= mix(vec3f(1.0), (0.74 + 0.50 * kin.x) * mix(vec3f(1.07, 1.0, 0.90), vec3f(0.93, 1.0, 1.08), kin.y), min(age * 1.4, 1.0)); }
  var c = Coat(own, p.surface.x, 0.0, 1.0, 0.0);
  switch kind {
    case BRICK: {
      c = brickwork(own, age, knocks, slant, light, by, n, f, g, near);
      let gone = smoothstep(0.0, 0.0015 + pixel, broken);
      let raw = Coat(mix(own * vec3f(1.35, 1.15, 1.0) + 0.03, LIME * 0.85, max(joint_, smoothstep(0.55, 0.65, g.y))) * (0.50 + 0.55 * f.y + 0.40 * f.z), 0.95, (f.x - 0.5) * 0.010 + (f.z - 0.5) * 0.004, 0.9, 0.0);
      c = mixed(c, raw, gone);
    }
    case STONE, LIMESTONE, OLD_STONE: {
      let pale = kind != STONE;
      let t = askew(5, 0.72 + 0.62 * kin.z, by.yx, vec2f(0.0), 1.0, 0.0);
      var stone = own * (0.60 + 0.42 * t.x + 0.20 * n.x + 0.26 * (t.y - 0.5)) * mix(vec3f(1.06, 1.0, 0.90), vec3f(0.94, 0.99, 1.05), g.y);
      stone *= 1.0 + (f.w - 0.5) * 0.40 * near;
      let hole = t.z * (0.30 + 0.70 * age);
      var split = smoothstep(0.52, 0.60, kin.y * 0.5 + n.y * 0.3 + 0.24 * age) * age * near;
      if (split > 0.0) { split *= 1.0 - smoothstep(0.004, 0.016 + 0.030 * f.x, askew(1, 0.81, by, vec2f(0.0), 0.309, 0.951).y); }
      // the skin of it scales off in thin shells, one below the other, and what comes out is paler
      let left = t.w - 0.66 + 0.30 * (kin.x - 0.5) + age * 0.30 + 0.10 * (g.x - 0.5) + 0.05 * two.x * smoothstep(0.12, 0.0, l.edge) * f.x;
      let shell = smoothstep(0.0, 0.012 + pixel, left); let second = smoothstep(0.0, 0.012 + pixel, left - 0.085);
      let fresh = own * vec3f(1.20, 1.12, 1.0) * (0.66 + 0.50 * t.x + 0.24 * (t.y - 0.5)) + 0.020;
      stone = mix(stone, fresh, shell * 0.60);
      let rim = smoothstep(0.030, 0.0, abs(left)) + smoothstep(0.030, 0.0, abs(left - 0.085));
      stone *= 1.0 - 0.22 * rim * near;
      let grime = smoothstep(0.40, 0.70, n.x * 0.5 + g.y * 0.35 + f.x * 0.15) * age;
      stone *= mix(vec3f(1.0), vec3f(0.48, 0.45, 0.40), grime * (1.0 - 0.7 * shell) * 0.85);
      let gone = select(0.0, 1.0, cut_.hit);
      stone = mix(stone, own * vec3f(1.08, 1.03, 0.95) * (0.55 + 0.45 * f.y + 0.40 * f.z) + 0.010, gone * 0.70);
      stone *= (1.0 - 0.78 * split) * (1.0 - 0.55 * hole);
      let faced = (t.x - 0.5) * (0.0085 + 0.0060 * age) + (t.y - 0.5) * 0.0010 * near + (f.w - 0.5) * 0.0005 - shell * 0.0022 - second * 0.0022 - hole * 0.0030;
      c = Coat(stone, select(0.82, 0.88, pale), mix(faced, (f.x - 0.5) * 0.016 + (f.z - 0.5) * 0.007, gone) - split * 0.006, (1.0 - 0.55 * split) * (1.0 - 0.45 * hole), 0.0);
      // lichen in round spots, pale grey and ochre
      let grows = smoothstep(0.54, 0.70, n.y * 0.7 + g.x * 0.3) * age * one.y;
      if (grows > 0.0) {
        let q = pattern(3, vec2f(1.9, 2.0), by + 0.6);
        c.color = mix(c.color, mix(vec3f(0.42, 0.44, 0.36), vec3f(0.46, 0.31, 0.09), step(0.66, q.z)) * (0.7 + 0.6 * f.y), q.w * grows * 0.70);
        c.high += q.w * grows * 0.0012;
      }
    }
    case WOOD: {
      c = timber(own, at, side, long, u, v, h, age, one, l, n, g, f, near, by, broken, pixel);
    }
    case METAL, RUST: {
      c = iron(own, p.surface, kind == RUST, age, one, l, n, g, f, near, by, slant, light, broken, up_u, high - two.y, pixel);
    }
    case PLASTER: {
      c = plaster(own, age, knocks, one, l, n, g, f, near, by, slant, light, broken, high - two.y, steep, pixel);
    }
    case TILE: {
      let size = 0.5;
      let q = spot / size; let cell = vec2i(floor(q)); let o = lots(u32(cell.x + 30000), u32(cell.y + 50000));
      let inside = min((0.5 - abs(fract(q.x) - 0.5)) * size, (0.5 - abs(fract(q.y) - 0.5)) * size) - 0.004 - age * max(f.x - 0.45, 0.0) * 0.030 * (0.3 + o.x);
      let on = smoothstep(-0.0008 - pixel * 0.5, 0.0012 + pixel * 0.5, inside);
      var split = step(1.0 - 0.55 * age, o.z) * near;
      if (split > 0.0) { split *= 1.0 - smoothstep(0.012, 0.030, pattern(1, vec2f(0.71, 0.67), o.xy).y); }
      // some lie a little lower than the others
      var face = own * (0.80 + 0.34 * o.y - 0.42 * age * smoothstep(0.80, 0.98, o.x) + (g.x - 0.5) * 0.34 + (f.y - 0.5) * 0.24) * mix(vec3f(1.06, 1.0, 0.92), vec3f(0.95, 1.0, 1.04), o.z);
      let dull = smoothstep(0.38, 0.62, n.x * 0.6 + g.y * 0.4) * age;
      face = mix(face, face * vec3f(0.46, 0.42, 0.35) + 0.010, dull * 0.8) * (1.0 - 0.75 * split);
      let tile = Coat(face, mix(p.surface.x * 0.75, 0.82, saturate(dull + 0.5 * age * f.x)), 0.004 + (o.x - 0.5) * 0.004 * age - split * 0.004 + (f.x - 0.5) * 0.0010, 1.0 - 0.4 * split, 0.0);
      let joint = Coat(mix(LIME * 0.55, SOOT * 2.2, 0.35 + 0.55 * age) * (0.7 + 0.6 * f.y), 0.95, -0.002 + (f.x - 0.5) * 0.002, 0.6, 0.0);
      c = mixed(joint, tile, on);
      let gone = smoothstep(0.0, 0.002 + pixel, broken);
      c = mixed(c, Coat(own * vec3f(0.95, 0.80, 0.68) * (0.6 + 0.6 * f.y), 0.95, -min(broken * 0.5, 0.012), 0.9, 0.0), gone);
    }
    case CLOTH: {
      let was = made_of(CLOTH, at, side, long, 1.0, near, near, true);
      c = Coat(own * was.tint, saturate(p.surface.x + was.rough), was.high, was.open, 0.0);
      let bleached = mix(vec3f(dot(c.color, vec3f(0.33))), vec3f(0.42, 0.39, 0.33), 0.25);
      c.color = mix(c.color, bleached, age * (0.35 + 0.4 * n.x));
      c.color = mix(c.color, c.color * vec3f(0.42, 0.36, 0.28), smoothstep(0.50, 0.70, g.y * 0.6 + n.y * 0.4) * age * 0.8);
    }
    default: {
      c = paintwork(own, p.surface.x, age, one, l, n, g, f, near, by, slant, light, broken, high - two.y, steep, pixel);
    }
  }

  // ---- what lies on all of them
  let old = saturate(age * 1.25);
  if (!painted || old > 0.0) {
    // rain that ran down: broad stains here and there, each as long as it likes, and a few runs of drops in them
    if (l.run * water * old > 0.02) {
    let across = select(spot.x, spot.y, up_u);
    let columns = broad(0, vec2f(across * 0.62 + by.x, by.y + dot(anchored, up) * 0.05), 6.0);
    let lanes = pattern(2, select(vec2f(0.47, 0.31), vec2f(0.31, 0.47), up_u), by);
    let run = pow(saturate(l.run), 0.55 + 2.6 * columns.y) * water * old;
    let wet_way = smoothstep(0.46, 0.60, columns.x + 0.22 * (f.x - 0.5) + 0.10 * (lanes.x - 0.5) + 0.12 * run);
    let stain_ = saturate(run * 1.9) * wet_way * (0.25 + 1.15 * smoothstep(0.30, 0.68, lanes.x * 0.7 + f.x * 0.3));
    let drops = saturate(run * 2.4) * lanes.w * smoothstep(0.40, 0.56, columns.x) * (0.5 + f.x);
    let washed = select(vec3f(0.40, 0.37, 0.32), vec3f(0.50, 0.42, 0.33), kind == METAL || kind == RUST);
    c.color *= mix(vec3f(1.0), washed, saturate(stain_ * 0.85 + drops * 0.55) * (1.0 - c.metal * 0.6));
    c.rough = mix(c.rough, 0.85, stain_ * 0.5);
    }
    // damp from below: it climbs in the joints first, leaves salt in grains where it dries, and green where it never does
    let climb = high - two.y;
    // by the place along the foot, not by the height: damp has to hang together with the ground
    let along_foot = select(spot.x, spot.y, up_u);
    let tide = broad(0, vec2f(along_foot * 0.137 + by.x, by.y + 0.37), 8.0).x;
    let reach = one.w * old * max(1.75 * (tide - 0.27) + 0.20 * (g.x - 0.5) + 0.26 * (f.x - 0.5) + 0.12 * (f.z - 0.5) + 0.10 * joint_ + select(0.0, select(0.16, 0.45, kind == WOOD) * (kin.y - 0.5), kind == WOOD || kind == STONE || kind == LIMESTONE), 0.0);
    if (one.w > 0.0 && climb < 2.0 && kind != METAL && kind != RUST) {
      let much = steep * saturate(one.w * old * 2.0);
      let edge_ = select(0.0, 0.09, kind == WOOD);
      let wet = (0.72 * smoothstep(reach + 0.010 + pixel + edge_, reach - 0.014 - pixel - edge_, climb) + 0.28 * smoothstep(reach, reach * 0.3, climb)) * much;
      c.color *= mix(vec3f(1.0), vec3f(0.46, 0.43, 0.39) * (0.80 + 0.40 * f.x), wet);
      let band = smoothstep(reach + 0.05 + 0.30 * g.y * g.y, reach + 0.02, climb) * smoothstep(reach - 0.10, reach - 0.01, climb);
      if (band > 0.0 && !skinned) { if (FINE) { skin_ = askew(6, 2.22, by.yx + 0.29, vec2f(0.0), 0.988, 0.156); } else { skin_.z = smoothstep(0.50, 0.62, f.z); } }
      let salt = saturate(band * skin_.z * (0.55 + 0.75 * joint_) * smoothstep(0.40, 0.54, g.y * 0.7 + n.y * 0.3) * 1.5) * saturate(one.w * old * 1.7) * steep * select(1.0, 0.0, kind == WOOD || kind == CLOTH);
      c.color = mix(c.color, vec3f(0.68, 0.665, 0.62), salt * 0.80);
      c.high += salt * 0.0010;
      let green = wet * smoothstep(0.50, 0.06, climb + 0.30 * (f.x - 0.5)) * smoothstep(0.44, 0.56, g.x * 0.40 + f.x * 0.28 + f.z * 0.14 + n.y * 0.18) * one.y;
      c.color = mix(c.color, vec3f(0.050, 0.064, 0.022) * (0.5 + 0.7 * f.y + 0.4 * f.z), green * 0.78);
      c.high += green * 0.0012 * f.z;
      c.rough = mix(c.rough, 0.66, wet * 0.6);
    }
    // splashes and kicks just above the ground
    let foot = exp(-max(climb, 0.0) * 9.0) * steep * old * step(-0.5, climb);
    c.color = mix(c.color, vec3f(0.105, 0.088, 0.066) * (0.6 + 0.8 * f.y), foot * smoothstep(0.42, 0.58, f.x * 0.40 + g.y * 0.35 + f.z * 0.25) * 0.85 * saturate(0.35 + one.w));
    // where two things meet it is never swept
    let dust = l.seam * l.seam * old * select(1.0, 0.35, kind == METAL || kind == RUST);
    let lies = saturate(dust * (0.45 + 1.1 * g.x) + 0.35 * dust * f.x);
    c.color = mix(c.color, mix(c.color * 0.30, vec3f(0.085, 0.072, 0.055), 0.45), lies * 0.85);
    c.rough = mix(c.rough, 0.95, lies);
    c.metal *= 1.0 - lies;
    // moss and dust on what looks up outside
    let moss = flat_up * one.y * old * smoothstep(0.52, 0.70, g.x * 0.45 + n.y * 0.40 + f.x * 0.15 + 0.10 * l.seam) * select(1.0, 0.4, kind == METAL);
    c.color = mix(c.color, mix(vec3f(0.045, 0.060, 0.018), vec3f(0.14, 0.16, 0.05), f.y), moss * 0.75);
    c.high += moss * (0.003 + 0.007 * f.x);
    // hands: at the height of one, at an edge that one takes hold of; feet: in the middle of the way
    // as a product: a card may do what it likes with pow of something below 0
    let off = (climb - 1.12) / 0.30;
    let hand = steep * exp(-off * off) * (0.25 + 0.75 * smoothstep(0.30, 0.02, l.edge)) * one.z * old;
    c.color *= mix(vec3f(1.0), vec3f(0.44, 0.38, 0.31), hand * smoothstep(0.34, 0.62, g.y * 0.6 + f.x * 0.4) * 0.75);
    c.rough = mix(c.rough, min(c.rough, 0.42), hand * 0.6);
    let feet = flat_up * one.z * old * (1.0 - l.seam) * smoothstep(0.36, 0.62, n.x * 0.75 + g.x * 0.25);
    c.color = mix(c.color, mix(vec3f(dot(c.color, vec3f(0.33))), vec3f(0.30, 0.27, 0.22), 0.5), feet * 0.35);
    c.rough = mix(c.rough, max(c.rough * 0.72, 0.30), feet * 0.6);
  }
  // `light_at` lays this over the thing's own colour and adds the roughness to its own
  return Made(vec3f(1.0), vec4f(c.color, 1.0), clamp(c.rough, 0.05, 1.0) - p.surface.x, select(c.metal, 0.0, p.surface.y <= 0.0), c.high, c.open);
}

fn axis_world(p: Point, u: vec3f) -> vec3f { return p.side_x * u.x + p.side_y * u.y + p.side_z * u.z; }

// Paint on a wall or a thing: it fades, gets dirty, cracks and comes off in thin flakes, first at the edges. Behind it lies a pale filler.
fn paintwork(own: vec3f, rough: f32, age: f32, one: vec4f, l: Lie, n: vec4f, g: vec4f, f: vec4f, near: f32, by: vec2f, slant: vec2f, light: vec3f, broken: f32, climb: f32, steep: f32, pixel: f32) -> Coat {
  let gray = dot(own, vec3f(0.30, 0.50, 0.20));
  // the sun bleaches it in clouds
  var paint = mix(own, vec3f(gray) * vec3f(1.10, 1.03, 0.90) + 0.02, age * (0.18 + 0.30 * n.x));
  paint *= 0.86 + 0.20 * n.y + 0.12 * (g.x - 0.5) + 0.07 * (f.y - 0.5);
  let low = saturate(one.w * exp(-max(climb, 0.0) * 1.6)) * steep;
  let gone = age * (0.24 + 0.19 * age) + age * (0.16 * low + 0.20 * exp(-l.edge * 14.0) + 0.10 * l.seam + 0.10 * l.run * one.y);
  let step_ = 0.0005;
  let here = coat(gone, vec2f(0.0), by, 0.16);
  // a little further towards the sun: more paint there, and this place lies in its shade
  var sunward = here;
  if (FINE && near > 0.0 && abs(here) < 0.07) { sunward = coat(gone, clamp(light.xy, vec2f(-1.6), vec2f(1.6)) * 0.0050, by, 0.16); }
  var q = vec4f(1.0);
  if (FINE && near > 0.0 && here < 0.17 && here > -0.03) { q = pattern(3, vec2f(1.31, 1.27), by + 0.2); }
  // before it falls it lifts along the cracks
  let nearly = smoothstep(0.17, 0.0, here) * smoothstep(0.20, 0.45, age);
  let crack = (1.0 - smoothstep(0.015, 0.045, q.y)) * nearly * near;
  // old paint is crazed all over, in some places more
  let hair = (1.0 - smoothstep(0.03, 0.13, skin_.y)) * near * smoothstep(0.25, 0.70, age) * smoothstep(0.40, 0.62, g.y * 0.6 + n.x * 0.4);
  paint *= (0.95 + 0.10 * skin_.x) * (1.0 - 0.34 * hair) * (1.0 - 0.45 * skin_.w * age);
  let width = 0.0025 + pixel * 0.7;
  let on = smoothstep(-width, width, here);
  // the lip of a flake: bright where it looks to the sun, dark where it looks away
  let rim = smoothstep(0.045, 0.0, here) * on * near * age;
  let lip = clamp((here - sunward) * 26.0, -1.0, 1.0) * light.z;
  paint *= 1.0 + rim * select(0.62 * lip, 0.55 * lip, lip > 0.0);
  let stands = Coat(paint * (1.0 - 0.60 * crack), clamp(rough + 0.12 * age + (skin_.x - 0.5) * 0.18 + (g.y - 0.5) * 0.14 + 0.15 * hair, 0.08, 1.0),
    step_ + nearly * 0.0026 * smoothstep(0.02, 0.40, q.y) - crack * 0.0012 + (skin_.x - 0.5) * 0.0006 - hair * 0.0004 + (g.x - 0.5) * 0.0022 + (f.x - 0.5) * 0.0006, 1.0, 0.0);
  let filler = mix(vec3f(0.50, 0.475, 0.425), vec3f(0.36, 0.33, 0.285), smoothstep(0.35, 0.65, g.y)) * (0.78 + 0.40 * f.y);
  var behind = Coat(filler, 0.93, (f.x - 0.5) * 0.0030 + (f.w - 0.5) * 0.0006 * near, 1.0, 0.0);
  // a last breath of the paint in its pores
  behind.color = mix(behind.color, paint, 0.22 * step(0.52, f.x));
  var c = mixed(behind, stands, on);
  // the edge of a flake throws a thin shadow on what is behind it
  if (near > 0.0 && on < 1.0) { sunk = 1.0 - 0.88 * (1.0 - on) * light.z * smoothstep(-0.004, 0.012, sunward); c.open *= 1.0 - 0.40 * (1.0 - on) * smoothstep(-0.06, 0.0, here); }
  let chip = smoothstep(0.0, 0.0012 + pixel, broken);
  return mixed(c, Coat(vec3f(0.47, 0.44, 0.39) * (0.66 + 0.6 * f.y), 0.95, -min(broken * 0.6, 0.010) + (f.x - 0.5) * 0.004, 0.92, 0.0), chip);
}

// Plaster in two coats over brick: a thin painted skin and a thick one of sand and lime. They come off in plates, one after the other.
fn plaster(own: vec3f, age: f32, knocks: f32, one: vec4f, l: Lie, n: vec4f, g: vec4f, f: vec4f, near: f32, by: vec2f, slant: vec2f, light: vec3f, broken: f32, climb: f32, steep: f32, pixel: f32) -> Coat {
  let thick = 0.021; let thin = 0.0022;
  // the step at a plate's edge has its own shadow and depth: in the relief it would be a cliff within one pixel
  let step_ = 0.0022;
  // what holds worst: the foot of a wall, below what drips, edges, seams
  let low = saturate(one.w * exp(-max(climb, 0.0) * 1.3)) * steep;
  let weak = 0.34 * low + 0.24 * l.run * one.y + 0.22 * exp(-l.edge * 7.0) * knocks + 0.10 * l.seam;
  let years = smoothstep(0.12, 1.0, age);
  // below 0 while it is new: then nothing is gone anywhere
  let gone = years * (0.40 + weak * 0.85) - (1.0 - smoothstep(0.0, 0.12, years)) * 0.8;
  let rag = 0.13;
  let here = coat(gone, vec2f(0.0), by, rag);
  let blur = 0.006 + pixel * 0.8;
  // from the open a plate's edge is seen at its depth: the same pattern once more where the eye comes out
  var deep = here;
  if (near > 0.0 && here < 0.06) { deep = coat(gone, slant * thick, by, rag); }
  let on = max(smoothstep(-blur, blur, here), 0.0);
  let floor_ = 1.0 - smoothstep(-blur, blur, deep);

  // the painted skin goes first and further
  let other = broad_askew(3, 0.41, by.yx + 0.83, 0.669, -0.743, 9.0).x;
  let skin_left = min(here - 0.03, (other - 0.5) * 1.5 + (f.x - 0.5) * 0.22 + 0.44 - years * (0.50 + 0.70 * weak) + (1.0 - smoothstep(0.0, 0.12, years)));
  let skin = smoothstep(-0.004 - pixel * 0.5, 0.004 + pixel * 0.5, skin_left);
  var q = vec4f(1.0); var k = vec4f(1.0);
  if (FINE && near > 0.0 && here > -0.05) { q = askew(1, 0.63, by + 0.37, vec2f(0.0), 0.891, -0.454); if (here < 0.24) { k = pattern(3, vec2f(0.93, 0.97), by.yx + 0.11); } }
  // long cracks through all of it, and a net of fine ones where it is loose
  let crack = max((1.0 - smoothstep(0.005, 0.014 + 0.034 * f.x * f.x, q.y)) * smoothstep(0.10, 0.40, age), (1.0 - smoothstep(0.012, 0.040, k.y)) * smoothstep(0.24, 0.06, here) * 0.8) * years;

  let gray = dot(own, vec3f(0.30, 0.50, 0.20));
  var paint = mix(own, vec3f(gray) * vec3f(1.08, 1.02, 0.90), age * (0.12 + 0.30 * n.x)) * (0.86 + 0.16 * n.y + 0.14 * (g.x - 0.5) + 0.08 * (f.y - 0.5));
  let hair = (1.0 - smoothstep(0.03, 0.12, skin_.y)) * near * years * smoothstep(0.44, 0.62, g.y * 0.6 + n.x * 0.4);
  paint *= (0.95 + 0.10 * skin_.x) * (1.0 - 0.30 * hair) * (1.0 - 0.50 * skin_.w * years) * (1.0 + (f.w - 0.5) * 0.18 * near);
  // dirt in clouds with a ragged rim, no stripes
  paint *= 1.0 - years * 0.26 * smoothstep(0.46, 0.60, g.x * 0.5 + f.x * 0.3 + f.z * 0.2);
  // trowel marks: broad and flat
  let wave = (g.x - 0.5) * 0.0038 + (n.x - 0.5) * 0.004;
  let top = Coat(paint * (1.0 - 0.66 * crack), clamp(0.86 + (f.x - 0.5) * 0.14, 0.4, 1.0), step_ + thin * 0.5 + wave + (f.x - 0.5) * 0.0012 + (skin_.x - 0.5) * 0.0006 - hair * 0.0005 - crack * 0.0042, 1.0 - 0.4 * crack, 0.0);
  let sandy = mix(vec3f(0.52, 0.480, 0.410), vec3f(0.35, 0.305, 0.240), smoothstep(0.34, 0.68, g.y * 0.6 + n.x * 0.4)) * (0.58 + 0.42 * f.y + 0.34 * f.z) * (1.0 + (f.w - 0.5) * 0.75 * near);
  let coarse = Coat(sandy * (1.0 - 0.60 * crack), 0.95, step_ + wave + (f.x - 0.5) * 0.0036 + (f.w - 0.5) * 0.0010 * near - crack * 0.0042, 1.0 - 0.4 * crack, 0.0);
  var left = mixed(coarse, top, skin);
  // a loose plate stands off a little towards its edge
  left.high += 0.0035 * smoothstep(0.10, 0.0, here) * years;
  // the edge of the skin throws a hair of shadow, and the plate's own edge catches the light or turns from it
  if (near > 0.0) {
    left.color *= 1.0 - 0.45 * exp(-abs(skin_left) * 80.0) * (1.0 - skin) * years;
    if (FINE && here < 0.05 && on > 0.0) { let lip = clamp((here - coat(gone, clamp(light.xy, vec2f(-1.6), vec2f(1.6)) * 0.008, by, rag)) * 18.0, -1.0, 1.0) * light.z; left.color *= 1.0 + smoothstep(0.05, 0.0, here) * near * years * 0.55 * lip; }
  }

  var c = left;
  if (on < 1.0) {
    let was = sunk;
    let wall = brickwork(vec3f(0.330, 0.128, 0.076), min(0.45 + 0.4 * age, 1.0), knocks, slant, light, by, n, f, g, near);
    // rests of the bed that it held on
    let rest = smoothstep(-0.16, -0.02, deep + (f.x - 0.5) * 0.30 + (g.y - 0.5) * 0.24) * 0.85 + 0.22 * smoothstep(0.45, 0.62, f.x);
    var behind = mixed(wall, Coat(sandy * 0.92, 0.95, 0.0015 + (f.x - 0.5) * 0.004, 0.9, 0.0), saturate(rest));
    if (near > 0.0) {
      let covered = smoothstep(0.0, 0.020, coat(gone, slant * thick + light.xy * thick, by, rag)) * light.z;
      sunk = min(sunk, 1.0 - covered * 0.86);
      behind.open *= 1.0 - 0.50 * smoothstep(-0.10, 0.0, deep);
    } else { behind.open *= 1.0 - 0.35 * smoothstep(-0.10, 0.0, here); sunk = was * mix(1.0, 0.80, smoothstep(-0.08, 0.0, here)); }
    // the broken edge itself: pale sand, rough
    let section = Coat(sandy * vec3f(1.22, 1.20, 1.16), 0.97, step_ * 0.5 + (f.x - 0.5) * 0.004, 0.80, 0.0);
    let hole = mixed(section, behind, floor_);
    sunk = mix(sunk, was, max(on, 1.0 - floor_));
    c = mixed(hole, left, on);
  }
  let chip = smoothstep(0.0, 0.0018 + pixel, broken) * smoothstep(-0.10, 0.02, here);
  return mixed(c, Coat(sandy * vec3f(1.16, 1.12, 1.04) * (0.70 + 0.60 * f.z), 0.96, (f.x - 0.5) * 0.012 + (f.z - 0.5) * 0.005, 0.9, 0.0), chip);
}

// Boards, as new ones lie, but grey: the soft wood between the rings is washed out, it splits along the grain, first at its ends.
fn timber(own: vec3f, at: vec3f, side: vec3f, long: vec3f, u: vec3f, v: vec3f, h: vec3f, age: f32, one: vec4f, l: Lie, n: vec4f, g: vec4f, f: vec4f, near: f32, by: vec2f, broken: f32, pixel: f32) -> Coat {
  let along = dot(at, long);
  let end = dot(h, long) - abs(along);
  let gray = vec3f(0.385, 0.375, 0.350);
  // sun and rain grey it, and a roof keeps its colour
  let faded = saturate(age * (0.75 + 1.00 * n.x) * (0.10 + 1.45 * one.y) + age * 0.35 * (g.x - 0.5));
  if (abs(dot(side, long)) > 0.72) {
    let across = at - long * along;
    let far = length(across + vec3f(0.031, 0.027, 0.036)) + (g.x - 0.5) * 0.03;
    let ring = fract(far * 62.0);
    let late = smoothstep(0.55, 0.95, ring) * (1.0 - smoothstep(0.95, 1.0, ring)) * near;
    let turn = atan2(across.y + 0.027 + across.x * 0.6, across.z + across.x + 0.036);
    let star = (1.0 - smoothstep(0.0, 0.06 + 0.10 * age, abs(fract(turn * 1.91 + 0.3) - 0.5 + (f.x - 0.5) * 0.25))) * smoothstep(0.30, 0.02, far) * age;
    let color = mix(own * vec3f(1.12, 1.02, 0.88), gray * 0.62, faded) * (1.0 - 0.45 * late) * (1.0 - 0.80 * star) * (0.75 + 0.45 * f.y);
    return Coat(color, 0.92, late * 0.002 - star * 0.010, 1.0 - 0.6 * star, 0.0);
  }
  let cross_ = at - long * along;
  let wide = (cross_.x + cross_.z + cross_.y * 0.62) / 0.14;
  let board = floor(wide);
  let own_ = lots(select(u32(board + 4096.0), 7u, dot(h, u) < 0.115 || dot(h, v) < 0.115), u32(by.x * 65535.0));
  // the picture's upwards is the grain
  let stands = abs(dot(long, v)) > 0.5;
  // what is no wider than a board is one board
  let single = dot(h, select(v, u, stands)) < 0.115;
  // boards that lie across the upright are wider: `wide` counts a metre there as 0.62
  let board_wide = 0.14 / dot(select(v, u, stands), vec3f(1.0, 0.62, 1.0));
  let own_edge = dot(h, select(v, u, stands)) - abs(dot(at, select(v, u, stands)));
  let from_edge = select((0.5 - abs(fract(wide) - 0.5)) * board_wide, 0.07, single);
  let shift = own_.xy + by;
  // each board from another part of the tree, half of them mirrored; where the middle of this board lies, across the grain
  let crossed = select(spot.y, spot.x, stands);
  let middle = select(crossed - (fract(wide) - 0.5) * board_wide, crossed - dot(at, select(v, u, stands)), single);
  let grown = (0.82 + 0.40 * own_.x) * select(-1.0, 1.0, own_.z > 0.5);
  // the knots stand in one half of the pattern, and three of four boards are cut from the other
  let cut_at_x = select(0.62 + 0.24 * fract(own_.y * 7.0), 0.14 + 0.24 * fract(own_.y * 7.0), own_.y < 0.25);
  let tree = grain_at(4, stands, vec2f(1.667 * grown, 0.4167 * abs(grown) * select(-1.0, 1.0, own_.x > 0.5)), vec2f(cut_at_x - middle * 1.667 * grown, own_.x * 5.0 + by.y));
  let fine = grain_at(2, stands, vec2f(3.1, 0.95), shift.yx);
  let knot = tree.w;
  let flame = mix(0.45, tree.x, 0.35 + 0.65 * near);
  let fibre = saturate(tree.y * 0.62 + fine.y * 0.38);
  // splits: long, thin, deep; more of them near the ends and on some boards
  let will = age * (0.30 + 0.55 * own_.z + 0.75 * exp(-end * 5.0));
  var split = smoothstep(0.10, 0.45, will) * step(0.52, fract(own_.z * 13.0 + own_.x));
  if (split > 0.0) { split *= 1.0 - smoothstep(0.02, 0.05 + 0.20 * will, grain_at(4, stands, vec2f(1.31, 0.37), shift.yx + own_.z).z + 0.10 * (fine.y - 0.5)); }
  let hair = (1.0 - smoothstep(0.02, 0.12, fine.z)) * age * near;
  let gap = 0.0016 + age * (0.0030 + 0.004 * own_.x);
  let soft = max(0.0013, pixel * 0.8);
  let joint = 1.0 - (1.0 - smoothstep(-soft, soft, from_edge - gap * 0.8)) * min(gap * 1.5 / max(pixel, 0.0001), 1.0);
  var wood = own * mix(vec3f(1.12, 1.04, 0.94), vec3f(0.52, 0.42, 0.34), flame * 0.80) * (0.74 + 0.5 * own_.z) * (0.66 + 0.68 * fibre);
  let silver = gray * mix(1.22, 0.46, flame * 0.85) * (0.72 + 0.55 * own_.z) * (0.24 + 1.52 * fibre) * mix(vec3f(1.04, 1.0, 0.94), vec3f(0.93, 0.99, 1.06), own_.y);
  wood = mix(wood, silver, faded);
  wood *= mix(vec3f(1.0), vec3f(0.50, 0.42, 0.35), knot * (0.50 + 0.50 * flame));
  // black where water stood: ends, around splits, in patches
  let black = saturate(smoothstep(0.54, 0.74, n.y * 0.5 + g.y * 0.5) + 0.7 * exp(-end * 11.0) * (0.4 + g.x)) * age;
  wood *= mix(1.0, 0.42, black * 0.8);
  wood *= (1.0 - 0.86 * split) * (1.0 - 0.60 * hair) * mix(0.12, 1.0, joint);
  // one lies a little deeper than the next, and what is between them is dark
  let groove = exp(-own_edge * (150.0 + 260.0 * own_.x)) * step(0.5, dot(h, select(v, u, stands)) * 40.0) * age;
  wood *= 1.0 - 0.85 * groove;
  // corners worn round and pale
  let gone = select(0.0, 1.0, cut_.hit);
  wood = mix(wood, mix(own * vec3f(1.15, 1.0, 0.84), gray * 1.2, 0.5) * (0.6 + 0.7 * fibre), gone * 0.45);
  let ridge = flame * (0.0006 + 0.0022 * age) * near + knot * 0.0018;
  return Coat(wood, clamp(0.80 + 0.20 * age - flame * 0.05, 0.0, 1.0), ridge - groove * 0.006 + (fibre - 0.5) * (0.0026 + 0.0040 * age) - split * (0.006 + 0.006 * age) - hair * 0.0014 + joint * 0.005 * near + (own_.x - 0.5) * 0.004 * age - gone * (0.002 - 0.006 * (fibre - 0.5)) + age * 0.0018 * (from_edge / 0.07), mix(0.35, 1.0, joint) * (1.0 - 0.6 * split), 0.0);
}
// A pattern of what runs lengthwise, along v or along u. `often` below 0 mirrors it.
fn grain_at(layer: i32, stands: bool, often: vec2f, by: vec2f) -> vec4f {
  let s = select(spot.yx, spot, stands); let x = select(spot_x.yx, spot_x, stands); let y = select(spot_y.yx, spot_y, stands);
  return textureSampleGrad(patterns, pattern_sampler, s * often + by, layer, x * often, y * often);
}

// Iron and steel, bare or painted (`surface.y`, metal, is 0). Rust begins where water stays: at edges, in seams, round bolts, at the foot; it runs
// down from there, and paint lifts at its rim.
fn iron(own: vec3f, surface: vec2f, rusty: bool, age_: f32, one: vec4f, l: Lie, n: vec4f, g: vec4f, f: vec4f, near: f32, by: vec2f, slant: vec2f, light: vec3f, broken: f32, up_u: bool, climb: f32, pixel: f32) -> Coat {
  let age = select(age_, 0.35 + 0.65 * age_, rusty);
  let bare = smoothstep(0.2, 0.6, surface.y);
  let wetted = 0.34 * l.seam * (0.55 + 0.9 * g.x) + 0.26 * exp(-l.edge * 16.0) * (0.15 + 1.7 * g.y) + 0.30 * one.w * exp(-max(climb, 0.0) * (2.0 + 5.0 * g.x)) * (0.1 + 1.6 * n.x) + 0.12 * l.run * one.y;
  let gone = age * (0.15 + 0.14 * age) + age * wetted * 1.45;
  let whole = coat(gone, vec2f(0.0), by, 0.20);
  // small spots break through round a large one
  let here = whole - 0.16 * smoothstep(0.60, 0.72, f.z * 0.6 + f.x * 0.4) * smoothstep(0.24, 0.03, whole) * age;
  let width = 0.004 + pixel * 0.8;
  let on = smoothstep(-width, width, here);
  // a brown breath round every spot, and long tears below it
  var tears = vec4f(0.0, 0.0, 1.0, 0.0);
  if (here < 0.30 || g.y > 0.55) { tears = pattern(2, select(vec2f(0.83, 0.33), vec2f(0.33, 0.83), up_u), by.yx); }
  let drops = smoothstep(0.30, 0.02, here) * saturate(tears.w * 0.9 + 0.7 * smoothstep(0.52, 0.76, tears.x)) * one.y * age;
  let halo = smoothstep(0.075, 0.0, here) * age;
  let scratch = (1.0 - smoothstep(0.01, 0.05, tears.z)) * step(0.55, g.y) * near * age;
  let gray = dot(own, vec3f(0.30, 0.50, 0.20));
  var skin = mix(own, vec3f(gray) * 1.08 + 0.01, age * (0.10 + 0.30 * n.x) * (1.0 - bare)) * (0.86 + 0.24 * n.y + 0.10 * (g.x - 0.5) + 0.06 * (f.y - 0.5));
  let crackle = (1.0 - smoothstep(0.02, 0.12, skin_.y)) * near * (1.0 - bare) * smoothstep(0.25, 0.60, age) * (0.35 + 0.65 * smoothstep(0.30, 0.0, here));
  skin *= (1.0 - 0.42 * crackle) * mix(0.93 + 0.14 * skin_.x, 1.0, bare) * (1.0 - 0.35 * skin_.w * age);
  // it swells before it breaks
  let blister = smoothstep(0.50, 0.66, f.x) * smoothstep(0.17, 0.02, here) * (1.0 - bare) * age;
  var sunward = whole;
  if (FINE && near > 0.0 && bare < 1.0 && abs(whole) < 0.07) { sunward = coat(gone, clamp(light.xy, vec2f(-1.6), vec2f(1.6)) * 0.0040, by, 0.20); }
  let lip = clamp((whole - sunward) * 26.0, -1.0, 1.0) * light.z * smoothstep(0.040, 0.0, here) * near * (1.0 - bare);
  skin *= 1.0 + 0.55 * lip;
  let stain = saturate(halo * 0.75 + drops * 0.85);
  skin = mix(skin, vec3f(0.215, 0.092, 0.030) * (0.6 + 0.7 * f.y), stain * 0.80);
  let plate = Coat(skin * (1.0 - 0.35 * scratch * (1.0 - bare)), clamp(surface.x * 0.85 + (g.y - 0.5) * 0.26 + (skin_.x - 0.5) * 0.14 + 0.10 * age + 0.40 * stain, 0.08, 1.0),
    mix(0.0005, 0.0001, bare) + smoothstep(0.05, 0.0, here) * (1.0 - bare) * 0.0012 + blister * 0.0024 + (g.x - 0.5) * 0.0034 + (f.x - 0.5) * 0.0004 - scratch * 0.0004 - crackle * 0.0006, 1.0, bare * (1.0 - stain));
  // rust: orange dust at the rim, brown further in, nearly black scales in the middle
  let depth = saturate(-here * 3.2 + (f.x - 0.5) * 0.9 + (g.y - 0.5) * 0.7);
  var q = vec4f(0.0);
  if (on < 1.0) { q = pattern(1, vec2f(3.7, 3.5), by); }
  let young = mix(vec3f(0.44, 0.165, 0.040), vec3f(0.30, 0.095, 0.026), f.y);
  let brown = mix(vec3f(0.185, 0.066, 0.026), vec3f(0.115, 0.045, 0.024), f.x);
  let dark = vec3f(0.052, 0.030, 0.022) * (0.7 + 0.8 * f.y);
  var ore = mix(mix(young, brown, smoothstep(0.05, 0.42, depth)), dark, smoothstep(0.50, 0.95, depth) * (0.35 + 0.65 * smoothstep(0.35, 0.65, g.x)));
  ore *= (0.78 + 0.44 * f.w * near + 0.22 * (1.0 - near)) * (1.0 - 0.35 * q.w);
  let scale = smoothstep(0.35, 0.75, depth) * smoothstep(0.42, 0.52, f.x * 0.6 + q.z * 0.4);
  let eaten = Coat(ore, 0.94 - 0.10 * scale, -0.0002 + (f.x - 0.5) * 0.0062 + (f.y - 0.5) * 0.0022 + (f.z - 0.5) * 0.0026 * near + scale * 0.0022 - q.w * 0.0026 + (f.w - 0.5) * 0.0008 * near, 1.0 - 0.35 * q.w, 0.0);
  if (near > 0.0 && on < 1.0) { sunk = 1.0 - 0.80 * (1.0 - on) * (1.0 - bare) * light.z * smoothstep(-0.004, 0.012, sunward); }
  // under the paint lies a grey coat that holds a little longer in places
  let primer = smoothstep(-0.004, 0.004, here + 0.13 * smoothstep(0.46, 0.60, g.x * 0.6 + n.y * 0.4) + (f.x - 0.5) * 0.10) * (1.0 - bare);
  let coated = mixed(eaten, Coat(mix(vec3f(0.355, 0.330, 0.285), young, 0.30 * f.x + 0.25 * stain) * (0.80 + 0.35 * f.y), 0.85, 0.0004 + (f.x - 0.5) * 0.0010, 1.0, 0.0), primer);
  var c = mixed(coated, plate, on);
  // paint is knocked off at the edges down to primer, bare metal shines there
  let chip = smoothstep(0.0, 0.0010 + pixel, broken * 0.6 - 0.001) * on;
  return mixed(c, Coat(mix(mix(vec3f(0.30, 0.085, 0.050), brown, 0.5), own * 1.15, bare) * (0.7 + 0.6 * f.y), mix(0.85, 0.32, bare), 0.0, 1.0, bare), chip);
}
