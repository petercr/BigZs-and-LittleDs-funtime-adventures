// Old boxes on the low and the medium level: what wear.wgsl works out was drawn once into the store (stored.blood, wear_fill.wgsl), and here it is only
// read. Stands where wear.wgsl stands otherwise, behind wear_edge.wgsl. After a change: node kit/plain/make-shader.mjs

@group(0) @binding(4) var<storage, read> table: array<u32>;
// how bright it is, how it leans and how open it is; at half the size its tint, how rough it is, how much sun comes in and how much is bare metal
@group(0) @binding(5) var kept_a: texture_2d<f32>;
@group(0) @binding(6) var kept_b: texture_2d<f32>;
@group(0) @binding(7) var kept_look: sampler;

const PLASTER = 16u;
var<private> sunk: f32 = 1.0;
var<private> cut_: Cut;
var<private> is_kept: bool = false;
// How it leans, in the world.
var<private> kept_lean: vec3f;

fn aging(kind: u32) -> bool { return true; }
fn seed_of(p: Point) -> i32 { return i32(wears[p.kind.z * RECORD + 1u].w) % 1024; }

struct Face { u: vec3f, v: vec3f, out: vec3f, which: i32 }
var<private> face_: Face;
fn face_of(p: Point) -> Face {
  let world = normalize(p.normal);
  let side = vec3f(dot(world, p.side_x), dot(world, p.side_y), dot(world, p.side_z));
  let a = abs(side);
  var u = vec3f(1.0, 0.0, 0.0); var v = vec3f(0.0, 1.0, 0.0); var which = 2;
  if (a.y > max(a.x, a.z)) { v = vec3f(0.0, 0.0, 1.0); which = 1; } else if (a.x > a.z) { u = vec3f(0.0, 0.0, 1.0); which = 0; }
  let axis = vec3f(1.0) - u - v;
  let back = dot(side, axis) < 0.0;
  return Face(u, v, axis * select(1.0, -1.0, back), which + select(0, 3, back));
}
// As in wear.wgsl, but what touches here is only looked for where an edge is near.
fn edged(p: Point, n: vec3f) -> vec3f {
  cut_ = Cut(false, false, 0.0, vec3f(0.0));
  face_ = face_of(p);
  let h = p.half_size; let u = face_.u; let v = face_.v;
  let past = h - abs(p.within); let eu = dot(past, u); let ev = dot(past, v);
  let b = min(0.006, 0.20 * min(h.x, min(h.y, h.z)));
  if (min(eu, ev) > MOST_CUT) { return n; }
  let su = select(-1.0, 1.0, dot(p.within, u) >= 0.0); let sv = select(-1.0, 1.0, dot(p.within, v) >= 0.0);
  let here = vec2f(dot(p.within, u), dot(p.within, v));
  let free = free_of(p.kind.y, list_of(p.kind.z, face_.which), here + vec2f(su * (eu + 0.003), 0.0), here + vec2f(0.0, sv * (ev + 0.003)));
  let from_eye = p.place - eye_here(); let way = normalize(from_eye);
  cut_ = cut_at(p.within, h, vec3f(dot(way, p.side_x), dot(way, p.side_y), dot(way, p.side_z)), u, v, face_.out, free, face_.which, p.kind.z, p.kind.y, length(from_eye) * 0.0011, 0.00003);
  if (cut_.hit) { return normalize(p.side_x * cut_.out.x + p.side_y * cut_.out.y + p.side_z * cut_.out.z); }
  let bend = sign(p.within) * clamp((b - past) / b, vec3f(0.0), vec3f(1.0));
  let own = bend * (abs(face_.out) + u * free.x + v * free.y);
  let bent = p.side_x * own.x + p.side_y * own.y + p.side_z * own.z;
  let size = length(bent);
  if (size < 0.5) { return n; }
  return normalize(mix(n, bent / size, clamp(1.6 - length(from_eye) * 0.02, 0.0, 1.0)));
}

const STORED_TILE = 64.0;
const TILE_NET = 60.0;
const TILES_WIDE = 16u;
fn aged(p: Point, kind: u32, bent: vec3f, long: vec3f, right: vec3f, down: vec3f, pixel: f32, painted: bool) -> Made {
  // nothing drawn yet: its own colour and roughness
  let none = Made(vec3f(1.0), vec4f(0.0), 0.0, 1.0, 0.0, 1.0);
  let first = u32(wears[p.kind.z * RECORD + 4u].z);
  if (first == 0u) { return none; }
  let many = table[first]; let more = table[first + 1u];
  let x = many & 65535u; let y = many >> 16u; let z = more & 65535u;
  // the finest piece of a side, metres (stored.blood)
  let fine = 0.03125 * exp2(f32((more >> 16u) & 255u));
  // whatever has just turned old does so bit by bit
  let there = f32(more >> 24u) / 255.0;
  let u = face_.u; let v = face_.v; let across = face_.which % 3;
  let cells = vec2u(select(x, z, across == 0), select(y, z, across == 1));
  let begins = first + 2u + select(0u, x * y + y * z + z * x, face_.which > 2) + select(0u, z * y, across > 0) + select(0u, x * z, across > 1);
  let at = vec2f(dot(p.within + p.half_size, u), dot(p.within + p.half_size, v)) / fine;
  let i = min(vec2u(max(at, vec2f(0.0))), cells * 16u - 1u);
  var entry = table[begins + (i.y >> 4u) * cells.x + (i.x >> 4u)];
  if (entry >= 0x80000000u) { entry = table[(entry & 0x7FFFFFFFu) + (i.y & 15u) * 16u + (i.x & 15u)]; }
  if (entry == 0u) { return none; }
  let tile = (entry & 1023u) - 1u; let level = (entry >> 10u) & 15u; let wide = f32(1u << level);
  let size = vec2f(textureDimensions(kept_a));
  let q = (vec2f(f32(tile % TILES_WIDE), f32(tile / TILES_WIDE)) * STORED_TILE + 2.0 + clamp(at / wide - vec2f(i >> vec2u(level)), vec2f(0.0), vec2f(1.0)) * TILE_NET) / size;
  // A new piece is read at a smaller size of itself first, as coarse as what it takes the place of, and gets sharp in a quarter of a second.
  let to = TILE_NET / (fine * wide) / size * exp2(f32((entry >> 14u) & 15u) * 0.25);
  let to_x = vec2f(dot(right, u), dot(right, v)) * to; let to_y = vec2f(dot(down, u), dot(down, v)) * to;
  let a = textureSampleGrad(kept_a, kept_look, q, to_x, to_y); let b = textureSampleGrad(kept_b, kept_look, q, to_x, to_y);
  let lean = a.yz * 2.0 - 1.0;
  let tint = b.xy - 128.0 / 255.0;
  let color = max(vec3f(a.x - tint.y + tint.x, a.x + tint.y, a.x - tint.y - tint.x), vec3f(0.0));
  kept_lean = (p.side_x * u.x + p.side_y * u.y + p.side_z * u.z) * lean.x + (p.side_x * v.x + p.side_y * v.y + p.side_z * v.z) * lean.y;
  is_kept = true;
  sunk = mix(1.0, min(b.w * 2.0, 1.0), there);
  kept_lean *= there;
  return Made(vec3f(1.0), vec4f(color * color, there), (b.z - p.surface.x) * there, mix(1.0, max(b.w * 2.0 - 1.0, 0.0), there), 0.0, mix(1.0, a.w, there));
}
