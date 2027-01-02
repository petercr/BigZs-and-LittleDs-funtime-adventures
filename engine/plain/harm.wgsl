// What has happened to a thing: burnt, wet, frozen. Only things whose `harm` says something are drawn with this, by shaders of
// their own (harm.blood says when they are made). It lies over whatever surface a thing has, pictures or patterns,
// and brings none itself. Behind stuff.wgsl. Places are metres in the thing's own axes. After a change: node kit/plain/make-shader.mjs

// Chance from a small table (harm.blood fills it) instead of sums: a harmed place asks for some two hundred of them, and a small card
// reads four at once for less than it needs to work out one. It comes round again after 256 cells, which nobody can see in anything as fine as this.
@group(0) @binding(2) var table: texture_2d<f32>;
@group(0) @binding(3) var table_look: sampler;
// Cells are whole numbers, kept as f32: the table comes round by itself. A sheet is a step to the side in it, whole 256ths, so `fract` loses nothing.
fn sheet(z: f32) -> vec2f { return fract(vec2f(37.0, 113.0) * z / 256.0); }
fn luck(cell: vec3f) -> f32 { return textureSampleLevel(table, table_look, (cell.xy + 0.5) / 256.0 + sheet(cell.z), 0.0).x; }
fn four(cell: vec2f, z: f32) -> vec4f { return textureGather(0, table, table_look, (cell + 1.0) / 256.0 + sheet(z)); }
fn lucky(cell: vec3f) -> vec3f { return four(cell.xy * 2.0, cell.z).xyz; }
// Between four cells, `k` of the way: in x the sheet itself, in y the next one, which stands beside it in the table. So the card's own filter does the sums.
fn between(low: vec2f, k: vec2f, z: f32) -> vec2f { return textureSampleLevel(table, table_look, (low + k + 0.5) / 256.0 + sheet(z), 0.0).xy; }
// `cloudy` and `pieces` of stuff.wgsl from it, and the first on a flat sheet as well.
fn misty(p: vec3f) -> f32 {
  let c = floor(p);
  let f = p - c;
  let k = f * f * (3.0 - 2.0 * f);
  let two = between(c.xy, k.xy, c.z);
  return mix(two.x, two.y, k.z);
}
fn misty_flat(p: vec2f, z: f32) -> f32 {
  let c = floor(p);
  let f = p - c;
  return between(c, f * f * (3.0 - 2.0 * f), z).x;
}
// The same with straight lines from cell to cell, which is all that can be seen in what is a few millimetres wide, for a third of the work.
// Straight lines keep closer to the middle, by 1.115 on a flat sheet and 1.177 in space. That is given back, or the brightest embers are missing.
fn grit(p: vec2f, z: f32) -> f32 { return textureSampleLevel(table, table_look, (p + 0.5) / 256.0 + sheet(z), 0.0).x * 1.115 - 0.0575; }
// Four different chances at once, for what is about the same size.
fn grit4(p: vec2f, z: f32) -> vec4f { return textureSampleLevel(table, table_look, (p + 0.5) / 256.0 + sheet(z), 0.0) * 1.115 - 0.0575; }
fn luck4(cell: vec3f) -> vec4f { return textureSampleLevel(table, table_look, (cell.xy + 0.5) / 256.0 + sheet(cell.z), 0.0); }
fn misty4(p: vec2f, z: f32) -> vec4f {
  let c = floor(p);
  let f = p - c;
  return textureSampleLevel(table, table_look, (c + f * f * (3.0 - 2.0 * f) + 0.5) / 256.0 + sheet(z), 0.0);
}
// Three soft ones for pushing a place about, from one reading: a slanted look at a flat sheet will do for that.
fn sways(p: vec3f) -> vec3f { return misty4(p.xy + vec2f(0.71, 0.58) * p.z, 61.0).xyz; }
fn grits(p: vec3f) -> f32 {
  let c = floor(p.z);
  let two = textureSampleLevel(table, table_look, (p.xy + 0.5) / 256.0 + sheet(c), 0.0).xy;
  return mix(two.x, two.y, p.z - c) * 1.177 - 0.0885;
}
fn shards(p: vec3f) -> vec3f {
  let c = floor(p - 0.5);
  var first = 9.0;
  var second = 9.0;
  var own = 0.0;
  for (var i = 0; i < 8; i++) {
    let o = c + vec3f(vec3i(i & 1, (i >> 1) & 1, i >> 2));
    let r = lucky(o);
    let d = o + 0.15 + 0.7 * r - p;
    let far = dot(d, d);
    if (far < first) { second = first; first = far; own = r.x; } else if (far < second) { second = far; }
  }
  return vec3f(sqrt(first), sqrt(second) - sqrt(first), own);
}

// 1 up to `low`, 0 from `high` on. `smoothstep` with its edges the other way round, or both the same, is something else on each card.
fn falls(low: f32, high: f32, x: f32) -> f32 { return 1.0 - smoothstep(low, max(high, low + 1e-5), x); }

// The same in a straight line, for what is narrower than a pixel. As steep as the other one is, or a crack would be hot in its very middle only.
fn ramp(low: f32, high: f32, x: f32) -> f32 { return saturate(1.3 * (x - low) / (high - low) - 0.15); }

struct Harm {
  // burnt, embers, wet, frost
  much: vec4f,
  // where the fire began, and how far it has come; 0: everywhere at once, below 0: nowhere yet
  start: vec4f,
  // what this part is made of, and the thing's own number
  what: vec4f,
  // another number, another part of the pattern, so far to the side in metres: two equal things don't burn alike
  place: vec4f,
}
@group(0) @binding(1) var<storage, read> harms: array<Harm>;

// Names that only harm knows: nothing said, and bone, far behind all of kit.Stuff.
const UNSAID = 0u;
const TUSK = 40u;

// How far the nearest of the uneven lines is, in cells, which cell it is, and a chance for that cell. A line lies at most 0.31 off its place: so the nearest is always
// one of the two round `y`, even where `y` is beyond one of them.
fn rows(y: f32, seed: f32) -> vec3f {
  let r = floor(y);
  let two = four(vec2f(r, seed), 71.0);
  let low = r + 0.62 * (two.w - 0.5);
  let top = r + 1.0 + 0.62 * (two.z - 0.5);
  let on = select(0.0, 1.0, y >= top) - select(0.0, 1.0, y < low);
  var chance = select(two.x, two.y, on > 0.0);
  // the cell before these two isn't among the four
  if (on < 0.0) { chance = luck(vec3f(r - 1.0, seed + 1.0, 71.0)); }
  return vec3f(min(abs(y - low), abs(top - y)), r + on, chance);
}

// Which way wood grows in a thing of this size: along its longest side. A model has three that are the same, and as it turns the last digit of
// one or the other is the larger: then it is the upright one, or the grain would jump about.
fn grain_of(h: vec3f) -> vec3f { return select(select(vec3f(0.0, 0.0, 1.0), vec3f(1.0, 0.0, 0.0), h.x * 1.001 >= h.z), vec3f(0.0, 1.0, 0.0), h.y * 1.001 >= max(h.x, h.z)); }
// What lies over the surface, one layer after the other.
struct Harmed {
  // so much of the colour below is left, and what comes on top of it
  tint: vec3f,
  color: vec3f,
  // how much of the roughness and the metal below is left, and what comes on top
  rough: vec2f,
  metal: vec2f,
  open: f32,
  // metres
  high: f32,
  glow: vec3f,
  soft: f32,
  // how much of the relief below lies under something level
  level: f32,
}
fn lay(w: ptr<function, Harmed>, color: vec3f, rough: f32, metal: f32, much: f32) {
  let a = saturate(much);
  (*w).tint *= 1.0 - a;
  (*w).color = mix((*w).color, color, a);
  (*w).rough = vec2f((*w).rough.x * (1.0 - a), mix((*w).rough.y, rough, a));
  (*w).metal = vec2f((*w).metal.x * (1.0 - a), mix((*w).metal.y, metal, a));
}

// Light of something that glows by its heat alone: 0 dark, 0.3 crimson, 0.6 orange, 1 nearly white.
fn ember(t: f32) -> vec3f { return vec3f(pow(t, 1.9) * 6.0, pow(t, 3.6) * 3.9, pow(t, 7.0) * 1.7); }

// Charcoal, by what a photo of a burnt wall shows. The wood has shrunk along its grain, so the deep cracks go across it, winding through many
// years of growth and dying out here and there. Between them the soft early wood of each year is burnt away further than the hard late wood,
// which leaves low steps along the grain, and across these go ticks as fine as hairs.
struct Coal { high: f32, crack: f32, heat: f32, groove: f32, tick: f32, top: f32, own: f32, knot: f32, ring: f32 }
// `uv`: metres across the grain and along it. `coal`: how far burnt, 0 to 1.
fn coal_of(plain: vec2f, coal: f32, near: f32, many: bool) -> Coal {
  // What is smaller than a pixel would only flicker: it gives way to its mean. So large a pixel is, in metres
  let dot_ = (1.0 - near) / 40.0;
  let dust = select(0.0, 1.0 - smoothstep(0.0019, 0.0026, dot_), many);
  let hairs = select(0.0, 1.0 - smoothstep(0.0021, 0.0029, dot_), many);
  // here and there a knot, too hard to burn. The grain flows round it
  let square = floor(plain / vec2f(0.11, 0.19));
  let any = lucky(vec3f(square, 97.0));
  let eye = (square + 0.25 + 0.5 * any.xy) * vec2f(0.11, 0.19);
  let big = (0.0060 + 0.0105 * any.x) * step(0.74, any.z);
  let to = plain - eye;
  // all of it that is needed further down: how far from its middle, in its own size, and the crack that runs out of it
  // and its rings: three shares in one number, of 12, 10 and 10 bits
  var knot = 4095u;
  var uv = plain;
  // three of four squares have none
  if (big > 0.0) {
    let away = length(to * vec2f(1.0, 0.72)) + (misty_flat(plain * 150.0, 15.0) - 0.5) * 0.0060 + (misty_flat(plain * 520.0, 16.0) - 0.5) * 0.0018;
    let off = away / big;
    uv.x -= to.x * 0.80 * exp(-off * off / 7.0);
    let star = 1.0 - smoothstep(0.02, 0.10, abs(dot(to, vec2f(any.y - 0.5, any.x + 0.2))) / max(length(to), 1e-5));
    let ring = saturate(rows(away / 0.0011 + 0.7 * any.x, 7.0).x);
    knot = u32(min(off * 0.5, 1.0) * 4095.0 + 0.5) | (u32(star * 1023.0 + 0.5) << 12u) | (u32(ring * 1023.0 + 0.5) << 22u);
  }

  // the years: 3 to 15 mm wide, each a slope with a drop at its end
  // one reading sways the years, the lines between the fibres and the long splits, and one frays the years and the cracks across them
  let sway = misty4(uv * vec2f(70.0, 19.0), 3.0);
  let fray = grit4(uv * vec2f(200.0, 89.0), 9.0);
  let year_at = uv.x / 0.0082 + 5.4 * misty_flat(uv * vec2f(21.0, 2.1), 41.0) + 0.55 * sway.x + 0.22 * fray.x;
  let year = floor(year_at);
  let slope = year_at - year;
  let jump = four(vec2f(year * 2.0 + 1.0, 14.0), 29.0).xw;
  // a few years often hold together and break as one
  let mine = floor(year / 3.0 + 0.4 * jump.y);
  let bunch = luck(vec3f(mine * 2.0, 35.0, 43.0));
  // how the rims of the cracks fray
  var tiny = vec3f(0.5);
  if (hairs > 0.0) { tiny = mix(tiny, grit4(uv * vec2f(480.0, 300.0), 18.0).xyz, hairs); }
  // a crack across, every 32 mm or so. It jumps where one year ends and the next begins, and runs a little aslant within each
  let wind = 0.8 * (misty_flat(vec2f(year * 0.10, uv.y * 4.0), 2.0) - 0.5) + 0.74 * (bunch - 0.5) + 0.20 * (jump.x - 0.5) * (slope - 0.5) + 0.15 * (fray.y - 0.5) + 0.045 * (tiny.x - 0.5) + 0.10 * (jump.y - 0.5);
  let first = rows(uv.y / 0.032 + wind, 3.0);
  let d = first.x * 0.032;
  let lasts = smoothstep(0.24, 0.46, misty_flat(vec2f(year * 0.16, first.y * 3.7), 11.0));
  let wide = (0.0004 + 0.0040 * misty_flat(vec2f(uv.x * 85.0, first.y * 5.1), 19.0)) * (0.75 + 0.5 * tiny.y) * lasts * (0.35 + 0.65 * coal);
  var crack = (1.0 - ramp(wide * 0.72, wide + 0.00018, d)) * step(0.0002, wide);
  // the edges of a block have shrunk back from its crack
  let round_ = (1.0 - smoothstep(0.0, 0.0034, d)) * lasts;
  // shorter ones between them, a few years long
  if (hairs > 0.0) {
    let second = rows(uv.y / 0.011 + 2.2 * wind + 3.0 * jump.y, 9.0 + floor(year * 0.4));
    let short_ = step(0.62, second.z);
    crack = max(crack, (1.0 - ramp(0.0002, 0.0008, second.x * 0.011)) * short_ * 0.75 * hairs);
  }
  // where one bunch of years ends it has come loose from the next, from this crack to that: so there are tiles
  let next = year + 1.0;
  let other = floor(next / 3.0 + 0.4 * luck(vec3f(next * 2.0 + 1.0, 14.0, 29.0)));
  // no block lies quite as the next one does, and each is as hot as it happens to be: the first
  let block = luck4(vec3f(first.y * 2.0 + 1.0, mine * 2.0, 33.0)).yzx;
  let apart = step(0.30, luck(vec3f(mine, first.y, 91.0))) * select(0.0, 1.0, other != mine);
  let gape = (0.0004 + 0.0011 * luck(vec3f(mine, first.y, 93.0))) * coal;
  crack = max(crack, (1.0 - ramp(gape, gape + 0.0003, (1.0 - slope) * 0.0082)) * apart);
  // and long splits with the grain, a hand apart, open here and closed there
  let split = rows(uv.x / 0.046 + 0.9 * misty_flat(uv * vec2f(9.0, 3.0), 51.0) + 0.16 * sway.z, 61.0);
  let gapes = 0.0030 * smoothstep(0.44, 0.74, misty_flat(vec2f(split.y * 7.3, uv.y * 8.0), 57.0)) * (0.35 + 0.65 * coal);
  crack = max(crack, (1.0 - ramp(gapes * 0.5, gapes + 0.0004, split.x * 0.046)) * step(0.0004, gapes));
  let own = first.z;
  // some years end in a deep dark line, others hardly show
  let strong = 0.12 + 0.88 * smoothstep(0.46, 0.68, misty_flat(vec2f(year * 1.7 + own * 19.0, uv.y * 15.0 + own * 3.0), 23.0));
  let groove = smoothstep(0.66, 0.90, slope) * (1.0 - smoothstep(0.97, 1.0, slope)) * strong;
  // what is known by now is added up here: fewer numbers to keep while the fine things are read
  // what lies beside a hot crack is hot too
  let warm = (1.0 - smoothstep(0.0, 0.0055, d)) * lasts * 0.42;
  let steps = (0.55 + 0.45 * saturate(slope * 1.3)) * (1.0 - 0.8 * smoothstep(0.62, 0.90, slope) * strong) * (1.0 - 0.7 * round_ * round_);
  let lies = -0.0026 * round_ * round_ + 0.0015 * strong * (slope * (1.0 - smoothstep(0.70, 0.94, slope)) - 0.4) + (block.x - 0.5) * 0.0016 + (block.x - 0.5) * 0.16 * (uv.x - floor(uv.x / 0.024) * 0.024) + (block.y - 0.5) * 0.14 * (uv.y - floor(uv.y / 0.032) * 0.032);
  // the mean of ticks and lines, for where they are too fine to see
  var tick = select(0.0, 0.08, many);
  var line_ = select(0.0, 0.09, many);
  if (hairs > 0.0) {
    let t = rows(uv.y / 0.0025 + 0.9 * tiny.z + 9.0 * jump.x, year + 40.0);
    tick = mix(tick, (1.0 - ramp(0.05, 0.24, t.x)) * smoothstep(0.35, 0.95, t.z) * near, hairs);
    // dark lines between the fibres, none long, close together in some places and rare in others
    let l = rows(uv.x / 0.0021 + 1.6 * sway.y + 3.0 * block.y, 5.0);
    let deep_ = smoothstep(0.40, 0.66, misty(vec3f(l.y * 3.1, uv.y * 62.0, 23.0 + first.y)));
    line_ = mix(line_, (1.0 - ramp(0.06, 0.30, l.x)) * deep_ * near, hairs);
  }
  // it is brittle, and falls to crumbs finer than a millimetre. From further off the same from coarser ones, or it would look like planks
  var fibre = 0.5;
  var crumb = 0.5;
  if (many && dust < 1.0) {
    let far_off = grit4(uv * vec2f(390.0, 210.0), 12.0);
    fibre = far_off.x;
    crumb = far_off.y;
  }
  if (dust > 0.0) {
    fibre = mix(fibre, grit(uv * vec2f(1300.0, 95.0), 7.0), dust);
    crumb = mix(crumb, grit(vec2f(uv.x * 820.0 + uv.y * 310.0, uv.y * 560.0 - uv.x * 240.0), 9.0) * 0.6 + grit(uv * vec2f(1900.0, 1500.0), 12.0) * 0.4, dust);
  }
  var c: Coal;
  let off = f32(knot & 4095u) / 2047.5;
  // cracks go round a knot, and only a thin one runs from its middle outwards
  if (off < 1.25) {
    let hardly = falls(0.9, 1.25, off);
    crack *= 1.0 - 0.9 * hardly;
    crack = max(crack, f32((knot >> 12u) & 1023u) / 1023.0 * hardly * 0.8);
  }
  c.crack = crack;
  c.heat = max(crack, warm);
  c.groove = max(groove, line_);
  c.tick = tick;
  c.own = block.z;
  c.top = steps * (0.10 + 1.05 * smoothstep(0.30, 0.64, crumb * 0.55 + fibre * 0.45));
  c.high = lies - 0.0060 * crack - 0.0005 * tick + 0.00055 * (fibre - 0.5) + 0.00080 * (crumb - 0.5) - 0.0011 * line_;
  // its own years go round it, and a gap where it has come loose from the wood
  if (off < 1.25) {
    c.knot = falls(0.86, 1.0, off);
    c.ring = (1.0 - falls(0.55, 0.92, off)) * c.knot;
    let ring = f32(knot >> 22u) / 1023.0;
    let loose = (1.0 - falls(0.93, 1.0, off)) * falls(1.06, 1.16, off);
    c.groove = max(mix(c.groove, (1.0 - smoothstep(0.10, 0.34, ring)) * 0.8, c.knot), loose);
    c.high = mix(c.high, 0.0010 * (crumb - 0.5) - 0.0009 * (1.0 - smoothstep(0.08, 0.36, ring)) - 0.004 * crack, c.knot) - 0.0030 * loose;
  }
  return c;
}

// Drops that hang on a smooth side, longer than wide and heaviest below: how far out from the middle of the nearest (1 at its rim), how far
// up in it (-1 to 1), how large it is, and a chance. `p` in cells.
fn hanging(p: vec3f, up: vec3f, time: f32) -> vec4f {
  let c = floor(p - 0.5);
  var best = vec4f(9.0, 0.0, 0.0, 0.0);
  for (var i = 0; i < 4; i++) {
    let a = c.x + f32(i & 1);
    let b = c.z + f32(i >> 1);
    // in one row of three they have grown too heavy: they run, stick, and run on, drawn out behind
    let row = luck(vec3f(a, 77.0, b));
    let runs = step(0.66, row) * step(0.9, up.y);
    let y = p.y + runs * (1.4 + 9.0 * (row - 0.66)) * (time + 0.50 * sin(time * 1.9 + row * 90.0));
    let foot = floor(y - 0.5);
    for (var k = 0; k < 2; k++) {
      let o = vec3f(a, foot + f32(k), b);
      let any = lucky(o + 211.0);
      let d = vec3f(p.x, y, p.z) - (o + 0.2 + 0.6 * any);
      let r = 0.07 + 0.33 * any.x * any.x * any.x;
      let high = dot(d, up);
      let beside = length(d - up * high);
      // narrow above, round below
      let wide = r * (1.0 - 0.45 * smoothstep(-0.2, 1.4, high / r));
      let far = length(vec2f(beside / wide, high / (r * select(1.0, 1.75 + 1.6 * runs, high > 0.0))));
      if (far < best.x) { best = vec4f(far, high / r, r, any.y); }
    }
  }
  return best;
}
// Ice crystals like small feathers that lie every which way: how much of one is here, and a chance for it. `q` in cells.
fn feathers(q: vec2f, seed: f32) -> vec2f {
  let c = floor(q - 0.5);
  var best = vec2f(0.0);
  for (var i = 0; i < 4; i++) {
    let o = c + vec2f(f32(i & 1), f32(i >> 1));
    let any = lucky(vec3f(o, seed));
    let d = q - (o + 0.2 + 0.6 * any.xy);
    let turn = any.z * 6.2831853;
    let way = vec2f(cos(turn), sin(turn));
    let along = dot(d, way);
    let beside = dot(d, vec2f(-way.y, way.x));
    // barbs that leave the rib at a slant, none as long or as thick as the next, and every third is missing
    let n = (along - abs(beside) * (0.55 + 0.5 * any.x)) * 7.0 + any.y * 5.0;
    let one = luck(vec3f(floor(n), floor(any.x * 999.0), select(0.0, 1.0, beside > 0.0)));
    let reach = max((0.18 + 0.50 * one) * (1.0 - 0.6 * abs(along)), 0.001);
    let barb = falls(0.10, 0.42 - 0.22 * one, abs(fract(n) - 0.5)) * falls(reach * 0.4, reach, abs(beside)) * step(0.33, one);
    let rib = falls(0.0, 0.045, abs(beside)) * falls(0.35, 0.80, abs(along));
    let h = max(barb * (0.45 + 0.55 * one), rib * 0.9) * falls(0.45, 0.85, length(d));
    if (h > best.x) { best = vec2f(h, one); }
  }
  return best;
}

// A place turned out of the axes, or one would see the cells of its grain as squares.
fn askew(p: vec3f) -> vec3f { return vec3f(p.x * 0.80 + p.y * 0.52 - p.z * 0.30, p.y * 0.81 - p.x * 0.55 + p.z * 0.20, p.z * 0.90 + p.x * 0.24 + p.y * 0.35); }

// `row`: which of the harms. A small card works on ten groups of points side by side while this shader holds at most 96 numbers at once, on
// eight up to 128, and then fire costs a seventh more; it holds 92. So leave nothing lying about from one part to the next: what the frost
// reads comes before the fire, what glows before the layers. And what has to wait for a reading before it can read costs the most.
// `here`: metres in its own axes. `side`: its own normal. `up`: where the world's up is in its axes. `facing`: how much that side looks at
// the camera. `long`: along which axis its grain runs. `closed`: how closed in the place is already. `bend`: how
// fast the softened normal turns, and that one is `even_n`. The rest as in `made_of`.
fn harmed_by(row: u32, given: u32, here: vec3f, side: vec3f, up: vec3f, facing: f32, long: vec3f, metal: f32, closed: f32, bend: f32, across: vec3f, down: vec3f, even_n: vec3f, near: f32, many: bool, time: f32) -> Harmed {
  var o = Harmed(vec3f(1.0), vec3f(0.0), vec2f(1.0, 0.0), vec2f(1.0, 0.0), 1.0, 0.0, vec3f(0.0), 0.0, 0.0);
  let much = harms[row].much;
  let number = harms[row].what.y;
  let at = here + harms[row].place.xyz;
  // a model that doesn't say what it is made of still says what is metal
  let kind = select(given, METAL, metal > 0.5);
  let is_metal = kind == METAL || kind == RUST;
  let is_wood = kind == WOOD || kind == UNSAID;
  let is_hide = kind == CLOTH;
  let is_tusk = kind == TUSK;
  let burns = is_wood || is_hide || is_tusk || kind == LEAVES || kind == LEAF || kind == GRASS;
  let along = dot(at, long);
  // the coordinate across the grain, on whichever side this is
  let a = abs(side - long * dot(side, long));
  let q = at - long * along;
  let flat_ = select(select(q.x + q.y * (1.0 - long.y), q.y + q.z, a.x > max(a.y, a.z)), q.x + q.z, a.y > max(a.x, a.z));
  let end_ = abs(dot(side, long)) > 0.72;
  let uv = select(vec2f(flat_, along), select(at.xy, select(at.xz, at.yz, long.x > 0.5), long.z < 0.5), end_);
  let long_noise = at - long * (along * 0.62);
  let wide = misty(long_noise * 10.0 + 3.0);
  let mid = misty(long_noise * 31.0 + 13.0);
  var small = 0.5;
  // on low only for frost on metal, whose clumps it makes
  if ((many || (is_metal && much.w > 0.0)) && near > 0.0) { small = mix(0.5, misty(askew(at) * 118.0), near); }
  let ragged = wide * 0.55 + mid * 0.30 + small * 0.15 - 0.5;

  // for the frost, and before the fire: behind it, all that this needs would have to be kept so long
  let cold = much.w;
  var ice_a = 0u;
  var ice_b = 0u;
  var grown = 0.0;
  if (cold > 0.0) {
    // How much of an edge it is. The softened normal leans away from the triangle's own towards each edge, evenly over all triangles of a flat
    // side; and where it turns within millimetres it is one in any case
    let own_side = cross(across, down);
    let own_size = dot(own_side, own_side);
    var leans = 0.0;
    // seen from its very edge a triangle has no side to tell
    if (own_size > 1e-24) { leans = 1.0 - min(abs(dot(own_side, even_n)) * inverseSqrt(own_size), 1.0); }
    let at_edge = max(smoothstep(110.0, 230.0, bend), 0.85 * smoothstep(0.022, 0.16, leans));
    // single crystals only where one can see them; from further off they are one soft white
    let dot_ = (1.0 - near) / 40.0;
    let sharp = 1.0 - smoothstep(0.00045, 0.0011, dot_);
    var dust = 0.5;
    if (sharp > 0.0) { dust = mix(0.5, misty(at * 460.0) * 0.6 + misty(at.zxy * 1100.0) * 0.4, sharp); }
    var ridges = 0.0;
    if (is_wood) { ridges = misty_flat(vec2f(uv.x * 230.0, uv.y * 8.0), 99.0) - 0.5; }
    let glint = step(0.945, luck(floor(at * 900.0)));
    // it gathers where the air gets at a thing from more than one side: on edges, tips and whatever looks up, first on iron, last in the gaps
    let edge = at_edge * (0.12 + 1.10 * smoothstep(0.43, 0.62, wide * 0.40 + mid * 0.38 + small * 0.22)) * (0.62 + 0.38 * smoothstep(-0.6, 0.5, dot(side, up))) * select(1.0, 0.25 + 0.95 * smoothstep(0.46, 0.60, small * 0.6 + mid * 0.4), is_wood);
    let c = cold * 1.30 - 0.72 + 0.80 * edge + 0.50 * max(dot(side, up), 0.0) + select(select(0.0, 0.05, is_tusk), 0.06, is_metal) - 0.35 * closed + 0.30 * ridges - 0.85 * ragged
      // it does not come everywhere at once: from places here and there it spreads, over cold iron before wood
      + (1.0 - cold) * (2.5 * (wide - 0.5) + 0.7 * (small - 0.5) + select(0.0, 0.26, is_metal));
    // while it still grows it comes grain by grain, thin at first; an edge without grain would look like paint that flakes
    let grows = c + (1.0 - cold) * 1.3 * (dust - 0.5);
    let begun = smoothstep(-0.25, 0.12 + 0.23 * cold, grows) * smoothstep(0.0, 0.06, cold);
    let rime = smoothstep(0.06, 0.62 + 0.22 * cold, grows);
    // the dearest of it all, so only where there is rime for them to stand on
    var stars = 0.0;
    if (sharp > 0.0 && rime > 0.05) {
      let a_ = abs(side);
      let lies = select(select(here.xy, here.zy, a_.x > a_.z), here.xz, a_.y > max(a_.x, a_.z)) + number * 0.37 + vec2f(mid, small) * 0.003;
      stars = feathers(lies * 85.0, 3.0).x * sharp;
      if (many) { stars = max(stars, feathers(lies * 210.0 + 7.0, 5.0).x * sharp * 0.8); }
    }
    let crystals = saturate(stars) * smoothstep(0.05, 0.55, rime);
    // seen along the surface one looks through many of them, and they close to a white rim
    let hem = pow(1.0 - saturate(facing), 3.0) * smoothstep(0.02, 0.45, rime);
    // black iron stays black between patches that are white: a thin even film on it would look like zinc, so there it is all or nothing
    let gathers = wide * 0.35 + mid * 0.40 + 0.45 * min(rime, 0.36);
    var patch_ = smoothstep(0.42, 0.60, gathers + dust * 0.25 - select(0.05, 0.155 - 0.16 * (small - 0.5), is_metal) + 0.25 * edge);
    var white_ = 0.22 + 0.70 * dust;
    // And it is grain wherever one stands. Where the fine one gets smaller than a pixel another takes over whose cells stay a good two pixels wide, or
    // it would be a soft white that looks like something mirrored in the metal. It only frays clumps that stay where they are: a grain that alone made
    // the white would be another one with every step towards it. By a pixel's shorter side: what is near but at a slant keeps the fine one
    let afar = select(0.0, smoothstep(3.4e-7, 6.0e-7, min(dot(across, across), dot(down, down))), is_metal);
    if (afar > 0.0) {
      let level = -log2(max(dot_, 0.0003) * 1.50);
      let t = fract(level);
      let turned = askew(at) * exp2(floor(level));
      // two sizes, one twice the other, and what the mixing takes from the strength is given back
      let grain = (mix(misty(turned), misty(turned * 2.0), t) - 0.5) * inverseSqrt(t * t + (1.0 - t) * (1.0 - t)) * (1.0 - smoothstep(0.004, 0.010, dot_));
      patch_ = mix(patch_, smoothstep(0.41, 0.71, gathers + 0.35 * (small - 0.5) + 0.32 * grain + 0.38 * edge), afar);
      white_ = mix(white_, 0.82 + 0.75 * grain, afar);
    }
    let covers = saturate(patch_ * begun * (0.02 + 0.13 * dust + select(0.0, 0.30, is_metal)) + patch_ * rime * white_ + crystals * 0.45 + hem * select(0.5, 0.25, is_metal));
    let spark = glint * smoothstep(0.10, 0.45, rime) * sharp;
    // thirteen numbers are kept as three, or the rain and the fire would have to hold them all
    let film = begun * select(select(0.45, 0.90, is_hide), 0.85 * patch_, is_metal);
    let white = rime * 0.7 + 0.5 * (dust - 0.3) + crystals * 0.6 + hem;
    ice_a = pack4x8unorm(vec4f(film, begun, white, crystals));
    ice_b = pack4x8unorm(vec4f(covers, covers * select(0.94, 0.66 + 0.40 * smoothstep(0.35, 0.60, dust), is_metal), spark, afar));
    grown = near * (rime * (dust - 0.5) * 0.0009 + crystals * 0.0007);
  }

  // --- fire
  let burnt = much.x;
  if (burnt > 0.0) {
    let start = harms[row].start;
    var far = 0.0;
    var climbs = 0.0;
    if (start.w != 0.0) {
      let way = here - start.xyz;
      far = length(way) / max(start.w, 0.0001);
      climbs = max(dot(way, up), 0.0) / max(length(way), 0.001);
    }
    // flames lick upwards, and soot goes further that way than the fire
    // (the last part: a fire that has only just begun has reached nothing yet)
    var b = burnt * 1.9 - 0.2 - far * (1.0 - 0.32 * climbs) - ragged * 1.05 - 3.0 * (1.0 - smoothstep(0.0, 0.05, burnt));
    let soot = smoothstep(-0.75 - 0.35 * climbs, 0.15, b + ragged * 0.5) * smoothstep(0.0, 0.12, burnt);
    let hot = much.y;
    if (burns) {
      // a tusk is thick and slow to burn, evenly, and first on the side the flames come from
      if (is_tusk) {
        let rises = at - up * dot(at, up);
        let lick = misty(rises * 34.0 + up * (dot(at, up) * 9.0) + 71.0) * 0.65 + misty(rises * 95.0 + up * (dot(at, up) * 26.0) + 73.0) * 0.35 - 0.5;
        b = b - 0.42 + 0.60 * ragged - 0.40 * dot(side, up) + 1.05 * lick;
        // the heat crazes it long before it is black
        if (b > -0.45 && near > 0.0) {
          let craze = shards(at * vec3f(150.0, 46.0, 150.0) + vec3f(small, mid, small) * 1.6);
          let thin = (1.0 - smoothstep(0.0, 0.030, craze.y)) * smoothstep(0.42, 0.66, craze.z * 0.45 + wide * 0.60) * smoothstep(-0.45, 0.0, b) * near;
          o.tint *= 1.0 - 0.60 * thin;
          o.high -= 0.00008 * thin;
        }
      }
      let toast = smoothstep(-0.55, 0.12, b);
      let coal = smoothstep(0.30, 0.62, b);
      // Only wood goes on glowing. It does so in beds, where much has burnt and one piece warms the other: hottest deep in the cracks in
      // the middle of a bed, crimson at its rim, and out everywhere else. Here already: one number to keep instead of a place
      var bed = 0.0;
      if (hot > 0.0 && is_wood && coal > 0.0) { bed = smoothstep(0.50, 0.84, misty(here * 5.5 + 41.0 + number) * 0.70 + misty(here.zxy * 15.0 + 5.0) * 0.30 + 0.10 * b + 0.20 * hot - 0.16); }
      var gap = 0.0;
      var heat = 0.0;
      var dips = 0.0;
      var edge = 0.0;
      var own = 0.5;
      var face = vec3f(0.028, 0.028, 0.030);
      var face_rough = 0.6;
      if (is_hide) { o.high += toast * (wide - 0.5) * 0.006; }
      if (is_wood && coal > 0.0) {
        let c = coal_of(uv, coal, near, many);
        gap = c.crack;
        heat = c.heat * (1.0 - 0.6 * c.top * (1.0 - c.crack));
        own = c.own;
        edge = c.top;
        dips = max(max(c.groove, c.tick * 0.75), (1.0 - c.top) * 0.55);
        o.high += coal * c.high * 1.35;
        // brown silk where it is whole, black where it goes down
        let silk = 0.42 + 0.58 * smoothstep(0.30, 0.64, wide * 0.5 + mid * 0.5);
        face = mix(vec3f(0.0046, 0.0036, 0.0030), mix(vec3f(0.074, 0.052, 0.038), vec3f(0.215, 0.158, 0.118), own * own), c.top * silk) * (1.0 - 0.97 * c.groove) * (1.0 - 0.80 * c.tick);
        face_rough = 0.88 - 0.16 * c.top * silk * own;
        // a knot is only singed: brown, with a pale rim that has burnt to ash
        let hard = mix(vec3f(0.066, 0.032, 0.016), vec3f(0.250, 0.180, 0.110), c.ring * c.ring * smoothstep(0.35, 0.65, mid)) * (0.30 + 0.9 * small * (0.5 + mid)) * (1.0 - 0.85 * c.groove);
        face = mix(face, hard, c.knot);
        o.open *= 1.0 - coal * (0.62 * c.groove + 0.25 * (1.0 - c.top));
      } else if (is_hide && coal > 0.0) {
        // hide shrivels, blisters and bakes to a crust
        let bent = sways(at * 41.0) * 1.5 + vec3f(small, mid, small) * 0.7;
        let crust = shards(at * 58.0 + bent);
        gap = (1.0 - smoothstep(0.01, 0.03 + 0.14 * mid, crust.y)) * coal * smoothstep(0.55, 0.76, crust.z * 0.5 + wide * 0.6);
        edge = smoothstep(0.25, 0.75, crust.x);
        own = crust.z;
        o.high += coal * ((0.7 - crust.x) * 0.0024 - 0.0020 * gap);
        face = mix(vec3f(0.014, 0.010, 0.008), vec3f(0.046, 0.030, 0.021), own);
        // fat has cooked out of it and set like tar, here and there
        let tar = smoothstep(0.54, 0.68, mid * 0.6 + wide * 0.4);
        face = mix(face, vec3f(0.012, 0.0065, 0.0040), tar);
        face_rough = mix(0.90, 0.40, tar * (1.0 - 0.7 * gap));
      } else if (is_tusk && coal > 0.0) {
        // bone goes brown, then black, and white where nothing is left to burn
        let bent = sways(at * 33.0) * 1.7;
        let crack = shards(at * vec3f(120.0, 27.0, 120.0) + bent);
        gap = (1.0 - smoothstep(0.0, 0.025 + 0.05 * small, crack.y)) * coal * smoothstep(0.46, 0.74, crack.z * 0.5 + mid * 0.5);
        own = crack.z;
        edge = 0.4;
        o.high -= gap * 0.0016;
        face = mix(vec3f(0.013, 0.011, 0.010), vec3f(0.46, 0.44, 0.40), smoothstep(0.62, 1.05, b + 0.9 * (wide - 0.5) + 0.4 * (mid - 0.5)));
        face_rough = mix(0.42, 0.94, smoothstep(0.62, 1.0, b));
      }
      // what glows, and the ash on it. All this before the first layer, or all of `o` would have to be kept while it is worked out
      var t = 0.0;
      var flaky = 0.0;
      if (hot > 0.0 && is_wood && coal > 0.0) {
        if (bed > 0.0) {
          // what lies deep keeps its heat, and it breathes
          let breath = 0.50 + 0.50 * misty(at * 13.0 + vec3f(0.0, -time * 0.22, time * 0.31));
          let deep = max(max(heat, gap), smoothstep(0.62, 0.95, closed)) * coal;
          // in the bed the coal itself glows, each block as hot as it happens to be, more down in its grooves than on top, where ash lies in
          // flakes that come off
          let uneven = 0.40 + 0.60 * smoothstep(0.30, 0.70, grits(at.yzx * 150.0 + vec3f(3.0, time * 0.10, 0.0)) * 0.5 + misty(at.zxy * 44.0) * 0.5);
          let ashy = smoothstep(0.455, 0.515, small * 0.40 + 0.35 * grits(at.zxy * 230.0 + 21.0) + 0.25 * mid) * (1.0 - 0.75 * dips) * (1.0 - gap);
          let block_ = 0.45 + 0.75 * own;
          let through = coal * (0.30 + 0.34 * bed) * block_ * (0.42 + 0.70 * dips) * (1.0 - 0.86 * ashy);
          t = hot * (0.74 + 0.26 * breath) * bed * max(through, deep * (0.30 + 0.70 * bed) * uneven);
          flaky = ashy * smoothstep(0.08, 0.45, bed) * coal * 0.80;
        }
        // and at the edge of the fire single fibres glow, on what is black already
        if (abs(b - 0.56) < 0.20) {
          let strand = misty_flat(vec2f(uv.x * 260.0, uv.y * 24.0), 87.0) * 0.6 + grit(vec2f(uv.x * 700.0, uv.y * 60.0), 88.0) * 0.4;
          let rim = (b + 0.16 * (strand - 0.5) - 0.56) / 0.034;
          let line_ = exp(-rim * rim) * smoothstep(0.42, 0.62, wide) * smoothstep(0.42, 0.72, strand) * 0.62 * coal * coal * (0.25 + 0.75 * max(dips, gap));
          t = max(t, hot * line_);
        }
      }
      // toasted, roasted, black with soot, and then coal
      let ashen = smoothstep(0.75, 1.55, b);
      let roast = smoothstep(-0.12, 0.24, b);
      let black = smoothstep(0.14, 0.40, b);
      o.tint *= mix(vec3f(1.0), select(vec3f(0.74, 0.50, 0.30), vec3f(0.86, 0.60, 0.34), is_tusk), toast);
      lay(&o, vec3f(0.052, 0.0215, 0.0085) * (0.5 + 1.0 * mid), select(0.46, 0.24, is_tusk), 0.0, roast * 0.90);
      lay(&o, vec3f(0.0075, 0.0065, 0.0060), select(0.88, 0.55, is_tusk), 0.0, max(black * 0.96, soot * select(0.20, 0.14, is_tusk) * (0.4 + 1.2 * mid)));
      lay(&o, face, face_rough, 0.0, coal);
      // ash stays where it is rough and where an edge has burnt through; wind and falling take it off the rest
      let flakes = smoothstep(0.42, 0.66, small * 0.55 + mid * 0.45 + 0.16 * edge);
      let ash = (ashen * (0.06 + 0.94 * flakes * flakes) * 0.42 * smoothstep(0.40, 0.66, wide) + coal * edge * flakes * 0.12 + coal * smoothstep(0.25, 0.75, dot(side, up)) * (0.35 + 0.5 * flakes)) * (1.0 - gap) * select(0.45, 1.0, is_wood) * (1.0 - 0.88 * smoothstep(0.15, 0.60, much.z));
      lay(&o, vec3f(0.36, 0.325, 0.285) * (0.70 + 0.5 * small), 0.93, 0.0, ash);
      lay(&o, vec3f(0.004), 0.95, 0.0, gap * coal * 0.92);
      o.open *= mix(1.0, 0.07, gap * coal) * (1.0 - 0.22 * edge * coal);
      if (flaky > 0.0) { lay(&o, vec3f(0.36, 0.34, 0.32) * (0.45 + 0.8 * small), 0.95, 0.0, flaky); }
      if (t > 0.0) { o.glow += ember(saturate(t)); }
    } else {
      // what can't burn only gets black, thickest in its hollows and where the flames went
      let hollow = saturate(closed * 1.3 - 0.25);
      let patchy = saturate(soot * (0.10 + 1.05 * smoothstep(0.40, 0.62, mid * 0.55 + wide * 0.30 + small * 0.15) + 0.9 * hollow) + smoothstep(0.1, 0.9, b) * 0.10);
      if (is_metal) {
        // hot steel blooms straw, brown and blue, and in the fire a grey-blue scale grows on it that flakes off
        let bloom = smoothstep(-0.65, -0.25, b) * (1.0 - smoothstep(0.35, 0.95, b));
        o.tint *= mix(vec3f(1.0), mix(vec3f(1.35, 0.86, 0.46), vec3f(0.62, 0.72, 1.22), smoothstep(-0.25, 0.25, b + 0.8 * (mid - 0.5))), bloom * 0.8);
        o.high += (small - 0.5) * 0.0004 * soot;
        if (b > 0.30) {
          let chips = shards(at * 170.0 + vec3f(small, mid, small) * 2.4);
          let scale = smoothstep(0.30, 0.8, b) * smoothstep(0.46, 0.60, chips.z * 0.34 + mid * 0.40 + small * 0.26);
          o.high += scale * 0.0006;
          lay(&o, mix(vec3f(0.062, 0.066, 0.076), vec3f(0.098, 0.044, 0.022), smoothstep(0.52, 0.74, small * 0.35 + wide * 0.65)) * (0.60 + 0.5 * chips.z), 0.50, 0.65, scale * 0.60);
        }
        if (hot > 0.0 && b > 1.0) { o.glow += ember(saturate(hot * smoothstep(1.0, 1.75, b) * (0.15 + 0.05 * misty(at * 13.0 + vec3f(0.0, -time * 0.22, time * 0.31))) * (0.55 + 0.9 * mid))); }
      }
      lay(&o, vec3f(0.0085, 0.0075, 0.0070), select(0.92, 0.70, is_metal), select(0.0, 0.35, is_metal), patchy * select(0.94, 0.82, is_metal));
    }
  }

  // --- rain
  let rain = much.z;
  if (rain > 0.0) {
    let wet = saturate(rain * 1.7 - 0.75 * (0.5 + ragged));
    let drinks = min(select(select(select(0.86, 0.74, is_hide), 0.30, is_tusk), 0.0, is_metal) * (0.50 + 0.72 * smoothstep(0.36, 0.60, misty_flat(vec2f(uv.x * 26.0, uv.y * 3.6), 109.0) * 0.62 + wide * 0.38 + 0.30 * closed)), 0.93);
    o.tint *= mix(1.0, 1.0 - drinks, wet);
    o.color *= mix(1.0, 1.0 - drinks * 0.6, wet);
    // black crumbs are too rough to shine as one, and would only glitter
    let is_tight = is_metal || is_tusk;
    // water stands in seams and below whatever sticks out
    let seam = smoothstep(0.40, 0.75, closed) * wet;
    let streak = smoothstep(0.42, 0.62, misty_flat(vec2f(uv.x * 62.0, uv.y * 2.4), 95.0) * 0.7 + 0.3 * mid);
    o.tint *= select(1.0 - 0.42 * streak * wet - 0.40 * seam, 1.0 - 0.15 * seam, is_tight);
    let film = select(mix(0.46, mix(0.36, 0.17, max(streak, seam)), saturate(o.tint.y * 2.5)), select(0.17, 0.09, is_tusk), is_tight);
    o.rough = mix(o.rough, vec2f(0.0, film), wet * 0.90);
    // a film of water lies level over dents and tool marks: without this each of them would mirror another piece of sky
    o.level = wet * select(select(select(0.0, 0.62, is_wood), 0.84, is_metal), 0.80, is_tusk);
    // the same for scale and cracks that the fire has left on iron and tusk
    o.high *= 1.0 - wet * select(0.12, 0.90, is_tight);
    // it runs down in threads that find each other
    let g = dot(at, up);
    let c = at - up * g;
    let sways = 0.7 * misty(c * 19.0 + up * (g * 9.0)) + 0.35 * misty(c * 60.0 + up * (g * 31.0));
    let run = misty(c * 52.0 + up * (g * 1.5) + sways);
    if (is_tusk) { o.tint *= 1.0 - wet * (0.16 + 0.30 * smoothstep(0.25, 0.60, closed) + 0.22 * smoothstep(0.50, 0.68, misty_flat(vec2f(uv.x * 120.0, uv.y * 9.0), 113.0))); }
    let steep_ = 1.0 - smoothstep(0.55, 0.95, abs(dot(side, up)));
    let thread = smoothstep(0.62, 0.72, run) * steep_ * smoothstep(0.35, 0.7, rain) * select(1.0, 0.0, is_wood);
    // it comes down in pulses
    let bead = smoothstep(0.50, 0.90, misty(c * 33.0 + up * (g * 23.0 + time * 3.1)));
    o.high += thread * (0.0007 + 0.0012 * bead) * wet;
    o.tint *= 1.0 - 0.22 * thread * wet;
    // on wood it follows the furrows of the grain: thin runs that fill them, broken off and going on further down, and all of it slowly moving
    let furrow = misty_flat(vec2f(uv.x * 300.0, uv.y * 3.0), 103.0);
    let fills = select(0.0, smoothstep(0.56, 0.68, furrow) * smoothstep(0.34, 0.62, misty_flat(vec2f(uv.x * 90.0, uv.y * 7.0 + time * 0.35), 107.0)), is_wood) * steep_ * wet;
    // the relief is under water there: smooth and level
    o.high *= 1.0 - 0.7 * fills;
    o.high += fills * 0.00035;
    o.tint *= 1.0 - 0.30 * fills;
    o.rough = mix(o.rough, vec2f(0.0, 0.07), fills * 0.9);
    var drop = 0.0;
    if (many && near > 0.0) {
      // whatever else drinks what falls on it or lets it run; on iron and tusk drops hang, clear, dark above and bright below, where the light gathers in them
      if (is_tight) {
        let one = hanging(at * 122.0, up, time);
        drop = (1.0 - smoothstep(0.80, 1.0, one.x)) * step(select(0.30, 0.55, is_tusk), one.w) * near * smoothstep(0.1, 0.5, rain);
        o.high += drop * sqrt(max(1.0 - one.x * one.x, 0.0)) * one.z * 0.0046;
        let gathers = falls(-0.75, 0.35, one.y) * (1.0 - smoothstep(0.55, 0.95, one.x));
        o.tint *= mix(1.0, mix(0.50, 1.30, gathers), drop);
        // the sky once more in its lower half, and one small bright spot above
        let spot = smoothstep(0.30, 0.42, one.y) * falls(0.58, 0.72, one.y) * falls(0.40, 0.62, one.x);
        o.color += (vec3f(0.20, 0.235, 0.27) * gathers + vec3f(0.75, 0.80, 0.86) * spot) * drop;
        // between them the fine ones that have not found each other yet
        let few = hanging(at * 330.0 + 5.0, up, 0.0);
        let bead_ = (1.0 - smoothstep(0.75, 1.0, few.x)) * step(select(0.60, 0.74, is_tusk), few.w) * (1.0 - drop) * near * smoothstep(0.2, 0.6, rain);
        o.high += bead_ * sqrt(max(1.0 - few.x * few.x, 0.0)) * few.z * 0.0015;
        o.color += (vec3f(0.16, 0.19, 0.22) * falls(-0.75, 0.35, few.y) + vec3f(0.50, 0.54, 0.58) * smoothstep(0.30, 0.42, few.y) * falls(0.40, 0.62, few.x)) * bead_;
        drop = max(drop, bead_);
      }
    }
    let smooth_ = max(thread * wet, drop);
    o.rough = mix(o.rough, vec2f(0.0, 0.055), smooth_ * 0.92);
    o.metal = mix(o.metal, vec2f(0.0, 0.0), smooth_ * select(0.0, 0.45, is_metal));
  }

  // --- frost
  if (cold > 0.0) {
    let ice = unpack4x8unorm(ice_a);
    let covers = unpack4x8unorm(ice_b);
    let spark = covers.z;
    o.rough = mix(o.rough, vec2f(0.0, select(select(0.34, 0.92, is_hide), 0.62 + 0.23 * covers.w, is_metal)), ice.x);
    o.tint *= mix(vec3f(1.0), vec3f(0.80, 0.87, 0.95), ice.y * 0.7);
    lay(&o, mix(vec3f(0.56, 0.67, 0.78), vec3f(0.92, 0.95, 0.98), ice.z), mix(0.68, 0.40, ice.w), 0.0, covers.y);
    o.glow *= 1.0 - covers.x;
    o.high += grown;
    // here and there a side of ice throws the light straight back
    o.rough = mix(o.rough, vec2f(0.0, 0.06), spark);
    o.color += vec3f(0.55, 0.62, 0.70) * spark * 1.7;
    // small cracks are filled and bridged by it
    o.high *= 1.0 - 0.45 * covers.x;
    o.soft = covers.x * 0.85;
    o.open = mix(o.open, 1.0, covers.x * 0.6);
  }
  return o;
}
