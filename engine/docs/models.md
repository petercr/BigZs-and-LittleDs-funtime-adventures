# Models out of formulas: orc make

A model is one small Blood file, `models/NAME.blood`. It says two things: how far any place is from the thing's skin, and what colour the skin has there. `orc make NAME` makes the triangles, unwraps them, bakes the fine shape into pictures, writes `assets/NAME.glb` and draws a sheet of it from all sides. It needs clang 16 or newer; `orc doctor` tells whether it is there. Without it `engine/art/sculpt.mjs` makes models with Node only: [looks.md](looks.md), part 2.

The file is a program of its own for this computer. It is no part of the game, never uses `kit`, and the game never uses it.

**`orc make` builds what lies in `models/` into a program and runs it on this computer.** Blood gives a shape no rights to files, programs or the network, and refuses to build one that takes them; the program sees nothing of the person's environment and has 15 minutes at most. Still, don't call it in a game whose files you haven't read and don't trust.

## A whole one

`models/baluster.blood`, then `orc make baluster --draft`:

```blood
/// A stone baluster, 0.72 m high: turned, with 12 flutes in its belly.
namespace models

@derive(Copy)
pub struct Baluster {}

/// Half of its outline from the foot up: (radius, height). It begins and ends at radius 0.
priv const SIDE: [(f32, f32); 14] = [(0.0, 0.0), (0.095, 0.0), (0.095, 0.05), (0.07, 0.07), (0.05, 0.10), (0.085, 0.20), (0.095, 0.28),
    (0.075, 0.40), (0.045, 0.52), (0.042, 0.60), (0.07, 0.64), (0.09, 0.66), (0.09, 0.72), (0.0, 0.72)]

impl carve.Shape for Baluster {
    fn room(f: Self) -> (carve.V3, carve.V3) { (carve.at3(-0.12, -0.02, -0.12), carve.at3(0.12, 0.74, 0.12)) }
    fn body(f: Self, p: carve.V3) -> f32 {
        let whole = carve.sdf_lathe(p, SIDE) - 0.003                        // 3 mm larger all round, so every edge is round
        let flute = carve.sdf_capsule(carve.ring(p, 12.0), carve.at3(0.108, 0.17, 0.0), carve.at3(0.094, 0.38, 0.0), 0.018)
        carve.sdf_smax_cubic(whole, -flute, 0.006)                          // cut out, with a soft edge
    }
    fn dist(f: Self, p: carve.V3) -> f32 {
        let grain = carve.Noise { seed: 5 }.perlin3(p.x * 90.0, p.y * 90.0, p.z * 90.0).value
        let worn = carve.Noise { seed: 6 }.perlin3(p.x * 14.0, p.y * 14.0, p.z * 14.0).value
        f.body(p) + 0.0008 * grain + 0.003 * carve.ramp(0.25, 0.6, worn)
    }
    fn paint(f: Self, at: carve.Place) -> carve.Paint {
        let patch = carve.Noise { seed: 7 }.perlin3(at.p.x * 6.0, at.p.y * 6.0, at.p.z * 6.0).value
        let stone = carve.blend(carve.V3.srgb(150u8, 141u8, 124u8), carve.V3.srgb(186u8, 176u8, 156u8), carve.ramp(-0.4, 0.4, patch))
        let dirt = carve.held((1.0 - at.open) * 1.2 + 0.5 * carve.ramp(0.12, 0.0, at.p.y), 0.0, 0.85)
        let rubbed = carve.held(at.edge * 0.5, 0.0, 0.4)
        let color = carve.blend(carve.blend(stone, carve.V3.srgb(62u8, 52u8, 42u8), dirt), carve.V3.srgb(206u8, 198u8, 180u8), rubbed)
        carve.Paint { color, rough: 0.82 - 0.2 * rubbed }
    }
}
```

The struct has the file's name in capitals: `Baluster` for `baluster.blood`, `RoofBeam` for `roof_beam.blood`. Metres, +y up, **front to -z** (only a figure looks to +z, see below), the origin where the game puts it, mostly the middle of its foot.

## What it has to say

| | |
|---|---|
| `room(f)` | The box that all of it lies in, a little larger: lowest corner, highest corner. A shape that reaches its side is an error |
| `body(f, p)` | Metres from `p` to the skin, below 0 inside. What the triangles show |
| `dist(f, p)` | The same with all that is finer than a centimetre: grain, cracks, chisel marks, folds. It becomes relief in the picture and costs no triangles. Without it, `body` |
| `paint(f, at)` | `carve.Paint { color, rough: 0.7, metal: 0.0 }`. `at.p` the place, `at.n` where its skin looks, `at.open` from 1 where all light comes in to 0 deep in a corner, `at.edge` above 0 on what stands out and below 0 in a groove |
| `grain(f)` | Metres between two looks at `body`. Without it, the longest side by 260. Take half of the thinnest part, or that part goes missing. At most 1000 looks along the longest side |
| `finer(f, p)` | 2.0 where the picture is to be twice as fine, as in a face. Without it 1.0 |
| `zone(f, p)` | A number for each part that lies close to another, such as an arm beside a body, so that they get pieces of picture of their own |

`body` may be wrong away from the skin, but never by more than twice too far. Squeezing or bending space, a large noise or a steep step does that: then multiply the whole by 0.6. Otherwise thin parts can go missing.

`carve.V3.srgb(150u8, 141u8, 124u8)` is a colour as one picks it; `color` itself is linear light. Brass, bronze and gold: `metal: 1.0` and `rough` from 0.3 where rubbed to 0.6.

## What there is to build with

All with `carve.` before them. `a`, `b` are places, `r` a radius, `k` how many metres soft. This table is all there is for a shape: `orc blood map` knows only the game's own packages and not `carve`.

| | |
|---|---|
| `at3(x, y, z)`, `a.add(b)`, `a.sub(b)`, `a.mul(2.0)`, `a.dot(b)`, `a.length()` | Places. A thing stands elsewhere when it gets `p.sub(at3(..))` |
| `sdf_sphere(p, r)`, `sdf_ellipsoid(p, half)`, `sdf_round_box(p, half, r)`, `sdf_torus(p, major, minor)` | With the middle at 0. `half` are half lengths, a box's with its round edges in them; a torus lies flat |
| `sdf_cylinder(p, a, b, r)`, `sdf_capsule(p, a, b, r)` | From `a` to `b`; a capsule has round ends beyond them |
| `sdf_lathe(p, SIDE)` | Turned about the upright axis, from half of its outline. Bases, vases, lamps, pillars, bells |
| `low(d, e)`, `high(d, e)`, `high(d, -e)` | Both; only where both are; `d` without `e`. With a sharp edge |
| `sdf_smin_cubic(d, e, k)`, `sdf_smax_cubic(d, e, k)`, `sdf_smax_cubic(d, -e, k)` | The same three, melted together over `k` metres |
| `d - 0.01`, `d + 0.01`, `sdf_onion(d, 0.01)` | A centimetre fatter and rounder; thinner; a hollow shell 2 cm thick |
| `turned(p, angle)`, `ring(p, 12.0)`, `sdf_repeat(p, at3(0.2, 0.0, 0.0))` | Turned about the upright axis, in radians; 12 in a ring, make the one at +x; without end every 0.2 m along x. Both halves alike: `at3(p.x.abs(), p.y, p.z)` |
| `Noise { seed: 3 }.perlin3(x, y, z).value` | From about -0.7 to 0.7. `p.x * 30.0` makes patches of about 3 cm |
| `layers(p.mul(4.0), 3u32, 4u32)` | Noise in 4 layers, from about -0.6 to 0.6, its largest patches 25 cm: stains, worn and weathered stone, clouds of colour. The 3 is its seed |
| `cells(p.mul(48.0), 3u32)` | How far to the nearest of many points strewn about 2 cm apart, 0 to about 1. `ramp(0.3, 0.1, ..)` of it makes pits and pebbles |
| `sdf_flakes(p.mul(8.0), 4u32, 0.3, 0.0)` | Broken stone: flat pieces at angles, about -0.5 to 0.5 in height; times 0.02 it breaks 1 cm deep |
| `ramp(from, to, x)`, `held(x, low, high)`, `mix(a, b, t)`, `blend(colour, colour, t)` | 0 to 1, softly; kept within; between two numbers; between two colours |

A lathe's outline is straight between two points: a bow that is seen from near wants six or more. Helpers of your own are `priv fn` beside it, constants `priv const NAME: TYPE = ..`. Every file in `models/` sees the others, so a stone that is painted once can be used by all of them. So each name can be there only once. Of the words with an `@` only `@derive` and `@inline` are allowed there, and `namespace` stands only in each file's first line, `namespace models`; both also go for comments.

## How to work

1. **The outline first.** Only `body`, one colour, `--draft`. Look at the black outlines at the foot of the sheet: does one know the thing from them alone?
2. **Then the middle sizes:** rims, panels, folds, a broken corner. What is larger than a centimetre belongs to `body`, everything finer to `dist`.
3. **Then the skin.** The list of a good surface is in [looks.md](looks.md), part 2: large patches, dirt where `at.open` is low, bare edges where `at.edge` is high, streaks, roughness that changes.
4. **Whole:** `orc make NAME --triangles 6000`, then draw it in the game and look at it there, beside the others and in the game's light.
5. A line in `CREDITS.md` for the new file, and `.model("NAME.glb")` in `about`.

How many triangles: 1,000 for a thing in the hand, 3,000 for a lamp or an urn, 9,000 for a pillar one stands before, 12,000 to 25,000 for a figure or a carved wall. Pictures of 1024 weigh about 0.4 to 0.9 MB, most of it the relief: grain and noise in `dist` finer than two points of the picture cost weight and don't show. What stands there often is one model drawn often: three pillars, one of them broken, turned and stretched a little, make a hall of fourteen.

Messages and what they mean:
- *its body reaches the side +x of its room*: make the room larger there.
- *there is nothing*: `body` is nowhere below 0, or thinner than its grain.
- *its surface falls into .. pieces*: too many crumbs, holes or loose bits for its picture. Bring them from `body` into `dist`, or take a larger `--size`.
- *orc make didn't make it*: `assets/NAME.glb` is from elsewhere, and `orc make` writes only over its own. Give the shape another name.
- *open edges*: `body` says far more than the true distance; multiply it by 0.6.

**A relief on a flat wall** is the shortest way to a carved panel: a function `out(x, y)` that says how many metres the stone stands out there, and `carve.high((p.z - out(p.x, p.y)) * 0.6, -0.1 - p.z)` with the sides cut off by `high`. Nobody sees its back: `finer` 0.06 there leaves the picture to its front.

**Pieces that stand side by side,** such as walls and floors: give every one the same depth at its rim, and no joint of its stones closer to the rim than 5 cm, or two joints meet and make a dark band. Let every noise fade out there, `* carve.ramp(0.0, 0.05, edge)` with `edge` the distance to the rim. Draw them in two or three tints, `color` on the thing, and turned where they can be, so that nobody sees the repeat.

## A figure

A shape with joints becomes a figure that the kit poses: one skin over a skeleton, all in one file. That is for guards in armour and beings of stone or metal; a bare face, skin and fur come out as a doll's, as [looks.md](looks.md) says in part 2.

```blood part
    fn names(f: Self) -> str { "hips chest arm.L" }
    fn bones(f: Self) -> Vec<carve.Bone> { [
        carve.Bone { up: -1, at: (0.0, 0.9, 0.0), a: (0.0, 0.8, 0.0), b: (0.0, 1.0, 0.0), r: 0.18 },
        carve.Bone { up: 0, at: (0.0, 1.1, 0.0), a: (0.0, 1.1, 0.0), b: (0.0, 1.45, 0.0), r: 0.20 },
        carve.Bone { up: 1, at: (0.2, 1.4, 0.0), a: (0.25, 1.4, 0.0), b: (0.7, 1.4, 0.0), r: 0.07 },
    ] }
```

`up` is the number of the joint it hangs on, `at` its turning point, and the stick from `a` to `b` with the radius `r` is the part of the body that goes with it. **A figure looks to +z**, as files of figures do, and so its left is at +x. Carve it standing as it stands most of the time, with the arms a little away from the body, and give arms and legs a `zone` of their own.

How it moves stands in the same file. `clips` names the movements and says how long each takes, and `pose` says where a joint is at a moment of one, with `t` from 0 at its begin to 1 at its end. `turn` is degrees from how it was carved, about the joint's own x, y and z: x leans it ahead, y turns it to its left, z tips it to its right. `by` is metres from its place, mostly only for the hips. What `pose` says nothing of stays as it was carved.

```blood moves
    fn clips(f: Self) -> Vec<carve.Clip> { [carve.Clip { name: "Idle", seconds: 3.0 }, carve.Clip { name: "Wave", seconds: 1.2 }] }
    fn pose(f: Self, clip: str, joint: str, t: f32) -> carve.Pose {
        let wave = (t * 6.2831855).sin()
        if clip == "Idle" {
            if joint == "chest" { return carve.Pose { turn: carve.at3(1.5 * wave, 0.0, 0.0) } }
            if joint == "hips" { return carve.Pose { by: carve.at3(0.0, 0.004 * wave, 0.0) } }
        }
        if clip == "Wave" && joint == "arm.L" { return carve.Pose { turn: carve.at3(0.0, 0.0, 60.0 + 20.0 * wave) } }
        carve.Pose {}
    }
```

`orc make` tells for each clip which joints it moves. If one is missing there, its name is written differently in `pose` than in `names`.

A clip that goes round and round has to end as it began. `orc make` draws a second sheet with every clip at 12 moments: look at the feet. In the game it is an actor, see `kit/README.md`, "Figures".
