# kit: what games are made of

**What can't be guessed:**
- **Metres**, seconds, radians. `kit.degrees(30.0)` turns degrees into radians. These take degrees: the lens of `kit.camera(from, to, 50.0)`, `Follow.lens`, `FirstPerson.lens` and `ShotKey.lens`. The field `Camera.lens` itself is in radians.
- **Up is +y, ahead is -z, right is +x.** Yaw 0 looks ahead, and a positive yaw turns to the left.
- **Triangles run against the clock** seen from their front. The back isn't drawn.
- **A step is 1/60 s, always** (`kit.STEP`). A game never sees a clock. Chance comes from `kit.dice(seed, "name")`. So the same seed and the same keys give the same game.
- Sizes are whole sizes: `kit.block(middle, size)`. Only a radius is a half.
- Blood has no `+` for structs: `a.plus(b)`, `a.minus(b)`, `a.times(2.0)`.

Everything in `kit` is plain numbers: no graphics, files or network (`caps: []`). `engine/plain` turns a `kit.Picture` into the portable drawing command stream and WGSL shaders; games don't call it, and neither `kit` nor `engine/plain` is tied to the browser.

| File | What | In short |
|---|---|---|
| `vec.blood` | Places, directions, turns, soft step | `kit.vec3(0.0, 1.0, -5.0)`, `a.snapped(step)`, `kit.snap_yaw(yaw, kit.degrees(90.0))`, `a.bounce_off(normal, bounce)`, `kit.way_of(yaw, tilt)`, `kit.turn_about(axis, angle)`, `kit.soft(0.0, 1.0, x)`. To stand a post square to a slope, `post.turn = kit.turn_from_to(kit.UP, normal)`. It takes the short way, chooses a fixed axis for opposite directions and gives no turn if either has no direction. To build on a floor: the place from the mouse, `snapped`, `snap_yaw` in quarters, then `Solid.touches` whether there is room. |
| `turn_to_eye.blood` | The turn that shows a thing's front to the camera | `kit.turn_to_eye(at, p.camera)` for a tree, `kit.turn_to_eye(at, p.camera, false)` for a name plate seen from above. Only for drawing. For a flat thing, `casts: false`. |
| `solid.blood`, `apart.blood` | Ball, block, cylinder and capsule, turned any way, and ramps; touching, distance, rays, and balls that fly | `coin.touches(hero.body())`, `kit.ray(eye, way).first(level, 50.0)`, `ray.first_where(level, 50.0, { (k, s) => s.surface.tag != 2 })`, `ray.all(level, 80.0)`, `ray.all_spans(level, 80.0)`, `ray.at_height(0.0)`, `ray.at_plane(point, normal)`, `kit.ray(shot, way).first_ball(0.1, level, 0.5)`, `ray.all_balls(0.1, level, 0.5)` |
| `pose.blood` | Place and turn of a group, with no size | `kit.pose(at, turn)`, `here.point(local)`, `here.unpoint(world)`, `here.child(part)`, `a.mix(b, k)`. Write the parts once around their own middle and put the group wherever you want. |
| `solid.blood`, `apart.blood` | Ball, block, cylinder and capsule, turned any way, and ramps; touching, distance, rays, and balls that fly | `coin.touches(hero.body())`, `kit.ray(eye, way).first(level, 50.0)`, `ray.all(level, 80.0)`, `ray.all_spans(level, 80.0)`, `ray.at_height(0.0)`, `ray.at_plane(point, normal)`, `kit.ray(shot, way).first_ball(0.1, level, 0.5)`, `ray.all_balls(0.1, level, 0.5)` |
| `overlaps.blood` | All solids that a ball touches, and how far | `for o in kit.overlaps(bomb.at, 5.0, g.crates) { let much = 1.0 - (o.far / 5.0).clamp(0.0, 1.0) ; g.hurt(o.which, much * 80.0) }`. One pass through the list, for a bang or a few magnets. Walls don't shield: cast a `kit.ray` to `o.at`. |
| `dungeon.blood` | Connected rooms, doors, corridors and spawn points from a seed | `let d = kit.dungeon(seed, kit.Plan {})`, `d.solids()`, `d.rooms[d.start].middle` |
| `tile_fit.blood` | Which piece of a path fits its neighbours | `kit.tile_fit(ahead, right, back, left)`, `kit.TileForm`, `kit.TileFit`. Six models, one line. |
| `tiles.blood` | A floor plan of squares the game can change | `kit.tiles(corner, cols, rows, size)`, `plan.cell_at(at)`, `plan.middle(col, row)`, `plan.get`, `plan.set` |
| `prop.blood` | Loose objects and wind | `kit.Prop`, `kit.prop(at, radius)`, `crate.hold_toward(target, 14.0, 0.82)`, `crate.launch(velocity)`, `crate.wake()`, `crate.step(level)`, `crate.step_on(level, hills)`, `kit.PropHit`, `crate.topple(base, toward)`, `crate.seen_at(between)`, `crate.seen_turn(between)`, `kit.Vortex`, `wind.accel(at)` |
| `door.blood` | Hinged doors and drawers | `kit.HingeDoor`, `kit.hinge_door(hinge, wide, high, thick, yaw)`, `door.bolted()`, `door.sensed(name, USE, has_key)`, `door.use_by(feet, has_key)`, `door.step_by([hero])`, `door.save`, `door.load`, `door.toggle`, `door.unlock`, `door.force_open`, `door.step`, `door.solid`, `door.latch_at`, `door.is_open`, `kit.pull_door(door, angle, kg)`, `kit.pull_drawer(shut, travel, kg)`, `kit.Handle`, `handle.pull`, `handle.drop`, `handle.step`, `handle.open`, `handle.solid` |
| `collider.blood` | Static triangles and editable heightfields | `kit.mesh_collider(mesh, stone)`, `cave.ray(r, most)`, `cave.first_ball(r, radius, most)` |
| `harm.blood` | What has happened to a thing: burnt, wet, frozen | `harm: kit.Harm { burnt: 0.6, embers: 1.0 }` on a `kit.Thing`, see "Looks" |
| `zone.blood` | Places that notice who comes and goes | `finish.look(0, hero.body()) == .Entered` |
| `outline.blood` | Whether a point lies inside a shape with corners | `kit.in_outline((g.hero.at.x, g.hero.at.z), SWAMP)`. A swamp, or which country on a map. |
| `focus.blood` | Which thing the key means: looked at, in reach, nothing in between | `kit.Focus`, `kit.focus()`, `kit.focus_within(13.0)`, `kit.focus_outside()`, `g.focus.look(g.things(), g.hero.at, g.eyes.ray(), g.level)`, `g.focus.deed(i)`, `g.focus.on()`, `meant.words(24)`, `s.all(g.things(), g.focus)` |
| `spread.blood` | Fire and electricity | `kit.SpreadField`, `kit.spread()`, `kit.NodeKind`, `kit.SpreadNode`, `field.add`, `field.ignite`, `field.extinguish`, `field.charge`, `field.remove`, `field.step`, `field.get`, `field.burning_at`, `field.shocked_at`, `field.all` |
| `sense.blood` | Sight, hearing and memory of the last known place | `eyes.sees(at, yaw, kit.prey(hero.at), level)`, `noise.reaches(at, level)`, `memory.level()` |
| `senses.blood` | What things say of themselves to `orc sense`: name, state, what one can do | `kit.Senses`, `kit.Sensed`, `kit.sensed("cellar door", at, high)`, `.is_now("closed")`, `.can("open", USE, 1.5)` |
| `walk.blood` | Walking and jumping with forgiveness, riding on what moves | `hero.step(want, i.pressed(JUMP), i.holds(JUMP), level)` |
| `stance.blood` | Crouch, crawl and squeeze through gaps | `kit.Posture`, `kit.Stance`, `kit.stance()`, `stance.fits`, `stance.fits_on`, `stance.step`, `stance.step_on`, `stance.eye_high()` |
| `boat.blood` | Boats and rafts that float, drive, drift and slide along rocks | `kit.Boat`, `kit.boat(at, yaw, radius)`, `raft.length = 4.0`, `raft.step(throttle, steer, water_level, current, rocks)`, `raft.step_on(throttle, steer, water_level, current, rocks, hills)`, `raft.seen_at(p.between)`, `raft.seen_turn(p.between)` |
| `vehicle.blood` | Driving on roads and hills | `kit.Vehicle`, `kit.VehicleHit`, `kit.vehicle(at, size)`, `car.step`, `car.step_on`, `car.body()`, `car.wheels()`, `car.seen_at`, `car.seen_turn` |
| `mount.blood` | A gun on a stand, or the upper body of a walking machine: aim within an arc, turn only so fast, kick | `kit.Mount`, `kit.mount(at, base_yaw, yaw_limit, min_tilt, max_tilt)`, `gun.step(i.now.look_x, i.now.look_y)`, `gun.aim_ray(0.9)`, `gun.kick(0.025, 0.008)`, `gun.follow_base(hips, legs_yaw)`, `gun.step_to(hero.at)`, `gun.world_yaw()`, `gun.seen_at(p.between)`, `gun.seen_turn(p.between)`, `gun.seen_camera(eye, 60.0, p.between)` |
| `ways.blood` | One way round walls and up stairs for a whole crowd | `g.ways.lead_to(goal)`, `g.ways.from(at)`, `kit.apart_all(radius, places)` |
| `herd.blood` | A crowd that gathers round a goal and comes to rest there | `let go = g.herd.step(g.ways, places)`, `g.herd.looks(k)`, `g.herd.arrived(k)` |
| `patrol.blood` | A guard that walks a list of stops and waits at each | `kit.patrol([gate, well], 60)`, `g.round.goal()`, `g.round.step(there)`, `g.ways.lead_to(goal)`, `g.ways.far(at).is_none()` then `g.round.skip()`, `g.round.resume(from)` |
| `wall_jump.blood` | Jump again after landing or from another wall that faces a different way. Only solids count, not mesh colliders or heightfields. | Keep `let jump = kit.wall_jump()` and call `jump.step(mut hero, i.pressed(JUMP), level)` after `hero.step` |
| `flight.blood` | Bursts in the air, a jet with fuel, a parachute, a wingsuit and a drone | `kit.BoostPack`, `kit.boost_pack(2)`, `boost.step(mut hero, i.pressed(JUMP), want)`, `boost.charges`, `kit.Jetpack`, `kit.jetpack(3.5)`, `pack.step(mut hero, i.holds(BOOST), want)`, `pack.thrusting`, `pack.fuel.share()`, `kit.Glider`, `kit.parachute()`, `kit.wingsuit()`, `wings.step(mut hero, steer, pull, wind, level)`, `wings.step_on`, `wings.seen_turn(between)`, `kit.Drone`, `kit.drone(at)`, `eye.step(right, ahead, rise, look_x, look_y, level)`, `eye.step_on`, `eye.camera(between, 60.0)`, `eye.out_of_range` |
| `heap.blood` | Boxes that fall, tip, slide, stack and come to rest | `let h = kit.heap(300)`, `h.add(at, kit.Turn {}, size, 600.0)`, `h.free([crate])`, `h.step()`, `h.pose(crate, p.between)` |
| `wreck.blood` | Things that crack and break where they are struck: clay, glass, stone, wood | `let w = kit.wreck(200)`, `let vases = w.kind(vase_bits(), .File(0))`, `w.stand(vases, at, kit.Turn {}, .Floor)`, `w.strike(at, way, 40.0)`, `w.step()`, `w.news`, `p.wreck(w)`; pieces from `orc crack` |
| `ledge.blood` | Grab, shimmy, jump, climb and vault. Only solids count. Mesh colliders and heightfields have no rims here. | `kit.LedgeMode`, `kit.Ledge`, `kit.ledge()`, `ledge.active()`, `ledge.try_grab`, `ledge.step` |
| `fluid.blood` | Water, mud and streams as the rules see them | `kit.Fluid`, `kit.water_plane(0.0, current)`, `kit.water_pool(basin, surface_y)`, `kit.swamp_pool(pit, surface_y, 3.0)`, `kit.fluid_at(fluids, at)` |
| `swim.blood` | Wade, swim, dive, climb out, sink in a bog | `kit.Swim`, `kit.swim()`, `swim.step(mut hero, want, rise, fluids, level)`, `swim.step_on(mut hero, want, rise, fluids, level, hills)`, `swim.pace()`, `swim.leap(mut hero, 0.6)` |
| `impact.blood` | A hit that is felt: all stands still for a moment, and the camera shakes | `g.hit.lands(1.0)`, `let .Some(i) = g.hit.step(i) else { return }` |
| `slowmo.blood` | Slow motion that keeps the same step | `kit.slowmo(0.25, 12)`, `g.slow.step(i, want)`, `g.slow.between(p.between)`, `g.slow.time(p.between)` |
| `camera.blood` | A camera that stands, one beside a panel, and one that follows | `kit.camera_beside(from, to, 50.0, 0.5)`, `kit.follow(hero.at, level)`, `eye.step(hero.at, i.now.look_x, i.now.look_y, level)` |
| `shoulder_camera.blood` | A camera with weight over the shoulder: late, breathing, kicked by heavy blows | `kit.ShoulderCamera`, `kit.shoulder_camera(hero.at, level)`, `eye.side = -0.6`, `eye.heavy = 0.8`, `eye.step(hero.at, i.now.look_x, i.now.look_y, level)`, `eye.struck(giant.at, 1.0)`, `eye.jump_to(feet, level)`, `eye.seen(p.between, p.calm)` |
| `dead_zone.blood` | A box in which its target moves without being followed | `kit.dead_zone(hero.at, 2.0, 1.5)`, `g.calm.step(hero.at, kit.RIGHT, kit.UP, [])`, `eye.step(g.calm.step(..), look_x, look_y, level)` |
| `inspect.blood` | Turn a thing in the hand and look closer | `kit.Inspect`, `kit.inspect(weight, flat)`, `view.step(i.now, held, home)`, `view.seen(p.between, p.calm)` |
| `first_person.blood` | `kit.FirstPerson` with smooth steps, head bob and hands | `kit.first_person(hero, level)`, `eye.step(hero, i.now.look_x, i.now.look_y, level)`, `eye.ray()` for aiming |
| `cloth.blood` | Ropes, sheets and swings | `kit.Rope`, `kit.loose_rope(from, to, links)`, `r.carry(by)`, `r.pin`, `r.unpin`, `r.impulse`, `r.step`, `r.points()`, `r.sample(t)`, `kit.tether_constrain(anchor, length, at, speed)`, `kit.Cloth`, `kit.cloth(origin, right, down, cols, rows)`, `c.carry(by)`, `c.pin`, `c.unpin`, `c.pin_top()`, `c.pin_left()`, `c.step`, `c.to_mesh()` |
| `trail.blood` | Footprints and wheel tracks | `kit.Trail`, `kit.trail(64, 720)`, `tracks.coat(tag, steps)`, `tracks.stamp(at, way, tag, left)`, `tracks.step()`, `tracks.marks()`, `tracks.seen_by(eyes, at, yaw, level)` |
| `spacing.blood` | Places at even distances along the way | `kit.spacing(0.5)`, `g.dust.step(g.cart.at)`, `g.dust.jump_to(at)`. Shortening `every` keeps the distance left over without repeating marks. |
| `mesh.blood` | Box, ball, cylinder, plane, and own shapes, as triangles | `m.quad(a, b, c, d)` |
| `leaves.blood` | Hedges, bushes, treetops, ivy and grass out of real leaves | `kit.leaves_on(body, kit.Leaf { long: 0.2, many: 60.0 }, 7)` |
| `season.blood` | Leaves that come down from trees, and those that lie under them | `p.leaves_fall(..)`, `p.leaves_lie(..)`, `kit.falling(g.season)` |
| `wind.blood` | Wind in gusts, for plants and for their sound | `p.wind = kit.Wind { strong: 0.6 }`, `p.wind.at(ears, p.time)` |
| `clouds.blood` | Shadows of clouds that drift over the land | `p.cloud_shade = .Some(kit.CloudShade { much: 0.5 })` |
| `painted.blood` | A painted sky that the game brings | `kit.about("Meadow").sky("evening.jpg")`, `p.painted.yaw = kit.yaw_of(p.sun)` |
| `shots.blood` | Cuts, glides, looking around and chasing a moving target | `kit.shots()`, `director.play([kit.shot_cut(..), kit.shot_home(..)])`, `director.step_looking(cam, anchor, look_x, look_y)`, `director.chase(name, eye, target, lens, land_steps)`, `director.skip(20)`, `director.seen(cam, p.between, p.calm)` |
| `drag.blood` | Pull a body over floors and steps | `kit.Drag`, `kit.drag(at, tether, radius)`, `drag.step(carrier, solids)`, `drag.step_on(carrier, solids, hills)`, `drag.seen_at(between)` |
| `picture.blood` | What one picture shows | `p.sharp_at = 0.46`, `p.solid(level[0], kit.rgb(0x6F9A57))`, `p.label(at, 3.0, gold, "Chest")`, `p.debug_solid(s)`, `p.debug_ray(shot, 40.0, hit)`. For a lamp on a ship, `ship.point(socket)` stretches the local point by the ship's size, turns it and adds the ship's place. On a held thing the result is relative to the joint. |
| `arrow_to.blood` | An arrow at the edge towards a place that isn't in the picture | `p.arrow_to(kit.ArrowTo { at: lighthouse })`. Nothing shows while the place itself is in the picture. Behind the camera it still points the right way. |
| `panel3d.blood` | Buttons on a sign | `kit.Panel3d`, `kit.PanelHit`, `kit.PanelButton`, `kit.panel3d(at, turn, wide, high)`, `panel.button`, `panel.set_label`, `panel.set_enabled`, `panel.hit`, `panel.step`, `panel.draw` |
| `reach.blood` | Hold a joint on another figure | `actor.reach_to(root, tip, id, joint, offset)`, `actor.bend(root, way)`, `actor.stop_reach(root)`, `kit.pair(at, way, contact, release)` |
| `actor.blood` | A figure with a skeleton, a person or a fox: what it does in every step | `g.fox.play("Walk")`, `g.fox.step(at, way)`, `p.actor(g.fox)` |
| `daylight.blood` | Sun, moon, sky, horizon and shade by hour of the day | `p.daylight(g.hour, kit.Day {})`, `kit.daylight(hour, shape)` |
| `weather.blood` | Rain, snow, wind and storms | `kit.WeatherKind`, `kit.Weather`, `kit.weather(seed)`, `sky.set(kind, steps)`, `sky.step()`, `sky.apply(mut p, focus)` |
| `words.blood` | Text, boxes, bars, key tags, icons, images and pointer hit-testing fixed to corners, never to pixels; `width(size, text)` for a box that fits its words, `fit(size, max_wide, text)` to shorten a name | `p.words.text(.TopLeft, 3.0, 3.0, 5.0, white, "Coins 2")`, `p.words.key(.BottomLeft, 3.0, 3.0, 3.5, "Q")`, `p.words.image(.TopLeft, 3.0, 3.0, 9.0, 9.0, "ui/badge.webp", 1.0)`, `p.words.fit(4.0, 40.0, name)`, `kit.over(i.now, x, y, 11.4, 11.4)`, `p.words.tap(.Bottom, 0.0, 6.0, 40.0, 10.0, ASK, "Ask")` for a button, `p.words.field(..)` for a line to type into |
| `phrases.blood` | A game's texts in several languages | `kit.phrases("en", [kit.Phrase { key: "menu.play", lang: "en", text: "Play" }])`, `t.say("menu.play")`, `t.speak("es")`, `t.langs()`, `t.find`, `t.wrong()`, `t.lang()` |
| `layout.blood` | Boxes of one size in rows, for the picture and the mouse alike | `kit.Layout`, `kit.Cell`, `shop.cell(k)`, `shop.size()`, `shop.over(i.now)` |
| `hint.blood` | When to show a hint for what the player rests on | `kit.hint()`, `g.hint.step(over)`, `g.hint.hide()`, and when `g.hint.shown() is .Some(k)`, `p.words.text(.Bottom, 0.0, 6.0, 3.5, white, text)`. Draw the words away from the thing, not over it. |
| `radar.blood` | Map and hit directions | `kit.Radar`, `radar.project(target, true)`, `kit.damage_angle(at, yaw, source)`, `kit.damage_offset(at, yaw, source, radius)` |
| `recipe.blood` | Sounds of your own out of numbers: a motor, a pan, a string | `.recipe("stone", kit.once(0.1).strike(kit.Strike { of: .Stone, hz: 900.0 }))` |
| `tempo.blood` | Notes in time, for your own music | `if g.tempo.step() is .Some(t) { .. }` |
| `sound.blood`, `tone.blood` | Play a sound once or hold a loop. Release it by leaving it out for a step, even while the sound device sleeps. | `s.play(.Hit, kit.How {})`, `s.hold(.Engine, kit.How { pitch: 1.2, loud: kit.decibels(-12.0) })` |
| `knock.blood` | Sound from a collision | `kit.Knocks.new()`, `knocks.step()`, `knocks.hit(who, at, speed, kg)`, `s.play(.Hit, kit.How { who: .Some(who), ..how })` |
| `mix_scene.blood` | Fade the four mix channels together | `kit.mix_fade(CALM)`, `g.mix.go(FIGHT, 45)`, `g.mix.step(mut s)` |
| `heard.blood` | Sound through a wall or a partly open door | `kit.heard(ear, at, walls, open).from(kit.How { loud: 0.6 })` |
| `color.blood`, `dice.blood` | Colours, chance with a name | `kit.rgb(0xFFC928)`, `kit.hsv(0.0, 1.0, 1.0)`, `c.hsv()`, `c.shifted(0.5)`. A coat: `let coat = kit.rgb(0xC03028)`, `coat.shifted(0.5)` another team, `coat.shifted(0.0, 0.6)` tired. `kit.dice(seed, "stones")`, `kit.pick(mut g.loot, [70, 28, 2])`, `kit.pick(mut g.words, [1, 1, 1, 1, 1, 1], g.said)`. Each use wants a `dice` with a name of its own. |
| `color.blood`, `dice.blood` | Colours, chance with a name | `kit.rgb(0xFFC928)`, `kit.dice(seed, "stones")`, `kit.pick(mut g.loot, [70, 28, 2])`, `kit.pick(mut g.words, [1, 1, 1, 1, 1, 1], g.said)`. Each use wants a `dice` with a name of its own. |
| `gradient.blood` | A colour that changes in several stages | `kit.gradient([kit.ColorStop { at: 0.0, color: kit.rgb(0xFFF6D0) }, kit.ColorStop { at: 1.0, color: kit.rgb(0x401008).faded(0.0) }])`, `g.fire.at(age)` |
| `breath.blood` | Sprint until out of breath, then recover | `kit.breath(10.0)`, `breath.step(wants_to_run)`, `breath.share()` |
| `rail.blood` | Ladders, ropes and wires | `kit.Rail`, `kit.RailKind`, `kit.RailRider`, `kit.ladder`, `kit.rope`, `kit.rappel`, `kit.traverse_rail`, `kit.zipline`, `kit.rail_rider()`, `rider.grab_nearest`, `rider.active()`, `rider.rail_index()`, `rider.step`, `rider.release()` |
| `route.blood` | A line of points, in metres, at an even speed | `kit.route([a, b, c], true)`, `g.round.long()`, `g.round.at(g.far)`. A platform people stand on moves its solid in `step`. |
| `status.blood` | Timed effects | `kit.Statuses`, `kit.statuses()`, `fx.apply(kit.Effect { tag: 1, left: 60 })`, `fx.step()`, `fx.save("fx", mut s)`, `fx.load("fx", saved, 16, 600, 5.0)` |
| `skills.blood` | Skill and perk trees | `kit.SkillTree`, `kit.skill_tree(nodes)`, `tree.grant`, `tree.unlock`, `tree.rank`, `tree.refund`, `tree.reset_all`, `tree.save("tree", mut s)`, `tree.load("tree", saved, 99)` |
| `effects.blood` | Sparks, smoke, dust, trails | `p.burst(g.seed, "coin", at, age, kit.Burst {})` |
| `homing.blood` | Target lock and guided flight | `kit.LockOn`, `kit.lock_on(cone, range, seconds)`, `lock.step(aim, targets, level)`, `lock.clear()`, `kit.Missile`, `kit.missile(at, way, speed, rate, id)`, `shot.step(goal, level, radius)`, `shot.seen_at(t)`, `shot.seen_turn(t)` |
| `ballistics.blood` | Flight and zoom | `kit.Projectile`, `kit.projectile(at, velocity, radius)`, `shot.step`, `shot.step_on`, `shot.seen`, `kit.Scope`, `kit.scope(hip_lens, zoom_lens)`, `sight.step` |
| `game.blood` | What a game is: the trait `kit.Game` | see below |
| `look_feel.blood` | How a player wants looking around to feel | `let i = i.felt(g.feel)` once at the top of `step`. `s.number("look.across", g.feel.across)`, `s.number("look.up", g.feel.up)`, `s.flag("look.flip_across", g.feel.flip_across)`, `s.flag("look.flip_up", g.feel.flip_up)`; read `saved.number("look.across", 0.1, 10.0) ?? 1.0`. |
| `press.blood` | Tell a tap from a hold or a pull | `kit.press()`, `g.press.step(i, USE, i.now.look_x, paused)` gives `kit.PressEvent` values in order |
| `key_repeat.blood` | Hold a key to go on through a list | `kit.key_repeat()`, `let across = g.side.step(i.axis(LEFT, RIGHT).to_i32())` then `g.bag.step_cursor(6, across, 0)`. One `KeyRepeat` for across and one for down. |
| `latch.blood` | Hold a key or tap it | `kit.latch(false)`, `g.aim.step(i, AIM)`, `g.aim.is_on()`, `g.aim.clear()`, `g.aim.toggle` |
| `prompt.blood` | Ordered action sequences and timed press or mash-or-hold prompts | `kit.combo([UP, DOWN], 30)`, `kit.press_prompt(USE, 90, false)`, `kit.struggle(USE, 180, 0.14, 0.25, true)`, `combo.step(i)`, `grab.step(i)`, `grab.time_left()` |
| `together.blood` | Two actions at once as one command | `kit.together([BLOCK, STRIKE])`, `if throw.pressed(i) { g.throw_now() } else if i.pressed(BLOCK) { g.block() }` |
| `ease.blood` | Easing curves and shortest-arc turn interpolation | `kit.Ease.Out.at(t)`, `a.mix(b, kit.Ease.Smooth.at(t))`, `t0.mix(t1, k)` |
| `cues.blood` | Step-counted sequences of timed marks | `kit.cues(120, items)`, `seq.step()`, `seq.progress("pan", p.between)` |
| `tween.blood` | A number from 0 to 1 in so many steps, and back | `kit.tween(60, .Smooth)`, `g.lift.step()`, `from.mix(to, g.lift.at(p.between))` |
| `damp.blood` | A number that comes after another one, softly and without swinging past | `kit.damp(0.0)`, `g.needle.step(want, 0.3)`. A yaw: `d.step(d.value + kit.turn_between(d.value, want), 0.3)` |
| `track.blood` | A value along a few points in time | `kit.track([kit.TrackKey { at: 0, value: 0.2 }, kit.TrackKey { at: 60, value: 1.0 }])`, `g.lamp.at(g.steps.to_f32() + p.between)`. `Track` for a value with several points, `Cues` for things that happen, `Ease.span` for one way. |
| `timer.blood` | Count down, pause and repeat | `kit.timer(kit.steps_of(3.0))`, `t.step()`, `t.restart()`, `t.stop()`, `t.running()`, `t.part()`. One number: a door, a fuse, a shot. `Statuses` for effects on somebody, `Cues` for a scene. |
| `frames.blood` | How long each of some pictures stays | `kit.frames([90, 3, 5])`, `EYES[g.blink.at(g.steps)]`, `f.long()`. Draw every picture once at the start, under a box that covers it, so that none is missing when its turn comes. All of a row have to have the same size. |
| `lock.blood` | Interactive keypad, rotary dial, and lockpicking widgets | `kit.keypad("0451")`, `kit.dial_lock(40, [8, 32, 4])`, `kit.pin_lock(seed, "safe", 0.5, 3)` |
| `talk.blood` | People who talk: a written line for each answer, which a voice may say in other words | `kit.talk("baker")`, `g.baker.ask("bread", "Any bread left?", "One loaf.")`, `g.baker.step()`, `g.baker.says()`; to go up to them and leave: `g.baker.sensed(name, at, USE)`, `g.baker.meet()`, `g.baker.end()`, `g.baker.is_open()`, `g.baker.speaking()` |
| `captions.blood` | Short lines for what one would hear | `kit.captions(5)`, `g.heard.show(kit.Caption { tag, text, left })`, `g.heard.step()`, `g.heard.lines()` |
| `save.blood` | What is there again at the next visit | `s.count("level", 3)`, `s.count("level", 1, 9) ?? 1` |
| `checkpoints.blood` | Several places to begin again, kept in the save | `kit.checkpoints(8)`, `g.fires.reach(1, kit.Checkpoint { at, yaw, stage: 2 })`, `g.fires.last()`, `g.fires.save("fires", mut s)`, `g.fires.load("fires", saved, 200.0, 9)` |
| `slots.blood` | Place things where they fit | `kit.Slots.new()`, `kit.Slot`, `kit.SlotFit`, `slots.stock`, `slots.take`, `slots.nearest`, `slots.put`, `slots.home`, `slots.save`, `slots.load` |
| `pack_grid.blood` | Rotating items in a bag | `kit.PackGrid`, `kit.pack_grid(cols, rows)`, `item.width()`, `item.height()`, `bag.fits`, `bag.place`, `bag.auto_place`, `bag.move_item`, `bag.remove`, `bag.at`, `bag.get`, `bag.items`, `bag.free_cells`, `bag.save`, `bag.load` |
| `inventory.blood` | Stacked items in a row of slots | `kit.Inventory`, `kit.inventory(12)`, `bag.add`, `bag.take`, `bag.take_at`, `bag.move_slot`, `bag.step_cursor`, `bag.select`, `bag.slot`, `bag.total`, `bag.has`, `bag.save`, `bag.load` |
| `pool.blood` | Places for things that come and go, without mixing up old and new | `kit.pool(16)`, `g.slots.take()`, `g.slots.has(id)`, `g.wolves[id.place]`. A rocket keeps `id`; after that wolf is gone, `has` is false, also when a new one has the same place. |
| `states.blood` | When a figure goes from one state to the next | `kit.States`, `kit.states(start, rules)`, `kit.StateRule`, `mind.step(signals)`, `mind.put(state)` |
| `menu.blood` | A list cursor for keys or a pad | `kit.Menu`, `kit.menu(cols, enabled)`, `kit.MenuKeys`, `kit.MenuPick`, `m.step`, `m.select`, `m.selected()` |
| `slider.blood` | A value from 0 to 1 in whole steps. For dragging, use `.mouse(.Point).even()` in landscape with `.Middle`, `.Top` or `.Bottom`. | `kit.slider(10, 5)`, `g.music.move_by(by)`, `g.music.drag(i.now, i.holds(CLICK), .Middle, 0.0, 10.0, 50.0, 5.0)`, `p.words.bar(..., g.music.share(), ...)` |
| `check.blood` | Stops numbers that are infinite or none at all | nothing to call |

A wall that is built and taken away with a key:

```blood
if i.pressed(USE) && g.floor.cell_at(g.hero.at) is .Some((c, r)) {
    let now = if g.floor.get(c, r) == .Some(WALL) { 0u32 } else { WALL }
    if g.floor.set(c, r, now) {
        let at = g.floor.middle(c, r)
        if now == WALL {
            let wall = kit.block(at.plus(kit.vec3(0.0, 1.0, 0.0)), kit.vec3(g.floor.size, 2.0, g.floor.size))
            g.level[g.slot] = wall
            let _ = g.ways.replace_solid(g.slot, wall)
        } else {
            let _ = g.ways.remove_solid(g.slot)
        }
    }
}
```

A floor of pieces from the mouse. `snapped` pulls each to the grid; `snap_yaw` turns it in quarters; `Solid.touches` says whether there is room. An exact half step goes to the higher number.

```blood
if i.pressed(USE) && g.eye.seen(0.0).ray_through(i.now.point_x, i.now.point_y, 1.0).at_height(0.0) is .Some(ground) {
    let here = ground.snapped(kit.vec3(2.0, 0.0, 2.0))
    let yaw = kit.snap_yaw(g.eye.yaw, kit.degrees(90.0))
    let piece = kit.block(here.plus(kit.vec3(0.0, 0.1, 0.0)), kit.vec3(2.0, 0.2, 2.0)).facing(yaw)
    let room = true
    for s in g.level { if piece.touches(s) { room = false } }
    if room { g.level.push(piece) }
}
```

Each file begins with a short example.

A path of squares uses six pieces. `kit.tile_fit` says which piece and how far to turn it, from whether the four neighbours belong to the same net. Ahead is -z, right is +x. A positive yaw turns to the left. Models have to be made so:

| Piece | Open to, at yaw 0 |
|---|---|
| `Alone` | nothing |
| `End` | ahead |
| `Straight` | ahead and back |
| `Corner` | ahead and right |
| `Tee` | ahead, right and left |
| `Cross` | all four |

```blood
let same = [g.is_path(c, r - 1), g.is_path(c + 1, r), g.is_path(c, r + 1), g.is_path(c - 1, r)]
let fit = kit.tile_fit(same[0], same[1], same[2], same[3])
thing.turn = kit.turn_about(kit.UP, fit.yaw)
```

The game says what counts as a neighbour. Beside the plan it is up to the game, too: false gives a dead end, true a path that seems to go on.

Below about four states Blood's `enum` and `match` are enough. For more, `kit.States` is a table: from which state, on which signal, to which. One change a step, the first rule that fits. Ask `done_once` only in that clip's own state: it stays true at the end of the clip, so a walk that asked it would never leave.

```blood
let signals: Vec<u32> = []
if i.pressed(HIT) { signals.push(ON_HIT) }
if g.mind.now == STRIKE && g.fox.done_once("strike", 0.7) { signals.push(ON_DONE) }
let change = g.mind.step(signals)
if change is .Some(c) && c.to == STRIKE { g.fox.again("strike") }
match g.mind.now { STRIKE => g.fox.play_once("strike"), WALK => g.fox.play("walk"), _ => g.fox.play("stand") }
A `kit.Pose` is only a place and a turn. Size stays on each thing. Write a table once, then stand it twice, a quarter turn apart:

```blood
fn table(mut p: kit.Picture, here: kit.Pose) {
    p.add(kit.Thing { shape: .Box, at: here.point(kit.vec3(0.0, 0.75, 0.0)), size: kit.vec3(1.6, 0.06, 0.8), turn: here.turn })
    p.lamp(here.point(kit.vec3(0.5, 1.2, 0.0)), kit.rgb(0xFFD9A0), 4.0, 1.0)
}
table(mut p, kit.pose(kit.vec3(-2.0, 0.0, -4.0), kit.Turn {}))
table(mut p, kit.pose(kit.vec3(2.0, 0.0, -4.0), kit.turn_about(kit.UP, kit.degrees(90.0))))
```

Call `g.lift.reverse()` to turn a `kit.Tween` round where it is. With `long = 60`, `runs = 0` and `back = true`, a full trip takes 120 steps in either direction. The first step of the next trip draws from zero. A lift people stand on moves its solid in `step` with `at(1.0)`.

```blood
let from = kit.vec3(0.0, 0.25, -6.0)
let to = kit.vec3(0.0, 3.0, -6.0)
let _ = g.lift.step()
g.level[1] = kit.block(from.mix(to, g.lift.at(1.0)), kit.vec3(3.0, 0.5, 3.0))
p.solid(kit.block(from.mix(to, g.lift.at(p.between)), kit.vec3(3.0, 0.5, 3.0)), kit.rgb(0xC98B4A))
```

A lamp that flickers up, holds and dies away: `kit.Track` for a value with several points, `Cues` for things that happen, `Ease.span` for one way.

```blood
lamp: kit.track([
    kit.TrackKey { at: 0, value: 0.2 },
    kit.TrackKey { at: 60, value: 1.0, ease: .Linear },
    kit.TrackKey { at: 180, value: 0.0 },
])
let glow = g.lamp.at(g.steps.to_f32() + p.between)
p.lamp(at, kit.rgb(0xFFB040), 6.0, glow)
```

A puff of smoke whose colour comes from its age:

```blood
fire: kit.gradient([
    kit.ColorStop { at: 0.0, color: kit.rgb(0xFFF6D0) },
    kit.ColorStop { at: 0.3, color: kit.rgb(0xFFB030) },
    kit.ColorStop { at: 1.0, color: kit.rgb(0x401008).faded(0.0) },
])
let color = g.fire.at(g.age / 1.5)
p.sprite(kit.Sprite { look: .Smoke, at: g.at, tail: g.at, size: 0.4, color })
```

A caption says what it is and where it comes from. Keep it for at least two seconds (`left: 120`). The game draws the lines; five fit on a dark box at the bottom:

```blood
s.play(.Own(GLASS), kit.How {})
let _ = g.heard.show(kit.Caption { tag: GLASS, text: "[Glass breaks behind you]", left: 150 })
g.heard.step()
p.words.box(.Bottom, 0.0, 4.0, 80.0, 22.0, 1.0, kit.rgb(0x000000).faded(0.65))
let y = 6.0
for line in g.heard.lines() {
    p.words.paragraph(.Bottom, 0.0, y, 76.0, 4.0, kit.rgb(0xEFE8D8), line.text)
    y += 4.5
}
```

## Sight in the dark

In `step`, use the lamps that still burn. Only lamps with `casts: true` check walls. Give the night some ambient light if guards should still see up close.

```blood
let light = kit.lit_at(hero.at.plus(kit.UP), 0.15, lamps, level)
let scale = if hidden { light * 0.3 } else { light }
let seen = eyes.sees(at, yaw, kit.Prey { at: hero.at, seen_scale: scale }, level)
```

`Prey.seen_scale` multiplies both sight distances. It defaults to 1, stops at 2 and hides the target for zero, negative or non-finite values.

## A game
A struct called `Play` that implements `kit.Game`: `about`, `meshes`, `start`, `step`, `draw`, `state`, `numbers`, `auto`. A whole one, with a lift, a turning wheel and a player of its own that wins: [`example/game/game.blood`](example/game/game.blood). `web.blood` beside it holds the host exports ([cli/CONTRACT.md](../cli/CONTRACT.md)) used by the built-in browser runner, `orc`, or any other host; copy it as it is.

- **Move the solids first, then the walker, then the camera.** Keep the order of the list from step to step: the walker remembers by number what it stands on, and goes along with it.
- **`draw` begins with an empty picture every time** and can't change the game.
- **The walker is a ball** of radius 0.4 m that stands on its feet. It goes up and down steps of up to 0.2 m (half its radius) by itself, stands still on slopes of up to 45 degrees, and doesn't feel a ceiling higher than 0.8 m.
- **Nothing is too thin or too fast (continuous collision detection / CCD)**: the walker, `kit.slide` and `kit.ray(..).first_ball` sweep the whole way as a sphere, so they pass through nothing that stands still, and no lift carries anybody through a wall. Only something that moves by itself more than a radius in a step (24 m/s) can jump over a walker that isn't standing on it.
- Rays and moving balls skip solids out of reach and take the first in the list on a tie.
- **Tight rooms**. Set `eye.lift = 1.5` on a follow camera before `eye.jump_to(feet, walls)`. When a wall comes close it moves over the right shoulder, rises by up to 1.5 metres and looks down. A low ceiling limits the rise. Use the same walls and ceilings in `step`, leaving out small loose things. The default is zero. The most it can rise is six metres.
- **The camera needs the solids at once**: `kit.follow(feet, level)`, and `eye.jump_to(feet, level)` after somebody was put elsewhere. So not even the first picture is behind a wall.
- **Camera shots don't know the walls**: `kit.shots()` takes no solids. The path of a shot and every glide (`glide_in`, `out`, `land`, `skip`) go straight through what stands there, and a glide between two opposite views swings round the subject in an arc. Lay them where there is room. Indoors, cut: `glide_in: 0`, `out: 0`, no `land`, `skip(0)`.
- **A glide back keeps the side on which it began to swing.** If the game's camera turns past the opposite side meanwhile, the view goes the long way round, more than half a turn. Hold the game's camera still during the glide, or cut.
- **Aiming with the arrow**: `.mouse(.Point).even()` in `about`, and in `step` `camera.ray_through(i.now.point_x, i.now.point_y, 1.0)`, with the camera that `draw` uses, goes through the arrow in a window of any shape. Without `.even()` `point_x` is -1 to 1 from edge to edge, and a step doesn't know how wide the window is. In a written play `point 1.2 0` is then a place, too. It isn't exact for a camera with an `aside`, as `kit.camera_beside` makes.
- **Building on a slope**: `camera.ray_through(i.now.point_x, i.now.point_y, 1.0)` is the ray under the mouse. `ray.at_plane(point, normal)` is where it meets a roof or a wall. `post.turn = kit.turn_from_to(kit.UP, normal)` sets the piece square to it. Limit the distance: a nearly flat view can give a place kilometres away.
- **A finger**: `.touch()` in `about` says that everything that matters can be done with one. Then a phone doesn't read "This game needs a keyboard", the first finger is `Mouse0`, and with `.mouse(.Point)` a tap is already at its place in the first step in which it is held. After it the place stays where the finger left. If a mouse button was down first, a finger can aim as soon as it goes up. On a phone there is no second button, no wheel and no arrow that floats over something, so give a pause and a restart a place on the screen too. We tried it in a browser that plays a phone, and on no real one.
- **Modifier keys**: `ShiftLeft` and `ShiftRight` work directly alongside movement keys. By default the browser host ignores `Control*`, `Alt*` and `Meta*` (and any key pressed while one is held) so browser shortcuts keep working; prefer `ShiftLeft`, `KeyC`, `KeyQ` or `KeyE`. Add `.modifiers()` to `about` only when the game explicitly wants bound `Control*` or `Alt*` keys delivered in the browser, and avoid pairing `Control*` with `KeyW`, `KeyT` or `KeyN` (`Ctrl+W` closes the browser tab on Linux and Windows).
- **A number that is infinite or none** (0 / 0) never gets to the graphics card. What had it is left out of the picture, and `orc_problem` says what it was and in which step. A solid or a ray with such a number touches nothing.
- Jump forgiveness: a press counts up to 6 steps after an edge and 7 before landing (`hero.steer.late_steps`, `early_steps`). Letting go early makes a small hop.
- `kit.walls(13.0, 13.0, 2.4, 0.3)` is four walls round a room of that size inside; `kit.room` has the floor too, first in the list.
- **Tilted ground:** `kit.ramp(from, to, wide, thick)` is a block whose top goes from one place to the other, so lay `from` on the floor and `to` on the edge above. Any solid can be tilted: `kit.block(at, size).turned(kit.turn_about(kit.RIGHT, 0.3))` rises ahead, and `.facing(yaw)` turns that round to where it is to rise. `turned` puts its turn in place of the one before; the yaw comes after it. For a part of a ship leave the yaw at 0: `.moved_to(ship.at.plus(ship.turn.apply(there))).turned(ship.turn)`. Rays, `touches`, `bounds`, the walker, the camera and `p.solid` all go by it.
- Walkers keep their horizontal speed on ramps up to about 45 degrees. They slide down steeper faces and can follow a leaning wall along a banked floor.
- A capsule has two round ends. `kit.capsule(at, 0.3, 1.8)` stands upright, 0.3 metres in radius and 1.8 metres high including its ends. At a diameter or less it is a ball. A longer capsule draws as three things, all painted by the same `p.of` and `p.old`.
- **Boxes** up to 3 high are bars and marks and get round ends; dark ones from 5 high are panels, with an edge and depth. Everything else stays as it is.
- **Icons and images:** `p.words.icon(corner, x, y, size, color, path)` draws a one-colour SVG path on a 100 by 100 field (only `MLHVCSQTAZ`, digits, space, comma, point and minus, up to 1,500 signs). `p.words.image(corner, x, y, w, h, file, dim)` draws a `.webp`, `.jpg` or `.png` below `assets/` fitted into a `w` by `h` box (`dim` 1.0 is full brightness; e.g. 0.35 dims and desaturates an unavailable skill). Every image file needs its line in `CREDITS.md`, and `orc see` waits until images have decoded and tells when an icon or image runs out of the picture.
- **Labels over places in the world:** `p.label(at, size, color, text)` places words over a 3D point on a fitted dark ground, nearest first, moved up so they never overlap, ten at most, none behind the camera or off-screen.
- **An arrow at the edge of the picture:** `p.arrow_to(kit.ArrowTo { at })` points towards a place that isn't in it. Behind the camera it still points the right way. Nothing shows while the place itself is in the picture: use `p.label` for that. Sixteen at most, part of the words (`orc see --no-words` leaves them out).
- **Bars over places in the world**. `p.bar_at(at, 8.0, 1.2, health / limit, kit.rgb(0xDE623E))` puts a bar at a 3D point. The nearest sixteen make room for labels and each other. Like labels they show through walls, so check `kit.can_see` first if needed.
- **Pointer over a box (`kit.over` / `kit.over_at`):** in `step`, `kit.over(i.now, x, y, w, h)` checks whether the arrow is on a `.Middle` box of that place and size, and `kit.over_at(i.now, corner, x, y, w, h)` checks `.Middle`, `.Top` or `.Bottom`. Needs `.mouse(.Point).even()` in `about()`, and matches `kit.placed` in landscape windows (`width >= height`, where the shorter side is the height); left/right corners depend on window width and return `false`.
- **Text has size 4 or more**, 5 for what counts: 4 is 14 pixels in a picture 360 high. Few words, numbers first.
- **Reading a page**. `p.words.wrap(4.0, 64.0, note)` keeps blank lines and breaks long words between letters. With a font of your own it guesses 0.62 times the size per letter. `let total = p.words.paragraph(.Middle, 0.0, -18.0, 64.0, 4.0, kit.rgb(0xEFE8D8), note, page * 8, 8)` draws up to eight lines and gives the count for the whole note. Count pages from zero. Leave out the last two numbers for the first 100 lines. For a very long text call `wrap` once, keep the lines and draw a page of them with `text`. A row that is one line high uses `p.words.fit(4.0, 40.0, name)`: the name if it fits, otherwise its beginning with "...". A whole word may end right at the dots. Spaces at the cut drop away. `p.words.text(.Middle, 0.0, 0.0, 4.0, kit.rgb(0xFFFFFF), p.words.fit(4.0, 40.0, g.name))`.
- **Letters of your own**: `.font("NAME.ttf")` in `about`, one .ttf below `assets/`, for all of `p.words`. The kit's stand in for signs that it hasn't. `p.words.width` gives `.None` then, so give your boxes a width by hand. It needs its line in CREDITS.md, and many licences of fonts, the Open Font License too, want their whole text to go along: put it into CREDITS.md, which every published game shows. If its figures aren't equally wide, numbers that count jump. A file that is missing or broken is told by `orc see` and `orc check`, and the words are then in the kit's letters.
- `haze` is how far one sees, in metres; 0 is for ever.
- **Words don't hide what they are about** on a title or at the end: `p.camera = kit.camera_beside(from, to, 50.0, 0.5)` puts what it looks at in the middle of the right half, whatever the window's shape, and the left half is free for a panel. `own.mix(beside, k)` glides there from the game's camera.
- **Named scenes** for looking at a late fight, a boss or a full inventory without misusing seeds: override `fn scenes() -> Vec<str> { ["crowd", "boss"] }` and `fn scene(mut g: Self, name: str) { .. }` in `impl kit.Game` (at most 32 names, 1 to 64 characters, single spaces inside, no `#`). `scene` runs once right after `start` before the first step. Open or test one with `orc see --scene boss`, `orc speed --scene crowd`, `orc open --scene boss`, `orc play --auto --scene crowd`, or `scene crowd` at the top of a `.play` file. `orc check` runs every scene for a second and draws one picture (and emits a `LOOK` if a scene still matches the usual start). Published pages ignore `?scene=`, and saves skip active scenes — note that scene names and setup code stay in the published `game.wasm`, so do not put secret endings there.

- **Hits that are felt:** when a blow lands, all stands still for some hundredths of a second and the camera shakes. `hit: kit.Impact = kit.Impact.new()` in the struct, and then
  ```blood
  let .Some(i) = g.hit.step(i) else { return }   // the first line of `step`: `.None` while all stands still
  if struck { g.hit.lands(1.0) }                 // 0.3 a light blow, 3 steps; 1 a heavy one, 6 steps
  let eye = g.eye.seen(g.hit.between(p))         // in `draw`, for a camera that follows
  p.camera = g.hit.seen(eye, mut p)              // before anything that moves
  ```
  For a moving camera use `g.hit.between(p)` in place of `p.between`. It gives 1 while the game stands still. By the time `g.hit.seen` holds the rest of the picture, the camera is already in place.

  If a menu can also stop the action, save the game clock before the step and set `g.hit.stood = g.clock == before` afterwards, even when the rules return early. Call `g.hit.step(i)` each step so a menu can still read its keys. While `stood` is true, `seen` holds `p.between` at 1.

  What is pressed during the stop is pressed in the first step after it, so no roll and no second blow is lost, and the turn of the mouse isn't either. Count whatever is a rule, such as poison that hurts every half second, in the steps that go on, and not by the number of all steps. `p.time` goes on: sparks, dust and sound by it make the hit. For a player who wants less motion the shake is left out by itself and the stop stays.

- **Slow motion:** the world takes fewer steps, each still 1/60 s, so a jump is as high at quarter speed. The aim stays at full speed when the camera is called every host step, and only the walker or an enemy inside `.Some`. `slow: kit.slowmo(0.25, 12)` and `was: kit.Vec3` in the struct, and then
  ```blood
  if g.slow.step(i, want) is .Some(sim) {
      g.was = g.hero.at
      g.hero.step(wish, sim.pressed(JUMP), sim.holds(JUMP), g.level)
  }
  // every host step: the camera goes along with where the hero is seen, which glides, while hero.at moves only when the world does
  g.eye.step(g.was.mix(g.hero.at, g.slow.between(1.0)), i.now.look_x, i.now.look_y, g.level)

  // in draw: `b` for what steps inside .Some, and p.between for what steps every host step, as the camera does here
  let b = g.slow.between(p.between)
  let hero = g.was.mix(g.hero.at, b)
  p.camera = g.eye.seen(p.between)
  p.time = g.slow.time(p.between)
  ```
  At full speed `b` is `p.between` itself. A camera that steps inside `.Some`, too, is drawn with `b`; then the mouse turns it only when the world steps.
  Hold loops and set `s.mix` and `s.muffle` in every host step, outside `.Some`, with `kit.How { pitch: g.slow.pitch() }` for the loops: a loop ends in a step that doesn't hold it, and a channel opens again in one that says nothing. Sounds that play once may stay with the world.
  What is pressed on a skipped tick is pressed on the next one that runs, as with a hit. `g.slow.pitch()` is 1 at full speed and 0.625 at quarter speed, for `kit.How`. Breath and who is slowed stay with the game.

## Ladders and lines

Keep a `kit.rail_rider()` with a walker and a list such as `[kit.ladder(base, 4.0, normal), kit.zipline(top, end)]`. Call the rider every step, including the twelve steps after release when the hands cannot grab again.

```blood
if grab { let _ = rider.grab_nearest(mut hero, rails, 1.2) }
let riding = rider.active()
rider.step(mut hero, along, fast, jump_off, rails, level)
if !riding { hero.step(wish, jump, held, level) }
```

Positive input climbs or moves towards the far end. A zipline always runs downhill. The rider moves into place over several steps and lets go if a wall blocks the way. On a rope set its `normal` to the way the rider faces before calling `step` to jump off. The rider checks the way along the rail and across the ladder top.

## Packs for flying

Keep `boost: kit.boost_pack(2)` for two bursts in the air and `pack: kit.jetpack(3.5)` for 3.5 seconds of thrust. Call them right after the hero's step, with the same `want`. They only change the speed, so the hero meets walls, roofs and the ground as always.

```blood
g.hero.step(want, i.pressed(JUMP), i.holds(JUMP), g.level)
if g.boost.step(mut g.hero, i.pressed(JUMP), want) { s.play(.Jump, kit.How {}) }
if g.pack.step(mut g.hero, i.holds(BOOST), want) { s.hold(.Wind, kit.How { loud: 0.6 }) }
```

- The jump and the burst may share a key. The press that makes the hero jump makes no burst. Landing fills the charges up again.
- A burst lifts by the same height at any moment of the way up: 1.7 m with the usual numbers. A jump and two bursts reach 4.7 m at most, however quickly one presses. So you know which ledges are out of reach.
- For a dash set `g.boost.up_speed = 2.0` and `g.boost.forward_speed = 16.0`.
- To hover set `g.pack.max_rise = 0.0`; 8.5 rises again.
- Fuel comes back on the ground. `g.pack.air_refill = true` fills it in the air too, and short puffs may then keep the hero up for ever. After running dry the jet starts again with 35%.
- While the hero holds on to a ladder or a ledge, leave both steps out.
- Draw the flame while `g.pack.thrusting`, and the fuel with `p.words.bar` and `g.pack.fuel.share()`.

## Parachutes and wingsuits

Keep a `kit.Glider` and whether it is open. While it is open, its step takes the place of the hero's. `kit.parachute()` is slow and ends any fall within some two metres. `kit.wingsuit()` is fast and needs about 15 metres of falling before it carries.

```blood
if g.gliding {
    g.wings.step(mut g.hero, i.axis(LEFT, RIGHT), i.axis(AHEAD, BACK), wind, g.level)
    g.eye.yaw = kit.turn_towards(g.eye.yaw, g.wings.yaw, 0.03)
    if g.hero.on_ground() { g.gliding = false }
} else {
    g.hero.step(want, i.pressed(JUMP), i.holds(JUMP), g.level)
    if i.pressed(JUMP) && !g.hero.on_ground() && !g.hero.steer.jumped {
        g.wings = kit.wingsuit()
        g.wings.yaw = g.eye.yaw
        g.gliding = true
    }
}
```

- The fourth number is the nose: 1 pulls it up, -1 dives. Here the key for back pulls, as in an aeroplane. `i.axis(BACK, AHEAD)` turns that round.
- With hands off it flies at `cruise` and sinks by `sink`. A wingsuit gets five metres ahead for each metre down, a parachute two and a half. Place the rings and the landing by that.
- A dive makes it fast, and a pull turns the speed into height again, but never into more than it gave. Only a `wind` that blows upwards lifts it for good.
- Too slow, or in a tight turn, the wings carry less and it drops. A parachute doesn't. A pull in the last half second before the ground makes its landing soft.
- How hard it landed, say by `g.hero.steer.velocity` from before the step.
- Draw the body with `turn: g.wings.seen_turn(p.between)`: along its nose and tipped into the turn.
- Over a mesh or a heightfield use `g.wings.step_on(.., g.level, hills)`.

## A drone for looking around

`kit.drone(at)` is a small flying eye. It goes every way, stops when nobody steers, slides along walls and stays within `max_range` of its `origin`. Steer it instead of the hero, and let the hero's own step go on with no wish, so that a lift still carries them.

```blood
if i.pressed(DRONE) {
    g.piloting = !g.piloting
    if g.piloting {
        // up from the hero's middle, so that it stops below a low roof
        let up = kit.slide(g.hero.at.plus(kit.UP.times(0.4)), 0.25, kit.UP.times(1.6), kit.Vec3 {}, g.level)
        g.scout = kit.drone(up.middle)
        g.scout.yaw = g.eye.yaw
    }
}
if g.piloting {
    g.hero.step(kit.Vec3 {}, false, false, g.level)
    g.scout.origin = g.hero.at
    g.scout.step(i.axis(LEFT, RIGHT), i.axis(BACK, AHEAD), i.axis(DOWN, UP), i.now.look_x, i.now.look_y, g.level)
}
// in `draw`:
if g.piloting { p.camera = g.scout.camera(p.between, 60.0) }
```

- It flies where it looks. With `g.scout.level = true` ahead stays level, which is easier for somebody who looks down at a yard.
- `g.scout.out_of_range` is true while the range holds it back: fade the picture, or say so. If the hero walks away from it, it follows at its own speed.
- Whoever draws the drone between `prev_at` and `at` after its pilot let go of it keeps calling its `step`, with zeros. Otherwise it trembles between its last two places.
- What it has seen is the game's business: `kit.can_see(g.scout.at, guard, g.level)` and `p.label`.

## Ropes and cloth

Keep the rope or sheet in the game. A rope starts pinned at point 0. A sheet starts loose. Its shape changes in play, so say that in `impl kit.Game` and reserve mesh 0 for the flag.

```blood
fn meshes_change() -> bool { true }
fn meshes(_level: u32) -> Vec<kit.Mesh> { [kit.Mesh.new()] }
```

```blood
let r = kit.loose_rope(top, top.minus(kit.UP.times(6.0)), 12)
let flag = kit.cloth(top, kit.RIGHT.times(1.8), kit.UP.times(-1.1), 8, 5)
flag.pin_left()
// In step, after moving the pins:
r.step(wind, solids)
flag.step(wind, solids)
// In every draw:
p.update_mesh(0, flag.to_mesh())
p.add(kit.Thing { shape: .Own(0), at: kit.Vec3 {}, color: kit.rgb(0xD73F27) })
let points = r.points()
for i in 1..points.len() {
    let a = points[i - 1]
    let b = points[i]
    let span = b.minus(a)
    p.add(kit.Thing { shape: .Cylinder, at: a.mix(b, 0.5), turn: kit.turn_from_to(kit.UP, span),
        size: kit.vec3(0.04, span.length(), 0.04), color: kit.rgb(0x472B12) })
}
```

- The rope and sheet show the latest step, 60 times a second. They do not interpolate with `p.between`.
- When the bearer jumps to a new place, call `r.carry(by)` or `flag.carry(by)` before setting the new pins. Use the change in position for `by`. This moves every point without changing its speed.
- Each step takes wind as acceleration in metres per second squared. A sheet catches what blows across its surface normal. Pass only nearby solids. Each free point checks every solid for a 3 cm gap at the end of the step. Long links can straddle small obstacles and fast points can pass through thin walls.
- A rope has 2 to 64 links. Call `r.pin(index, at)` to move an anchor and `r.unpin(index)` to let go. A released pin starts at rest. To keep the hand's speed, call `r.impulse(index, speed)` after `unpin`. Climb with `r.sample(t)`, from 0 to 1. For a swing, `kit.tether_constrain(anchor, length, at, speed)` gives back position and speed, keeping sideways motion at full reach. The swing loses height over time.
- A sheet has 2 to 16 points each way. Use `flag.pin(col, row, at)`, `flag.unpin(col, row)` or pin the whole top with `flag.pin_top()`. `flag.to_mesh()` gives both sides in world coordinates. Bad pin positions and missing points leave the pins as they were.
- `gravity` pulls down, `damping` keeps a fraction of each step's speed (0.5 to 1). More `iterations` keep links closer to their length, from 1 to 16 for ropes and 1 to 12 for sheets. Long ropes stretch under their own weight. Use fewer links or more iterations to reduce it.

## Footprints

Keep `tracks: kit.Trail` in the game, starting with `kit.trail(64, 720)` for up to 64 prints lasting 720 steps each. In `step`:

```blood
g.tracks.step()
if in_mud { g.tracks.coat(mud_tag, 4) }
if g.eyes.stepped {
    if g.tracks.stamp(g.hero.at, g.hero.steer.velocity, g.hero.ground_surface.tag, g.left) { g.left = !g.left }
}
if g.tracks.seen_by(g.guard_eyes, g.guard_at, g.guard_yaw, g.level) is .Some(mark) {
    g.memory.told(mark.at.plus(mark.way.times(2.0)), .Sight)
}
```

Draw `g.tracks.marks()` oldest first. `strength` fades both with age and with each stamp of the coat. After four stamps the ground tag returns. `clear()` wipes the prints and the coat.

A mark every half metre, however fast the cart goes:

```blood
for at in g.dust.step(g.cart.at) { let _ = g.marks.stamp(at, g.cart.velocity, DUST, false) }
```

Hand in the same place while it rests, or trembling adds up. After a jump, `g.dust.jump_to(g.cart.at)`. Dust with `Picture.burst`: keep place and step in a list, and draw each by its age.

## Finding a way

Give a crowd one `kit.Ways`. In `start`, make it with `kit.ways(level, 0.4)` from the fixed solids and the walkers' radius in metres. In each step, take all the places before moving anybody, so the first and the last see the same crowd.

When a door opens use `g.ways.remove_solid(index)`. To close it use `g.ways.replace_solid(index, door)` at the same index. Both return false on failure. For a new wall, `g.ways.add_solid(wall)` returns its new index or `.None`. Keep the collision list in step with the map, leaving other indices in place. Call `lead_to` again before asking for a way.

The grid stays where it was. Make a new map to extend it. Changes normally rebuild just the affected fields on demand. After more than 2048 old spots have accumulated, the map drops all cached spots.

```blood
g.ways.lead_to(g.hero.at)
let places = [w.at for w in g.pack]
let room = kit.apart_all(0.4, places)
for k in 0..g.pack.len() {
    let way = g.ways.from(places[k])
    g.pack[k].step(way.plus(room[k]).at_most(1.0), false, false, g.level)
}
```

`apart_all` answers for the whole crowd at once and looks only at who stands near. `kit.apart(k, 0.4, places)` gives the same for one of them, to the last bit, but looks at everybody: with a thousand walkers, asked for each, that is a million looks in every step.

**A crowd at a goal:** the lines above are right for a crowd on its way. Where it is to stop, for example round the hero, it would press on for ever, and pressed together it trembles: everybody answers at once to where the others stood. A `kit.Herd` in the game's state remembers who has arrived:

```blood
// in `start`: herd: kit.herd(0.4), and g.herd.stops = 1.4 when somebody stands at the goal
g.ways.lead_to(g.hero.at)
let go = g.herd.step(g.ways, [w.at for w in g.wolves])
for k in 0..g.wolves.len() {
    g.wolves[k].step(go[k], false, false, g.level)
    g.figures[k].step(g.wolves[k].at, g.herd.looks(k))
}
```

They press on as long as that brings them nearer, then stand, and go again when the goal moves away. `looks(k)` is where number `k` faces: where it goes, turning softly, and at rest as it came. Who has somebody close ahead slows down, so a dense crowd comes after a running hero more slowly than one of them alone, and falls behind. When the goal jumps far away, all set out at once, and the last of hundreds arrive much later than the first. Where they are to stay at the hero's heels at any price, the lines further up keep up better, but there they stand in each other and tremble. `arrived(k)` is true for who stands there: play its `Idle`. When one is gone, call `g.herd.leave(k)` together with taking it out of your list. `g.herd.save("herd", mut s)` and `load("herd", 200, s)` go into the game's save.

`from(at)` gives a level direction of length one, or zero at the goal and where there is no way. `far(at)` gives about how many metres on foot, or `.None` out of reach. The map counts out from the goal until `reach` (40 metres by default, at most 1000). It counts again when the goal changes cells or floors, or you change `reach`.

The map samples the ground every half metre (down to a quarter for narrow walkers). A place needs 1.6 m of headroom. It keeps up to four floors per cell, the lowest first. A gap or a ledge finer than a cell can escape it. Keep using the walker's collisions. It looks at up to 4096 cells each way round the middle of the level, in patches of 16 by 16 as they come into reach.

**A guard on a round:** `kit.Patrol` is the list of stops and where one is in it. It moves nobody. One `Ways` still leads to one goal, so each guard with a round of its own needs a map of its own, or walks straight between stops in the open. `far` is `.None` when there is no way: `skip` then, or a round in which no stop can be reached never hangs.

```blood
if g.round.goal() is .Some(goal) {
    g.ways.lead_to(goal)
    if g.ways.far(g.guard.at).is_none() { g.round.skip() } else {
        g.guard.step(g.ways.from(g.guard.at), false, false, g.level)
        let _ = g.round.step(g.guard.at.far_from(goal) < 0.4)
    }
}
```

`wait: 60` waits one second at each stop. `back` turns around at the end instead of looping to the first, and waits once at each end. After a chase, `resume(from)` goes on with the nearest stop in a straight line.

## Changing posture

Start with `kit.stance()`. Before walking choose `.Stand`, `.Crouch`, `.Crawl` or `.Squeeze`. Use the resulting speed and height, even if the change was blocked.

```blood
let pace = stance.step(mut hero, want, level)
hero.steer.speed = 6.0 * pace
hero.step(wish, jump && stance.now == .Stand, held, level)
eyes.high = stance.eye_high()
```

Use `step_on` with the same ground as the walker. A wider posture can move the walker a little away from a wall or up a slope. A crawler may get as far as a crouch under a low ceiling. In that case `stance.blocked` stays true.

## Ground and cover

For a slide down a slope use `gravity.on_plane(normal)`. It takes away the part across the surface and keeps the speed along it. The normal can have either sign and need not be one metre long. With no direction the vector stays as it was.

Give ice a tenth of the usual grip with `floor.of(kit.Surface { tag: 1, grip: 0.1 })`. The walker takes ten times as long to get up to speed and to stop. Grip defaults to 1. Negative or non-finite grip counts as 0. In the air only `hero.steer.air_grip` counts.

The game decides what `tag` and `bounce` mean. Both start at zero. `velocity.bounce_off(hit.normal, hit.surface.bounce)` is the way on: only the part into the surface loses speed. For low rocks that stop feet but let arrows through, give those rocks tag 2 and build a second list once when laying out the level.

```blood
let cover: Vec<kit.Solid> = []
for s in level { if s.surface.tag != 2 { cover.push(s) } }
// Each step, walk among all the rocks and shoot only against cover.
hero.step(want, pressed, held, level)
if shot.first_ball(0.05, cover, far) is .Some(hit) {
    // hit.which counts in cover. A bounce of 1 keeps the speed.
    velocity = velocity.bounce_off(hit.normal, hit.surface.bounce)
}
```

A second list is still right for a level that doesn't change. When a crate moves or a bush is broken, `first_where` keeps one list and says which solids count for this ray. `which` counts in the whole list.

```blood
if shot.first_where(level, far, { (_k: u64, s: kit.Solid) -> bool => s.surface.tag != 2 }) is .Some(hit) {
    velocity = velocity.bounce_off(hit.normal, hit.surface.bounce)
}
```

For a spring pad with tag 3, after stepping check `if hero.on_ground() && hero.ground_surface.tag == 3`. Set `hero.steer.velocity.y = 12.0` and `hero.stands_on = .None` to launch the walker.

## Catching a ledge

Keep a `kit.ledge()` with the walker. Try a vault before walking spends the jump. In the air, the same call catches a rim near the top of a jump or on the way down.

```blood
if ledge.active() {
    ledge.step(mut hero, side, ahead, jump, drop, level)
} else if !ledge.try_grab(mut hero, wish, jump, level) {
    hero.step(wish, jump, held, level)
}
```

Use `grip_at` for the hands and face away from `wall_normal`. The feet ease into place after a catch. A rim that moves or vanishes is let go. Press forward to climb, or jump sideways or back to leave the rim.

## Water, mud and swimming

Say where the water is once in `start`, and keep a `kit.swim()` with the walker. `lake: kit.water_plane(0.0, kit.Vec3 {})` is everywhere below y = 0, as high as `kit.Sea { level: 0.0 }` draws it.

```blood
g.hero.steer.speed = 6.0 * g.swim.pace()
if !g.swim.step(mut g.hero, want, i.axis(DIVE, JUMP), [g.lake], g.level) {
    g.hero.step(want, i.pressed(JUMP), i.holds(JUMP), g.level)
}
let _ = g.air.step(g.swim.underwater)
if g.air.left <= 0.0 { g.hp -= 12.0 * kit.STEP }
```

Call it in every step, on land too. Up to the chest the walker wades and `step` is false. Deeper it floats and swims at up to 3.8 m/s. A `rise` of -1 dives, 1 comes up, and at 0 it drifts up by itself. `want` counts on the level only: to swim where one looks, give the height of that way as `rise`.

At an edge or a jetty up to `climb` (0.6 m) above the water, swim towards it and hold up to get out. `swim.leap(mut g.hero, 0.6)` before `step` jumps out of open water. Who wades, stands on land or is in the air has nothing to push off from, and there it does nothing.

- **Basins:** `kit.water_pool(basin, 1.2)` fills a solid up to y = 1.2. Change `surface_y` while the game runs to flood or drain it. The fluid doesn't hold anybody: walls and a floor are solids of the level.
- **Streams:** `current` in metres a second carries whoever swims, not who wades.
- **Bogs:** `kit.swamp_pool(pit, 0.0, 3.0)` holds from the first step on and pulls down at 3 / 11 m/s. Holding up alone does not help. Until the chest is under, one can still get out at the edge. For a struggle let each press give a `leap` of 0.3. It lifts by that much, and at its top the bog has hold again. So from 2 m deep four presses a second bring one up in 2 seconds and ten in 1.4, but never higher than one leap above the mud. Kicking alone gets nobody out: push towards the edge as well. A smaller leap makes it harder, and with `!g.swim.underwater` in the question the bog has won once the eyes are under.
- **Heavier:** a `buoyancy` below the walker's gravity (24) sinks whoever doesn't swim.
- **To draw them:** a `kit.Fluid` shows nothing. Draw a lake with `p.sea`, a basin, stream or bog with `p.pool`, as high as `surface_y` and with `flow: river.current`.
- **For the eye and ear:** `splashed` and `splash_speed` for spray and sound, `depth` and `in_fluid` for the figure's clip, `climbed` for the jump out.
- **For boats and floating things:** `kit.fluid_at(fluids, at)` gives the fluid at a place, with `surface_y` and `current`. Ask a little below what floats.

As when walking, the body is a ball at the feet. In a tunnel under water the head needs room of its own, and after moving somebody elsewhere start with a fresh `kit.swim()`.

## A camera with weight

`kit.follow` stays behind the back. `kit.ShoulderCamera` looks over the shoulder, nearer, and it weighs something. It starts late when the hero runs, swings out a little when they stop, breathes as if held by hand, and a heavy blow kicks it. Good for one hero against something great; for a fast game or one seen from above take `kit.follow`.

```blood
let eye = kit.shoulder_camera(hero.at, level)                                // in `new`
g.eye.step(g.hero.at, i.now.look_x, i.now.look_y, g.level)              // every step, after the hero
if g.giant.lands { g.eye.struck(g.giant.at, 1.0) }                      // 0.3 a step of the giant, 1 its great blow
p.camera = g.eye.seen(p.between, p.calm)                                // in `draw`
```

- Kick it only where something heavy lands. If every small hit does it, none feels heavy.
- `heavy` goes from 0 to 1. The mouse turns it at once all the same. `side = -0.6` looks over the left shoulder, `breath = 0.0` holds it still. After changing `away`, `above` or `side` at the start call `jump_to`.
- Walk by `g.eye.yaw`. Breath and kicks are only in the picture, so the way one really looks is `g.eye.seen(1.0, true)`: take its `ray_through(0.0, 0.0, 1.0)` for a shot at the middle of the picture.
- With `kit.Impact`, which stops time, draw `g.eye.seen(g.hit.between(p), p.calm)`. Use either its shake or this kick for one blow, not both.
- `p.calm` leaves out breath and kicks.

## On the water

`kit.boat(at, yaw, radius)` is a raft, `radius` half its width. A longer boat gets a `length` as well, and both its ends are round. The game says how high the water is where the boat is, and where it flows:

```blood
let hit = g.raft.step_on(i.axis(BACK, AHEAD), i.axis(LEFT, RIGHT), height, flow, g.rocks, g.banks)
if hit > 1.5 { s.play(.Hit, kit.How {}) }
```

- `flow` is in metres a second, so a boat that only drifts goes exactly as fast as the water. Full speed through the water is `thrust / drag`.
- Without triangles or heights for banks, `step` takes the solids alone.
- It touches only what reaches the water: it goes over what lies deeper than a third of its radius, and under every bridge. Whoever sits in it needs a test of their own.
- On a beach it runs up, slower and slower, and slides back where it is steeper than about 17 degrees. `hit` is small there: only what leads into the ground.
- Where the water ends lower, as behind a waterfall, it falls. Where there is none it lies on the ground. With the throttle open it still creeps along at a walking pace, on the level or downhill. In a dry hollow it stays until the water is back.
- Held from two sides, as between two closing gates, it doesn't follow the water up or down.
- `bank` and `pitch` are only in the picture. A camera that turns with them rolls the horizon: take `seen_at` and the `yaw`.
- With one end up a bank it is seen tipped, until the other end is down on the water or the ground, and `seen_at` is lower than `at`. So whatever is on the boat goes by `seen_at(1.0)` and `seen_turn(1.0)`, also a gun on its deck.
- To stand on the deck, put `kit.block(g.raft.seen_at(1.0), size).turned(g.raft.seen_turn(1.0))` into the walker's list after the boat's step, and never into the boat's own.

## Driving

Start with `let car = kit.vehicle(at, kit.vec3(1.9, 1.3, 4.2))`. The place is under the middle of the chassis. The size gives width, height and length in metres. Brake to a stop and keep braking to reverse. The handbrake lets the tyres slide. Grip affects braking and sideways slip. A lift carries a car up, but a moving deck does not carry it sideways. The suspension can climb a low kerb, up to about half a metre for this car. A lower car needs a lower kerb. To stop this car, make a barrier at least 0.6 m high.

```blood
let hit = car.step(throttle, steer, handbrake, level)
if hit.bumped && hit.impact_speed > 6.0 { crashed = true }
```

For a mesh or heightfield add it last with `car.step_on`. Use `car.wheels()` to lay tracks. Draw a model with its origin at the bottom, at `car.seen_at(p.between)` with `car.seen_turn(p.between)`.

## At a gun

```blood
// in `start`: a stand 1.4 m high that looks ahead, 55 degrees to each side, and from -0.35 to 0.55 radians up
gun: kit.mount(kit.vec3(0.0, 1.4, 0.0), 0.0, kit.degrees(55.0), -0.35, 0.55)
// every step, and with `0.0, 0.0` while nobody is at it
g.gun.step(i.now.look_x, i.now.look_y)
if g.wait > 0 { g.wait -= 1 }
if i.holds(FIRE) && g.wait == 0 {
    let shot = g.gun.aim_ray(0.9)
    g.gun.kick(0.025, 0.008)
    g.wait = 6
}
```

The kick is in the aim as well as in the picture, so the next shot goes where the barrel points. It comes back by itself and never moves what the player has aimed at. A gun that turns slower than the hand comes after it for a quarter of a second; lower `turn_rate` for a heavy one. Who may sit down at it, where they get off, and how often it shoots stay with the game.

For a walking machine or a gun on a car take `yaw_limit: 0.0` and call `g.body.follow_base(hips, legs_yaw)` before `step`. The aim is kept relative to the legs. The gun itself stays level on a slope. An enemy's gun takes `g.gun.step_to(hero.at)` in place of `step`: true as soon as it points there.

## Ground made of triangles

Build a collider once from numbers in the game. Keep it alongside the list of solids for walls, lifts and other things that move. The collider uses world coordinates, in metres. Drawing it is up to the game. Reading a model from a file in a step would make a replay depend on that file.

```blood
let stone = kit.Surface { tag: 4 }
let .Some(cave) = kit.mesh_collider(mesh, stone) else { .. }
let .Some(hills) = kit.heightfield(origin, 1.0, cols, rows, heights, stone) else { .. }
if hills.sample(x, z) is .Some(h) { height = h.at.y }
if cave.ray(shot, 30.0) is .Some(h) { triangle = h.which }
if cave.first_ball(shot, 0.1, 30.0) is .Some(h) { contact = h.at }
hero.step_on(want, pressed, held, solids, hills)
let moved = kit.slide_on(middle, radius, go, velocity, solids, cave)
```

- A mesh collider keeps the triangle numbers in the order of the mesh's indices. A tree of boxes skips whole groups of triangles at once. Set the surface of one triangle with `cave.set_surface(i, ice)`. It returns false for a missing triangle. The coordinates and indices must be valid. A triangle with no area is left out.
- In a heightfield, `cols` and `rows` count vertices. Both must be at least two. The heights go from left to right along +x, then to the next row along +z. They are relative to the origin's height. The spacing in both directions must be positive. Each cell has a diagonal from its corner with least x and z to the one with greatest x and z. A sample gives the point on the triangle and the normal there, or nothing outside the grid.
- `hills.cols()` and `hills.rows()` count vertices. `hills.height_at(col, row)` reads a height relative to the origin. `hills.set_height(col, row, height)` returns false for a missing vertex or a bad height.
- In `step`, `hills.dent(at, 3.0, 0.9, 0.15)` lowers the centre 0.9 m and raises a lip up to 0.15 m in the outer quarter of a 3 m radius. It uses x and z and returns true if any height changed. For footprints, use cells no wider than the print's radius. Repeated dents add up, so check `height_at` before digging deeper.
- `hills.flatten(at, 8.0, 6.0, 3.0)` makes the ground level as high as `at` in a box of 8 by 6 metres. It levels one extra cell on every side to keep the edges flat, then blends into the old ground over 3 m. True if a height changed. Rebuild the mesh as for `dent`.
- `hills.mesh(low, high)` builds the same triangles in world coordinates. Draw at the origin with unit scale. Colours blend from low at half a metre below the origin to high from the origin up. Keep the mesh in the game. Rebuild it in `step` when `dent` returns true or a height changes. For a shape in `.Own(0)`, call `p.update_mesh(0, mesh)` in every `draw` after the first change, even if some frames are skipped. See **Changing a mesh** for the size limit and the word the game has to say.
- A ray sees the front, as with `hits_triangle`. A swept ball sees either side. Hits at the same distance go to the triangle with the lower number. When walking or sliding, a solid wins a tie with a triangle. Keep the order of moving solids steady between steps.
- On static ground, `hero.stands_on` and `moved.ground` count triangles starting at `solids.len()`. Read `hero.ground_surface` while on the ground to get the tag and grip without indexing the list of solids.

Ground that rises under a walker by more than `hero.radius` (0.4 m by default) can leave the walker below the surface. After `dent` or `set_height`, lift any buried feet before the next `step_on`. On flat ground this is enough.

```blood
if hills.sample(hero.at.x, hero.at.z) is .Some(s) && hero.at.y < s.at.y { hero.at = s.at }
```

On a steep rim, part of the walker's ball can still be inside the slope. Instead, lower the ball from clear air above the new surface. Here 2 m clears the lip and the walker's radius.

```blood
if hills.sample(hero.at.x, hero.at.z) is .Some(s) && hero.at.y < s.at.y {
    let start = s.at.plus(kit.UP.times(2.0))
    if hills.first_ball(kit.ray(start, kit.UP.times(-1.0)), hero.radius, 2.0) is .Some(hit) {
        hero.at.y = start.y - hit.far - hero.radius
    }
}
```

## Loose objects

Each prop meets the level as a ball. For boxes that stack, use `kit.heap`. For a crate made with `kit.prop(at, 0.35)`:

```blood
if holding {
    crate.hold_toward(aim, 14.0, 0.82)
    if throwing {
        crate.launch(ahead.times(22.0))
        holding = false
    }
}
let hit = crate.step(level)
```

For a grip that feels the weight, set `crate.kg` above zero. A heavy object follows more slowly.
Letting go right after picking it up drops it. Only `launch` gives it the full throw.
`hit.impact_speed` is the hardest blow this step, in metres per second. Use `step_on` for hills.
A held prop pressed against a wall reports only the first blow. Call `wake` when the floor
moves or you change the speed. To ride a lift, move the prop with it in the game.
To tip a standing log, call `topple` instead of `step` each step. Put the pivot half the log's
thickness above the floor. Its centre stops level with the pivot.

Move a vortex by its `base`. Apply the wind before stepping a loose prop:

```blood
let wind = kit.Vortex { base: centre }
let push = wind.accel(crate.at)
if push != (kit.Vec3 {}) {
    crate.wake()
    crate.velocity = crate.velocity.plus(push.times(kit.STEP))
}
```


For debris that can fly past the eye, limit its size only in `draw`. At `at = crate.seen_at(p.between)`,
use `let depth = at.minus(p.camera.at).dot(p.camera.ahead)`. Cap the drawing scale at
`(depth - 0.12).max(0.0) / 0.95` and leave it out at zero. Its collision radius stays the same.

## Hinged doors

The hinge is at floor level. At zero yaw the door extends along +x. Start with `kit.hinge_door(jamb, 1.2, 2.2, 0.12, 0.0)`. In each step keep the same slot in the collision list.

```blood
if use_door { let _ = door.toggle(feet) }
if kick { let _ = door.force_open(feet, 12.0, 5.0) }
door.step()
level[slot] = door.solid()
```

A locked door needs `unlock()` or enough damage to spend a positive `lock_hp`. A zero stop on one side lets it swing only the other way. `is_open()` means more than 0.25 radians from shut.

### Moving it by hand

For a shut, unlocked door use `let .Some(handle) = kit.pull_door(door, kit.degrees(90.0), 32.0) else { return }`. Keep this handle in the game and use its solid for the moving leaf. For a drawer use `kit.pull_drawer(shut, travel, kg)`, with the solid where it starts and the vector to the open end. Give a weight over 0 and up to 1000 kg, a door 0.1 to 4 m wide with a swing of 0.01 radians to half a turn, or a slide of 0.01 to 4 m. Both give `.None` for a bad stroke or weight.

A pull adds a share of the whole stroke. Use `handle.pull(1.0)` to open all the way or `handle.pull(-1.0)` to shut. Call `handle.drop()` to leave it where it is. Call `let blocked = handle.step([hero])` each step. If a walker blocks the way it returns `true` and ends the pull. The handle stays put until the next pull. It checks only the walkers' balls. A ball of radius 0.4 m reaches 0.8 m above the feet, so a higher drawer can pass over it. For a wall or a chest in the way, give the handle a shorter stroke. Replace the old solid with `handle.solid()`. The share open, `handle.open()`, runs from 0 to 1.

### Looking at a thing in the hand

Say `fn depth_of_field() -> bool { true }` in `impl kit.Game` to prepare the shader before the first picture. In `draw`, set `p.sharp_at = 0.46` for a thing held 46 cm ahead of the camera. The room behind it goes soft. Use the distance along the view in metres, or 0 for a sharp view throughout. The effect uses the depth of solid surfaces. Glass and sparks have no depth of their own. Words stay clear.

Keep `view: kit.Inspect` in the game. Start with `kit.inspect(0.5, true)`. Weight runs from 0 for light to 1 for heavy. Set the second argument for flat things to tip them a little away from the light. Call `g.view.step(i.now, i.holds(TURN), i.pressed(HOME))` each step. Use `.Look` for the mouse. Turn while held and use the wheel to zoom. Home puts it back by the short way. In draw, `let (turn, zoom) = g.view.seen(p.between, p.calm)` gives the turn relative to the camera and the scale from 0.5 to 2.6. Place the thing ahead of `p.camera.at` and turn it by `turn.then(p.camera.turned_as())`. While holding it, leave the look out of the camera's step or the room will turn too.

## Doors, things to take, people
A game with a key for "use" says the same thing in three places: what the key does, what the hint promises, and what `orc sense` tells. Write it once. One function of the game lists what is here and what one can do with it now; `kit.Focus` chooses the one that is meant, and all three go by that.

```blood
// in the game: `focus: kit.Focus = kit.focus()`, `cellar: kit.HingeDoor`, `baker: kit.Talk`, `has_key: bool`
fn Play.things(g: Play) -> Vec<kit.Sensed> {
    let all = [g.cellar.sensed("cellar door", USE, g.has_key), g.baker.sensed("baker", BAKER, USE, .Some(LEAVE))]
    if !g.has_key { all.push(kit.sensed("brass key", KEY, 0.1).can("take", USE, 1.4)) }     // name, foot, height; verb, key, reach
    // in a talk nothing else can be done, but all of it is still there to be seen
    if g.baker.is_open() { for t in mut all { if t.name != "baker" { t.cans = [] } } }
    all
}

// in `step`, first: the key does what the last picture promised
match g.focus.deed(i) {
    .Does(d) => {
        if d.name == "cellar door" { let _ = g.cellar.use_by(g.hero.at, g.has_key) }        // .Opens, .Shuts, .Locked
        if d.name == "brass key" { g.has_key = true }
        if d.verb == "talk" { g.baker.meet() }
    }
    .Lacks(d) => g.note = "It needs ${d.lacks}."
    .Nothing => {}
}
if i.pressed(LEAVE) { g.baker.end() }
// in `step`, last, when all have moved, and at the end of `start` and `load`
let _ = g.cellar.step_by([g.hero])
g.level[CELLAR] = g.cellar.solid()
g.focus.look(g.things(), g.hero.at, g.eyes.ray(), g.level)

// in `draw`: place and words from here, the look is yours
if g.focus.on() is .Some(m) { p.words.text(.Bottom, 0.0, 10.0, 4.5, WHITE, m.words(24)) }
// in `impl kit.Game for Play`
fn senses(g: Self, mut s: kit.Senses) { s.me(g.hero.at, g.eyes.yaw) ; s.all(g.things(), g.focus) }
```

A whole small game with a door, a key under a cup and somebody who knows about it is `door-key-person`. It lies in the engine's own repository, with the skill, among its `examples`; a game doesn't bring it along.

- **Which one is meant:** in reach, at most 35 degrees beside the middle of the view, nothing in between, and of those the one nearest to the middle. The chosen one stays until another is 5 degrees nearer, so the hint doesn't tremble. `focus: kit.Focus = kit.focus_within(13.0)` is stricter, in degrees: take that when the game is played on a phone held upright too. Its picture shows some 18 degrees to each side, the chosen one may lie 5 further out before it's let go, and a hint shouldn't speak of somebody who isn't in the picture.
- **Give it all walls that hide, doors too.** The solid that a thing is made of doesn't hide it. So the place of a notice is on the wall and not in it. Ground made of triangles and hills aren't looked at.
- **Seen from outside:** `kit.focus_outside()` and `kit.ray(g.hero.at.plus(kit.UP.times(1.5)), kit.way_of(g.hero_yaw, 0.0))`. Then the way the hero faces counts, not the camera, and not how high or low a thing lies. Narrow as well: `kit.focus_within(13.0).from_outside()`, set in `start`, because a chain can't be the default of a field.
- **Reach** is measured as one stands, from the feet to the eyes: a coin on the floor before you is near, a bell on the gallery isn't.
- **Several verbs:** each has its own key, `.can("open", USE, 1.5).can("listen", HEAR, 1.0)`. Of two on one key the first that can be done counts.
- **Broad things:** `.broad(1.2)`, so that somebody who looks at the corner means them too. Doors have it already.
- **Touch and gamepad** need nothing of their own: `.thumbs([USE])` gives a finger the key. So that a finger or a mouse can tap the hint itself, lay a button over it: `p.words.tap(.Bottom, 0.0, 8.0, 60.0, 8.5, USE, m.words(24))`.
- **The words:** `m.words(24)` is "open cellar door", or "open" where that is longer than 24 letters, or "needs a key" from `.cannot("open", USE, 1.5, "a key")`: name what is missing, not a sentence. 24 letters of size 4.5 fit on a phone held upright. Which key somebody has set for an action the game can't know, so say it once at the beginning, if at all.
- **While somebody reads or has a menu open** give `look` an empty list, and nothing is meant.
- **A thing to take** needs nothing of the kit: it is in the list as long as it lies there. Without room in the bag: `.cannot("take", USE, 1.4, "room in the bag")`.
- **A secret** has `.hidden()`: nobody is told of it, no hint shows it, and `Focus` never chooses it. Take that away when it is found.
- **Doors**, `kit.hinge_door(jamb, 1.0, 2.1, 0.06, 0.0).bolted()` for a locked one, are "closed", "opening", "open", "closing", "blocked" or "locked". A locked one says "closed" and that one can open it until `use_by` has tried it: nothing tells more than the player knows. One that is used while it moves turns round. `step_by` waits for whoever stands in its way, so it never goes through anybody. For people who aren't walkers give it `kit.walker(at)`. Draw the leaf from `door.solid()`, or as a model from `door.hinge`, and the frame as a thing of its own: then `orc sense` knows that the leaf is this door.
- **People** are "silent", and in a talk "listening", "thinking" or "speaking". `meet` and `end` make a talk; `g.baker.ends_beyond(far, 3.0)` ends it when the player has walked off. Whoever leaves before the answer has asked nothing. What others overhear is `kit.Noise`, in `sense.blood`.
- **Saves:** `g.cellar.save("cellar", mut s)` and `g.cellar.load("cellar", s)`, the same for `kit.Talk`. `Focus` needs none: call `look` at the end of `load`.
- **The model, the sound and every rule of the story are yours.** `use_by` says what happened, `door.slammed` when it falls shut.

## Locks

`kit.keypad`, `kit.dial_lock`, and `kit.pin_lock` are a 3x4 keypad, the dial of a safe, and a lockpick. They need no actions beyond the directions, use, and back. Step one and draw it only while it is open.

```blood
// in `start`:
let pad = kit.keypad("0451")

// in `step`:
let outcome = g.pad.step(i.pressed(LEFT), i.pressed(RIGHT), i.pressed(UP), i.pressed(DOWN), i.pressed(USE), i.pressed(BACK), i.now)
match outcome {
    .Opened => { g.pad_open = false ; s.play(.Win, kit.How {}) }
    .Wrong => s.play(.Hit, kit.How { pitch: 0.6 })
    _ => {}
}
// the dial of a safe, `kit.dial_lock(40, [8, 32, 4])`: right to 8, left to 32, right to 4, with use at each
let outcome = g.dial.step(i.axis(LEFT, RIGHT), i.pressed(USE))
// a lockpick, `kit.pin_lock(seed, "cellar door", 0.5, 3)`: steer the pick, then hold use
let outcome = g.pin.step(i.axis(LEFT, RIGHT), i.holds(USE))

// in `draw`:
if g.pad_open { g.pad.draw(mut p.words) }
```

- **Mouse and finger** need `.mouse(.Point).even()` in `about()`, `.touch()` for a finger, and a window that isn't higher than wide. For the keypad it is enough to put `"Mouse0"` among the keys of `USE`. When it is opened again, call `g.pad.reset()`.
- The dial and the lockpick know no pointer. Give `Mouse0` an action of its own, `CLICK`, and make a direction and a press out of it. The keypad then takes `i.pressed(USE) || i.pressed(CLICK)`:

```blood
// the dial: hold beside the number to turn that way, tap the number to take it
let on_number = kit.over(i.now, 0.0, -0.5, 14.0, 12.0)
let turn = if i.holds(CLICK) && !on_number { if i.now.point_x < 0.0 { -1.0f32 } else { 1.0 } } else { i.axis(LEFT, RIGHT) }
let outcome = g.dial.step(turn, i.pressed(USE) || (i.pressed(CLICK) && on_number))
// the lockpick: drag along its track, hold below it to turn the lock
let on_track = kit.over(i.now, 0.0, -5.5, 46.0, 12.0)
let steer = if i.holds(CLICK) && on_track { (i.now.point_x / 0.33 - g.pin.pick) * 20.0 } else { i.axis(LEFT, RIGHT) }
let outcome = g.pin.step(steer, i.holds(USE) || (i.holds(CLICK) && !on_track))
```

- Whoever turns the dial past a number goes round once more: the last turn has to be the right way. A slower dial, `i.axis(LEFT, RIGHT) * 0.5`, is easier to stop.
- `dial.closeness` says how far the next number is, for a click or a tremble that lets a player feel it. The drawing shows neither that nor where the lockpick would open the lock. `pin.picks_left` is 0 when all are broken.

## People who talk

A person has a written line for each answer, and that line is what the game stands on. A voice from outside, an AI model, may say it in other words. All of it is text for the screen, nothing is spoken aloud. If there is no voice, or it is late, the written line is said, so every game with people can be played by everybody. A new game has a pretended voice: `orc open`, `orc play` and `orc see` use it. It needs no key, no net and no money, and says the written line with "(pretended)" behind it. A real one speaks only in `orc open`, on your own computer, see "A real voice" below. A published game has the written lines.

```blood
// in the game: `baker: kit.Talk`, and in `start`: `baker: kit.talk("baker")`
// in `step`
if i.pressed(ASK) { g.baker.ask("bread", "Is there any bread left?", "One loaf. It is yesterday's.") }
g.baker.step()                                               // once in every step, after `ask`
if g.baker.says() is .Some(line) { g.shown = line }          // the answer, in the one step in which it comes

// in `impl kit.Game for Play`; without these two no voice hears the question
fn told(mut g: Self, text: str) { g.baker.told(text) }
fn asks(g: Self) -> str { g.baker.question() }
```

- **The game decides, the voice only finds the words.** What an answer changes, a door that opens or a price, belongs beside `ask`, where you know it. Never read it out of the line that comes back: with another voice, or with none, it is another one.
- **Names** of people, of moments and of what somebody remembers have letters, digits, `_` and `.` only, 1 to 64 of them, and no `-`: `kit.talk("old_baker")`. Another one stops the game with a sentence.
- `ask(moment, said, line)`: the moment's name, what the player says, and the written line. The line can't be left out: without it the game stops and says so. `said` is cut after 200 letters, and a line may have 600.
- An answer takes 0.7 seconds at least and 9 at most. While `g.baker.waiting()` is true let the person do something: look up, wipe the counter. Whoever asks again meanwhile gets the answer to the new question only.
- `g.baker.line()` is the last answer until the next one comes, for a line that stays on the screen. Give it room: a voice may say more than you did.
- `g.baker.remember("paid")` is something that the person knows from now on, eight things at most, and `forget` takes it back.
- A whole small game with one person, her card and a play is `talking-person`. It lies in the engine's own repository, with the skill, among its `examples`; a game doesn't bring it along.
- **Several people:** each has a name and a `kit.Talk` of their own. Call `told` of each, and put what they ask one behind the other: `"${g.baker.question()}${g.smith.question()}"`.
- **Saves:** `g.baker.save("baker", mut s)` and `g.baker.load("baker", s)`, also in the middle of a question, which is then asked again.
- **Plays:** the pretended voice answers after a second, and so a play is the same every time. `voice silent` at the top of a play lets nobody answer, and then `tell answer baker 1 Two loaves today.` is the answer to the baker's first question, `tell answer baker 1` one without words. `voice none` gives the written lines after 0.7 seconds, as online. Try it with that, too: a game has to be good with the written lines alone. No rule may hang on `g.baker.voiced()`, which says whether the last line came from a voice.

### A line to type into

Beside your ready questions the player may ask anything in their own words, where somebody is there to answer:

```blood
// in `step`, before `g.baker.step()`; one question at a time, whether typed or ready
if g.baker.left() { g.near = false }                       // Escape, or the cross beside the line
if g.baker.typed() is .Some(words) {
    g.baker.ask_free("talk", words, "Say that again?")
} else if i.pressed(BREAD) && !g.baker.waiting() {
    g.baker.ask("bread", "Any bread left?", "One loaf.")
}

// in `draw`
p.words.field(.Bottom, 0.0, 4.0, 90.0, 4.0, g.baker, "Ask the baker anything")
```

The card needs a moment for it that is free. It has no `express`, for what the player says is answered and nothing of yours:
```json
"talk": { "free": true, "may": ["The shop is hers, and was her mother's before.", "She has a son, Tom, who drives the cart."] }
```

- **Hand `words` on as they are.** Don't sort them, don't count them as asked before, don't answer some yourself: somebody who gets a ready line for a real question feels unheard. Every sentence goes to the voice whole, 200 letters at most.
- **`may` is all that this person openly knows**, up to 24 sentences: name, work, family, the place, what they like. What isn't there they don't know, so somebody without a son on the card has none. Several free moments are possible, `"talk"` and later `"talk_trusts"`, when they would say more by then.
- **The third text is for when no answer comes**: "Say that again?", never something that could pass for one. `g.baker.lost()` is true then, so you can show it differently.
- **Nothing in the game may hang on it**, neither on what was typed nor on what was answered. What has to happen hangs on a ready question.
- `g.baker.hears()` says whether somebody is there. The line shows itself only then: in `orc open`, with a real voice or the pretended one. In a published game there is nobody, and no more in the middle of a game when the day's limit is reached; then the ready questions are all there is, so a game must be whole with them alone. The pretended voice can't answer what is typed, and says so.
- **A way out, always:** Escape and the cross are the engine's. A typed question under way is let go by itself; a ready one goes on. Give a ready goodbye as well.
- Draw the line also while the person thinks. Whoever types keeps it then, and Enter sends nothing until the answer was said. Enter goes into the line if the game has no action on it, and so does a click. While it has the keys the game gets none.
- **On a phone** the keyboard takes half of the picture, and all that is fixed to the bottom moves up above it. `g.baker.typing()` is true meanwhile: leave out what isn't needed. We tried it in a browser that plays a phone, and on no real one.
- Ready questions for a mouse and a finger: `p.words.tap(.Bottom, 0.0, 17.0, 90.0, 8.5, ASK, "Any bread left?")` makes that place a button for the action `ASK`; draw its text there yourself. Lay them lower when `g.baker.hears()` is false, or a published game has a gap where the line was. With `.touch()` in `about` the game can be played on a phone.
- In a play: `type baker How old are you?` and `leave baker`.

### A real voice

Two kinds of files in `talk/`, beside `game/`. They never go into the game, its page or what `orc publish` makes.

`talk/settings.json` says who speaks. This is the one line to change for another gateway or model: the first word is the gateway, the rest is the model as that gateway calls it.
```json
{"voice": "neon/glm-5-4", "reserve": "neon/glm-5-3-flash"}
```
`"pretend"` needs nothing. `neon`, `vercel`, `openrouter`, `cloudflare`, `openai`, `anthropic` and `gemini` need your own key, `ollama` and `lmstudio` are models on your own computer and cost nothing. `reserve` may be left out. **Only Neon was ever used for real, in another game of ours. The others are made after their public documentation and tried against stand-ins, never against the real thing:** `orc talk try` finds out in a minute.

`talk/baker.json` is the card of `kit.talk("baker")`, with a moment for each that the game asks for:
```json
{
  "speaks": "A baker, 60, up since three. Short sentences, friendly, a little deaf.",
  "samples": ["Fresh at six, gone by eight."],
  "moments": {
    "bread": {
      "express": "One loaf is left, and it is from yesterday.",
      "may": ["It costs two coins."],
      "never": ["cellar"],
      "mood": "Glad of the company."
    }
  },
  "remembers": {"paid": "The player paid twice for the bread."}
}
```
- `express` is what your written line means: the voice has to get it across. `may` are the only facts it may add. `never` are words that must not come up yet: an answer with one of them is thrown away. `samples` show how this person talks, and in which language.
- **What a person hides doesn't belong into a moment where it is still hidden.** A model can't be talked out of what it was never told. But it is no safe: whoever can program can ask for any moment of a card.
- `orc check` reads the cards, and looks whether every moment that your kept plays ask for is on them.
- They remember the last eight things that were said, as far as there is room, until the game begins anew or the page is loaded again. An answer that never came isn't among them.
- An answer that is too long, has stage directions, an address or a forbidden word, or falls out of its role is thrown away and asked for once more, and then the written line is said. No filter finds everything: what may never happen must not hang on it.

**What a person has to do, and no agent for them:** it is their key and their money. An agent asks before it runs `orc talk try --yes` or `orc talk limit`, shows the two sums that `orc talk try` names, the usual one and the very worst, and waits for the answer. It never gives that yes by itself.

The person makes a key at the gateway, best one for this alone with a limit of its own and no automatic refill. Then, in a terminal:
```sh
orc talk key neon      # asks for it, shows nothing and keeps it outside every game
orc talk try           # says what trying costs, asks, and then says price, speed and whether the limit for an answer holds
orc open               # and now they talk; each answer's cost stands in the terminal
```
- Neon, Vercel and OpenRouter have price lists that `orc talk try` reads. For the others look at the gateway's own page and add `--price 1.40,4.40`, dollars for a million tokens in and out.
- `orc talk` shows what is missing. All games together may spend 1 dollar a day on voices; `orc talk limit 3` changes that. The dearest possible answer is counted before it is asked for and never given back, so a day's limit ends earlier than the money: what the gateway really charges is less. There are two calls at most for one question, and in doubt nobody is asked and the written line is said. Every question carries the limit for its answer. A model that goes past it is cut off and not asked again; it then counts as much as it can have cost at most, for some gateways go on charging after one hangs up. That can be more than your limit for the day, and then no voice that costs money is asked any more that day.
- Never ask a person for their key, never write one into a file of the game, and never behind a command.
- A game from somebody else can't use your key before you said yes to it with `orc talk try`. It is asked anew when its voice changes, and when another folder takes its place. The yes holds for the folder: if you bring somebody else's changes into it, look at them first.
- What a player types goes to the gateway and the maker of the model, and some keep it for up to 30 days. Say so before somebody else plays, say that an AI speaks (in the EU that is a duty), and look whether their terms allow your players' age. Gemini's don't allow a game that people under 18 are likely to play. Cloudflare keeps talks in its logs; orc asks it with each question not to.
- `orc publish` refuses a game with a real voice for now. With `"voice": "pretend"` everybody hears your written lines.

## Places for things

For counts in a menu use `kit.Inventory`, for shapes in a grid `kit.pack_grid`. `kit.Focus` says which thing the key takes, `nearest` says where it goes.

Keep the thing in its old place while carrying it. A place has a position, a width in metres and a set of kinds it takes. Give each kind a bit. For example a place with `kinds: 3` takes both 1 and 2. Use the width the thing will have when turned to fit that place.

```blood
let places = kit.Slots.new()
let first = places.add(kit.Slot { at: kit.RIGHT, kinds: 1, width: 0.4 })
let _ = places.add(kit.Slot { at: kit.AHEAD, kinds: 3, width: 0.5 })
let stocked = places.stock(first, 42, 1, 0.3)
let eye = kit.camera(kit.Vec3 {}, kit.AHEAD, 90.0)
if places.nearest(first, eye, 1280, 720) is .Some(target) {
    let moved = places.put(first, target)
    if moved == .Fits { let back = places.home(target) }
}
```

- `stock` records the thing's number, kind and width. Its first place stays its home. `get(index)` gives the number there, if any.
- `places.save("shelf", mut out)` writes one field. Stock the original things before `places.load("shelf", saved)` so they keep their kind, width and home. Things left out are gone. A different number of places or an unknown or repeated thing gives `false` and leaves everything alone.
- When a key is used up or a bottle breaks, `take(index)` frees the place and gives back the number. You can stock that number again. An empty or missing place gives `.None`.
- Give `nearest(first, eye, width, height)` a fixed picture size such as 1280 by 720. Never use the window size. The same play must choose the same place on every screen. The default radius is 34 pixels in that fixed picture.
- If `nearest` gives back the thing's own place, put it back. A distant place in the centre beats a nearer one to the side, so close places out of reach or check the distance.
- You can pass a radius in pixels and a list of solid obstacles after the height. Leave out the thing in hand and the targets. Ties go to the earlier place.
- Use `change(index, slot)` when a place moves or closes. Set `open: false` to keep hands out. Changing the place leaves its contents alone.
- `fits(from, to)` previews the move. `put` checks again before swapping. Both things must fit. `home` never swaps. On success these calls return `.Fits`. On refusal they return the reason, such as `.Closed`, `.TooWide` or `.NoSwap`, and leave both places alone.

## A bag with a grid

Start with `kit.pack_grid(8, 5)`. Each side holds 1 to 16 cells. The bag holds up to 128 items. A pointer or cursor picks a cell starting at (0, 0) in the top left.

```blood
let id = bag.auto_place(kind, 3, 2, 1)
if bag.at(col, row) is .Some(item) {
    let moved = bag.move_item(item.id, item.col, item.row, !item.rotated)
}
```

The first fit goes across each row before trying a quarter turn. A blocked move leaves the bag untouched. Use `bag.save(mut s, "bag")` and check `bag.load(saved, "bag")` before accepting the save. The game supplies the bag size. A damaged save or an item that no longer fits leaves the old bag in place.

## A bag of stacked slots

Start with `kit.inventory(12)` for up to 256 slots. Item 0 is empty. `add` fills matching stacks that still have room, then empty slots, and gives back what did not fit. `take` is all or nothing. Names, icons, prices and how the slots are drawn stay with the game.

```blood
let bag = kit.inventory(12)
bag.step_cursor(4, if i.pressed(RIGHT) { 1 } else if i.pressed(LEFT) { -1 } else { 0 },
    if i.pressed(DOWN) { 1 } else if i.pressed(UP) { -1 } else { 0 })
if i.pressed(CLICK) && kit.over(i.now, sx, sy, 10.0, 10.0) { let _ = bag.select(idx) }
if bought && bag.take(COIN, 5) { let _ = bag.add(POTION, 1, 10) }
```

Keys and a pad move the cursor; a click or a tap on a `.Middle` box selects a slot, with `.mouse(.Point).even()` in `about`. Save with `bag.save("bag", mut s)` and restore with `bag.load("bag", saved, 16, 99)`. A damaged save leaves the bag empty. So does one with more slots than the bag has, with a stack above the last number or an item above the one before it: once somebody has saves of your game, never make the bag smaller and never lower those two.

## Texts in several languages

Keep every line in one table. The game asks for a key, never for a finished sentence in one language. Write `{n}` in the text and use `.replace("{n}", "$n")`, so that each language can put the number where it belongs.

```blood
let t = kit.phrases("en", [
    kit.Phrase { key: "menu.play", lang: "en", text: "Play" },
    kit.Phrase { key: "menu.play", lang: "es", text: "Jugar" },
    kit.Phrase { key: "coins", lang: "en", text: "{n} left" },
    kit.Phrase { key: "coins", lang: "es", text: "Quedan {n}" },
])
p.words.text(.Middle, 0.0, 0.0, 5.0, kit.rgb(0xFFFFFF), g.t.say("menu.play"))
let n: u64 = 3
p.words.text(.TopLeft, 3.0, 3.0, 5.0, kit.rgb(0xFFFFFF), g.t.say("coins").replace("{n}", "$n"))
```

`t.speak("es")` is false when no line has that language, and the one from before stays. `t.wrong()` names a missing or doubled line; empty means every key has one text in every language, so a unit test can `assert texts().wrong().is_empty()`. Keep the choice with `s.text("lang", g.t.lang())` and `saved.text("lang", 16)` into `speak`. It is not read from the browser: the same seed and the same keys have to give the same game.

## A menu of keys

`kit.menu(cols, enabled)` lights the first enabled entry. The menu holds only numbers: the game keeps the texts and draws them. Give `step` edges (`i.pressed`), not held keys, so a key still down from the screen before cannot choose.

```blood
let on = [true, g.has_save, true]
match g.menu.step(on, kit.MenuKeys {
    dx: if i.pressed(RIGHT) { 1 } else if i.pressed(LEFT) { -1 } else { 0 },
    dy: if i.pressed(DOWN) { 1 } else if i.pressed(UP) { -1 } else { 0 },
    accept: i.pressed(USE),
    cancel: i.pressed(BACK),
}) {
    .Chosen(k) => g.pick(k)
    .Cancelled => g.paused = false
    .Moved => s.play(.Click, kit.How {})
    .Nothing => {}
}
p.words.text(.Middle, 0.0, 0.0, 5.0, kit.rgb(0xFFC928), "Resume")
```

Down and up stay in the column and wrap, passing over a short last row. Left and right walk in reading order when there is more than one column, so every enabled entry can be reached; with one column they do nothing, and stay free for a slider. Accept takes the entry that was lit, cancel leaves, and a click or a tap can `select` an enabled entry.
## Boxes in rows

A shop with many goods: say how many columns, the size and the gap, and ask for the place of each. Number 0 is top left as the player sees it.

```blood
let shop = kit.Layout { corner: .Middle, x: 0.0, y: 0.0, many: 6, cols: 3, wide: 20.0, high: 12.0 }
for k in 0..6u64 {
    let .Some(c) = shop.cell(k) else { continue }
    p.words.box(c.corner, c.x, c.y, c.wide, c.high, 1.0, kit.rgb(0x303030))
}
```

`shop.over(i.now)` is the box under the pointer, for `.Middle`, `.Top` and `.Bottom`, as `kit.over_at`. Drawing and the mouse share the same numbers.

## Saves

`orc play` tries a save in memory. Its second run writes once a second and at the end. Fresh games try the last save and up to twelve damaged copies. LOOK means the game writes something different after reading its save. A trap or a refusal of its own save fails the play. No player's save is read or changed.
What is to be there again at the next visit: how far somebody got, a best time, what was opened. Three things, and the page does the rest:
```blood
kit.about("Three Moons").saves("three-moons", 1)      // a name for the save that stays when the game is renamed, and the version of its values

// in `impl kit.Game for Play`
fn save(g: Self, mut s: kit.Save) {
    s.count("level", g.level.to_i64())
    s.number("best", g.best)
    for i in 0..g.gates.len() { s.flag("gate.$i", g.gates[i]) }
}
fn load(mut g: Self, s: kit.Saved) -> bool {          // once, after `start`, before the first step
    g.level = (s.count("level", 1, 9) ?? 1).to_u32()  // the smallest and the largest that the game can bear
    g.best = s.number("best", 0.0, 9999.0) ?? 0.0
    for i in 0..g.gates.len() { g.gates[i] = s.flag("gate.$i") ?? false }
    true                                              // false: of no use, begin as if there were none
}
```
One best score is one line in each of the three. Also `counts("times", g.times)`, whole numbers in a row, read with how many there may be and their limits, `s.counts("times", 12, 0, 99999)`, all of them or `.None`; `text("name", "Grom")`, read with the most letters it may have, and `place("hero", g.at)`, read with how far from 0 it may be. A number comes back to the bit.
- **Never trust a save.** It lies in the player's browser and may be old or written by somebody else. A value that is missing, isn't a number or lies outside your limits is `.None`, so say with `??` what then. Choose limits that the game can really bear: whoever is at a place inside a wall, or has a level that isn't there, can't play.
- **`save` is asked about once a second.** What it says then is what is kept. For checkpoints keep the values of the last checkpoint in the game, and write those.
- **What changes together is written together:** a chest that is open, and what was in it.
- **After a restart write the new beginning,** or a reload brings the old game back: a save without any value never wipes out an older one. And `g = Play.start(..)` forgets the best time too, so carry over what is to last.
- **Keep what was decided, not what it can be told from:** `won`, and not "the last enemy is dead".
- A new value needs no new version. Raise it when a value means something else, and look at `s.version()` in `load`. A save from a newer version than the game's is refused.
- Written plays and all of `orc` begin without a save. `?seed=1` behind the game's address begins without one too, and leaves it as it is. For a unit test: `let text = r.save()` of one `kit.run<Play>(1, 1)`, and `r.load(std.bytes.of_str(text))` of another.
- Each player's browser has its own, and nothing is sent anywhere. The page keeps two copies by turns, so a writing that breaks costs nothing. When the game is played in two tabs, the one that was played last goes on, and the other stops and offers to go on from there.
- **Progress as a link:** `.saves("three-moons", 1).save_link()` gives Controls a button that copies all of the save as one link, for another device, as a copy, or to show somebody. Whoever opens it looks at it or takes it over, and their own progress stays beside it. No server sees it. Keep the save short (a few hundred letters fit into any chat, 30,000 signs are the most), and nothing in it that isn't for others. A stranger can write such a link by hand, so the limits in `load` matter twice.
- A save that stops the game in its first ten seconds, twice in a row, is put aside. That isn't done while a file is missing or the graphics card reports a fault, because then it may not be the save: so publish a game with all its files.
- A save that makes the game hang is found only if it does so while it is read, in the first picture or in the first step. One that hangs it later stays: so check in `load` whatever a loop in `step` counts on.

Up to 16 places to begin again, inside that one save. `reach` lights one; `last` is where to begin after a death.

```blood
if near { let _ = g.fires.reach(1, kit.Checkpoint { at: g.hero.at, yaw: g.eye.yaw, stage: 2 }) }
fn save(g: Self, mut s: kit.Save) { g.fires.save("fires", mut s) }
fn load(mut g: Self, s: kit.Saved) -> bool { g.fires.load("fires", s, 200.0, 9) }
if g.fires.last() is .Some(spot) { g.hero.at = spot.at }
```

Load is all or nothing. An older save can have fewer spots, but it must list at least one, even if none are lit. A prefix uses the signs of a save field, 52 at most. A save from before the game had them is missing the fields: begin empty, or look at `s.version()`.

## Fire and electricity

Start with `kit.spread()`. Add up to 256 solids with `field.add(.Flammable, crate, 4.0)` (four seconds of fuel), `.Water` or `.Metal`. Keep the returned ids. A full field or bad bounds give `.None`. Removed nodes keep their slots with `active` false. So 256 is the most over the whole life of a field: start a new one with each level, and leave out of it what comes and goes all the time.

```blood
if spark { let _ = field.ignite(wood) }
if live { let _ = field.charge(pool, 1) }
let burnt = field.step()
if field.shocked_at(feet) { hurt = true }
```

Fire takes `ignite_time` seconds to catch. Water puts it out. Electricity crosses all connected water and metal in one step. The default gap is 0.25 m. Use the burnt ids to clear obstacles.

## Timed effects

Keep `fx: kit.Statuses` in the game, starting with `kit.statuses()`. In each step:

```blood
if chilled { g.fx.apply(kit.Effect { tag: cold, left: 90, strength: 0.4 }) }
g.hero.steer.speed = speed * (1.0 - g.fx.strength(cold))
let ended = g.fx.step()
if ended.contains(cold) { g.warm = true }
```

`.Refresh` keeps the longer time and stronger effect, `.Stack` adds both up to the new limits, and `.Ignore` leaves a running effect alone. Up to 64 tags can run together. Save with `g.fx.save("fx", mut s)`, restore with `g.fx.load("fx", s, 64, 90, 1.0)` for at most 64 tags, 90 steps and strength 1. A prefix is a field name up to 52 bytes long.

## Skill trees

Keep `tree: kit.SkillTree` in the game, made once in `start` from the nodes that never change. Spend points, then ask whether a node can unlock:

```blood
let tree = kit.skill_tree([
    kit.SkillNode { id: SWIFT, cost: 1, max_rank: 3 },
    kit.SkillNode { id: DASH, cost: 2, need: [SWIFT] },
    kit.SkillNode { id: BLINK, cost: 3, need: [DASH] },
])
tree.grant(4)
if i.pressed(UNLOCK) && tree.unlock(g.cursor_node) { s.play(.Pass, kit.How {}) }
let speed_bonus = 1.0 + tree.rank(SWIFT).to_f32() * 0.1
```

A node needs every `need` id already unlocked, and every `excludes` id still at rank 0. `refund` gives the cost back unless a child would be left without its parent. `reset_all` returns every spent point. At most 256 nodes, first id wins if two share one. Save with `tree.save("tree", mut s)` and restore with `tree.load("tree", saved, 99)`. A save that unlocks a child without its parent, two peers that shut each other out, a rank above `max_rank`, or more ranks than there are nodes is thrown away: ranks and points are 0 then.

Once somebody has saves of your game, **add new nodes only at the end of the list**. An older save then keeps its ranks and points, and the new nodes begin at 0. Ranks are kept by place, so never reorder nodes or take one out, and don't lower a `max_rank` or add a `need` or `excludes` to an old node: a rank would go to another node, or the whole save be thrown away.

## A pause of the game's own

When the game pauses, return at the top of `step` once the menu has had its step, so nothing added later still runs. The key that closed the menu counts again only after it was let go. A whole small game is `pause` among the skill's `examples`.

## Controls on the live page

Open **Controls** in the bottom right corner with a click, Tab and Enter, or Select on a standard gamepad. Play pauses. Choose a key or button beside an action and press its replacement. A key replaces the whole list for that action. Two actions can share a key. Escape cancels a change or closes the panel. On a pad, move with the directions, choose with South and go back with East. Reset restores the game's choices. The button lies over the game's display, and `orc see` doesn't show it: keep the outermost place in `.BottomRight` free.

- The left stick and D-pad stand for the arrows or WASD. South stands for Space, Start for begin, East for restart and the right trigger for Mouse0. In a look game the right stick turns the view.
- Text size and high contrast affect the game's words. Leave room around them for larger letters. Reduce motion starts as the player's system has it. `kit.Impact` then doesn't shake. Hand `p.calm` on to `eye.seen(p.between, p.calm)` and `eye.hand` of a `kit.FirstPerson`: head and hands no longer move with the walking. And to `director.seen(cam, p.between, p.calm)` of `kit.shots()`: each shot stands still where it would end, and every glide is a cut. For your own effects ask for it in `draw`: `if !p.calm { p.camera.at = p.camera.at.plus(shake) }`. Leave out what shakes, sways or jerks, and keep what one needs to play. `step` can't know it, so plays stay the same.
- This browser keeps settings by game name when it can. A written play still says which actions to hold. The tools use none of the player's choices.

### A tap or a hold

Keep one `kit.Press` per action. Start it with `kit.press()`. In each step read `g.press.step(i, USE, i.now.look_x, paused)` in order. A quick release gives `.Tap`. After `after` steps down (14 by default) or a pull of `slack` radians (0.0088 by default) it gives `.Hold`, then `.Pull(much)` for signed travel, even in the same step. Pass the pull only for something that can be pulled, otherwise zero. Where the mouse also turns the view, pass zero travel until `.Hold` or raise `slack`. With `slack` at zero or less any motion counts. With `after` at zero the first step gives `.Hold`. In a game with a visible pointer `look_x` stays zero: there pass how far `i.now.point_x` moved since the last step, and set `slack` in the same measure. Leave out the last two arguments for a key alone. Pass `true` when pausing. A pause or a bad number cancels a tap and gives `.LetGo` once if already holding, as a release would.

### Hold or tap

Keep one `kit.Latch` per action. `kit.latch(false)` is on while the key is held. `kit.latch(true)` changes on each tap. The game's options set `g.aim.toggle` at any time. In each step, `g.aim.step(i, AIM)` is true while it is on. Save the choice (`s.flag("aim.toggle", g.aim.toggle)`), not what is on. `g.aim.clear()` turns it off until the key is pressed anew. A new press counts even on the first step after clearing or changing `toggle`.

```blood
let aims = g.aim.step(i, AIM)
g.eye.lens = if aims { 30.0 } else { 60.0 }
```

```blood
let crouched = g.crouch.step(i, CROUCH)
g.stance.step(mut g.hero, if crouched { kit.Posture.Crouch } else { kit.Posture.Stand }, g.level)
```

### A press just before an action is ready

Keep `dash: kit.EarlyPress = kit.EarlyPress {}` in the game. Call it once each step, even while waiting.

```blood
if g.dash.step(i.pressed(DASH), g.rest == 0, 4) { g.dash_now() }
```

The dash can start on the press or in the next four steps. It starts only once. Another press starts the wait over. Use `pressed` so holding the key doesn't keep asking. Set `g.dash.left = 0` to forget the press.

### Combos and timed prompts

`kit.combo` watches for an ordered list of action indices, with at most that many steps between presses. `kit.press_prompt` waits for one press. `kit.struggle` fills a bar by mashing, or by holding when `hold_ok` is true. Draw the key and the bar yourself (`p.words.key`, `p.words.bar`); the kit only says `.Won`, `.Lost` or `.Active`.

```blood
let secret = kit.combo([UP, UP, DOWN, DOWN, LEFT, RIGHT], 30)
let grab = kit.struggle(USE, 180, 0.14, 0.25, true)
if g.secret.step(i) { g.god_mode = !g.god_mode }
match g.grab.step(i) {
    .Won => { g.grabbed = false }
    .Lost => { g.grabbed = false }
    .Active => {}
}
```

### Two keys at once

Block and strike together for a throw. Ask for the pair first, so a lone block still works.

```blood
let throw = kit.together([BLOCK, STRIKE])
if throw.pressed(i) { g.throw_now() }
else if i.pressed(BLOCK) { g.block() }
```

`pressed` is the step in which the last of them goes down. Nobody hits two keys in the same 1/60 s. An empty list or an action from 32 on never fires.

## Radar and hits

Set `rotate: false` for north up or `round: false` for a square map. Offsets point right and down. From `.TopRight` the first coordinate counts left. A blip beyond range has `clamped` set even when you pass `false` to keep its full offset.

```blood
let radar = kit.Radar { origin: at, yaw, range: 50.0, radius: 10.0 }
let b = radar.project(goal, true)
if b.valid { p.words.box(.TopRight, 13.5 - b.dx, 13.5 + b.dy, 1.0, 1.0, 0.5, ink) }
let (x, y) = kit.damage_offset(at, yaw, attacker, 15.0)
p.words.box(.Middle, x, y, 2.0, 2.0, 1.0, ink)
```

`kit.damage_angle` gives the same direction in radians, positive right from ahead.

## Buttons on a sign

The front of a panel faces +z before turning. Buttons use fractions of the board, right and down from the top left. A bad rectangle or a 33rd button returns `std.u32.MAX`.

```blood
let panel = kit.panel3d(at, turn, 0.8, 0.5)
let call = panel.button(0.1, 0.1, 0.8, 0.4, "Call")
```

In each step compare `panel.step(aim, 3.0, level, press, prev, next)` with `.Some(call)`. Aim with a ray from the eyes or `camera.ray_through`. When the ray misses, the keys move focus. Keys work at any distance, so call `step` only while the player stands at the panel. Draw with `panel.draw(mut p)`.

## Several fingers

`.thumbs([JUMP, FIRE])` puts a stick (when actions use the directions of the pad) and a key for each of these actions on a phone's screen, the first the largest, six at most. The stick takes every finger that comes down on the left half below the top. A game that aims there gives each of its directions a key, too, as `.thumbs([RIGHT, LEFT, FIRE])`: then no stick comes, and the whole picture beside the keys takes aim. A key shows its action's name, so call it `jump` and not `key_3`. With `.mouse(.Look)` a finger beside them turns the view. While the stick and keys are up, Controls sits on the right edge below the top corner. Keep words out of its way (18 to 30 units down) and out of the lower corners. Give `begin` (in a `.mouse(.Look)` title that begins on a click) and a restart a key, too. `.touch()` may stand beside it: a finger beside the stick and keys aims and is `Mouse0`, also while another thumb plays. `orc see` doesn't show the stick and the keys. The stick and a key were tried on one real phone, the finger that turns the view only in a browser that plays a phone.

## A notch, a home bar and a crash

The page sees to these, and a game does nothing for them. On a phone the picture goes on behind the notch and the home bar, and words at an edge, the stick, the keys and Controls move in. So a word at an edge may lie further in than `orc see` shows, and one in `.Middle` doesn't move with it: fix what belongs together to the same corner. A game with `.mouse(.Point)` or `.touch()` has its whole picture clear of them, so that `kit.over_at` is right. We tried it in a browser that plays a phone, and on no real one.

A published game that crashes, or loses the graphics card, begins again by itself from its last save, twice in a row at most. So write `save` for a longer game: without one it begins at its beginning. `orc open` stops at the first crash and says why.

## Things that fall and stack

Boxes that fall, tip, slide, bump into each other, stack and come to rest: crates, bricks, rubble, a bridge that gives way. The same on every run. `kit.heap(300)` holds at most so many bodies that move at once.

```blood
// in `start`: 12 crates in three layers, 0.6 m wide, 120 kg a cubic metre. They stand fast until they are loosened
let h = kit.heap(300)
let crates: Vec<u32> = []
for k in 0..12u32 {
    let at = kit.vec3((k % 4).to_f32() * 0.62, 0.3 + 0.6 * (k / 4).to_f32(), -6.0)
    crates.push(h.add(at, kit.Turn {}, kit.vec3(0.6, 0.6, 0.6), 120.0))
}

// in `step`, once in each: what happens to them, then the step, then what struck what
if struck { for c in crates { if h.free([c]) is .Some(body) { h.push(body, shot, way.times(40.0)) } } }
h.step()
for hit in h.hits { if hit.push > 20.0 { s.play(.Hit, kit.How { loud: (hit.push / 200.0).min(1.0), at: .Some(hit.at) }) } }

// in `draw`
for c in crates {
    let (at, turn) = h.pose(c, p.between)
    p.add(kit.Thing { shape: .Box, at, turn, size: kit.vec3(0.6, 0.6, 0.6), color: kit.rgb(0x9A7448), stuff: .Wood })
}
```

- **A part is one box; a body is one or several that move as one.** `add` puts a part into the world, where it stands fast and others land on it. `free([a, b])` makes one body of them. `free([b])` later breaks `b` out again, and both keep their speed. It gives `.None` when there is no room, or when the parts don't all belong to the same body.
- **Keep parts, not bodies:** a part's number stays, `h.parts[c].body` is its body now, and `kit.HEAP_WORLD` means that it stands fast.
- `push` is an impulse at a place, in newton seconds: 40 give a crate of 26 kg about 1.5 m/s. `launch` sets speed and spin. `feels(part, grip, bounce)` says how much it rubs and bounces.
- The floor is level, at y = 0; `lay_floor(.Some(-3.0))` or `.None` changes that. Walls, tables and steps are parts that are never loosened. It knows nothing of `kit.Solid`, colliders or the walker: add boxes for what they should bump into, and give the walker solids of your own where a pile blocks the way.
- What lies still falls asleep and costs next to nothing. It wakes when something strikes it or when what it lies on moves away. `take(part)` removes one, `settle(body)` makes a sleeping body part of the world.
- `h.hits` is for sound and dust: what struck what (`kit.HEAP_FLOOR` is the floor), where, how fast and how hard. `h.presses()` tells what weighs on what, `h.ray(from, way, most)` which part a shot meets.
- Some hundred bodies in one place, not a whole level. Only boxes: a barrel is a box here, or two turned by 45 degrees in one body, each with half the weight. Nothing is joined by hinges or ropes. Two thin plates that meet faster than about 12 m/s may pass through each other.
- A slab that leans less than two degrees past its edge may fall asleep there.
- **Small or thin things,** chips, splinters, anything under 2 cm: set `h.fine = true` right after `kit.heap(..)`, or they tremble for ever. It changes how things fall, so set it before the first step and leave it.
- **What is no box,** a shard, a broken stone: `h.corners(part, list, 0.5)` right after `h.add(..)` names its real corners, from its middle and along its own axes, some thirty that stand out most, and how much of its box it fills. Floors, tables and walls then carry those, so it neither hovers nor sinks in, and falls over where a box would stand. Pieces meet each other as boxes all the same. `kit.wreck` does it by itself.

## Things that break

A vase, a pane, a rock, a door that break where they are struck. `orc crack` prepares the pieces once, from any solid `.glb`; nothing is cut while the game runs.

```sh
orc crack vase --as clay                      # assets/vase.glb -> assets/vase_bits.glb to see, game/vase_bits.blood for the rules
orc crack pane --as glass                     # a flat rectangle of glass: 24 patterns of rays
orc crack door --as wood --grain y            # y: its boards stand upright
orc crack rock --as stone --pieces 24
```
```blood
// in `impl kit.Game for Play`: this word, or nothing of it is loaded
fn breaks() -> bool { true }
// in `about`: .model("vase_bits.glb").model("pane_bits.glb"); in the struct `w: kit.Wreck`. In `start`
let w = kit.wreck(200)                                                            // at most so many loose bodies
let _ = w.block(kit.vec3(0.0, 0.4, 0.0), kit.vec3(0.9, 0.8, 0.6))                  // a table that pieces land on, and so every wall
let vases = w.kind(vase_bits(), .File(0))                                         // once for each kind; 0: the first model of `about`
let panes = w.kind(pane_bits(), .File(1))
let _ = w.stand(vases, kit.vec3(0.0, 0.8, 0.0), kit.Turn {}, .Floor)               // as many of them as you like
let _ = w.stand(panes, kit.vec3(1.5, 1.5, 0.0), kit.Turn {}, .Frame)

// in `step`
if struck { let ray = g.eyes.ray() ; if g.w.aim(ray.from, ray.way, 2.0) is .Some(hit) { let _ = g.w.strike(hit.at, ray.way, 40.0) } }
g.w.step()
for e in g.w.news { if e.what == .Break { s.play(.Break, kit.How { loud: e.much, at: .Some(e.at) }) } }

// in `draw`
p.wreck(g.w)
```
- **`strike(at, way, joules)`:** a tap is 2 joules, a hammer 40, a sledge 100. Weak blows leave a mark (`.Mark`) or a crack that one sees, and the next blow finds it weaker. A harder one opens the same joints and more. A piece that is loose already is pushed, and the blow goes on into what stands behind it.
- **Each stuff breaks in its own way.** Clay: a hole at the spot, the harder the larger. Stone: it splits in two, or a crack runs across it. Wood: along its grain. Glass: a tap shows a star; from 4 joules on it goes, long shards hang in the frame, and some of them drop soon after.
- **`strike` gives back where the blow landed.** A pane is struck in the middle of the nearest of its patterns: in one of 1 by 1.2 m mostly some 8 cm beside the place you gave, at most 16. Put the hammer, the sound and the dust there.
- **Strike, then `step`, then read `news`,** each once in a step of the game: `news` has the blows since the last `step` and what fell in this one, each told once.
- **What holds:** `.Floor` nothing, and the thing stands on its lowest point. `.Frame` the shards at the edge of a pane. `.Within(low, high)` all pieces that touch this box, in the thing's own space: a door's hinges.
- **What stands can be hit as well,** by a falling rock as by a hammer. A thing with `.Floor` that stands on another one falls when that breaks. On a `w.block` it stays.
- What comes loose together falls as one body and may break again where it lands. `news` has `.Mark`, `.Crack`, `.Chip`, `.Break` and `.Land` of the last step, with `stuff`, `at`, `much` (0 to 1) and `kg`: for sound and dust.
- **Saves:** `g.w.save(mut s, "wreck")` in `save`, `g.w.load(s, "wreck")` in `load`, after `start` has put the things up. What lay lies there again, what flew flies on. A thing is known again by its cut and its place, so new things and another order do no harm; one that was cut anew or moved stands whole, and `w.missing` counts it. `load` is false only when the save itself is damaged. Whole things cost nothing, a broken one some 2 KB of the 200 that a save may have.
- **Only what is closed can break.** `--close` shuts flat holes, such as an open bottom; `--thick 0.005` gives a sheet a back. A file of many solids is cut one by one, and those that touch hold together there.
- At most 60 pieces a thing, and none ever gets smaller than it was prepared. Crumbs and dust are yours, from `news`. A thing is of one stuff: a door with iron bands is a door and bands.
- The pieces know nothing of `kit.Solid` and the walker: he walks through what lies there. Put a solid where a whole thing stands, and take it away when it broke, `!w.whole(thing)`. A crack alone breaks nothing.
- `w.piece(thing, piece, p.between)` says where the thing's own space went with one piece, for something that sticks to it.
- **Shapes that the game makes itself** in place of a file: `w.kind(bits, .Own(5))`, and in `meshes` from number 5 on the whole thing, then its pieces in their order, all in the thing's own space. Fill `kit.Bits` in code for that, with `corners`, 32 of the real corners of each piece, or none and its boxes do.
- For a new room begin a new `kit.wreck`: broken things keep their numbers for ever, and each piece in sight is drawn by itself. Some twenty broken things in one place are fine, two hundred aren't.

## Looking around during a shot

Set `look_yaw_limit` and `look_tilt_limit` on a shot in radians before playing it. Use `director.step_looking(cam, anchor, i.now.look_x, i.now.look_y)` in place of `step`. Positive input looks right and up.

To follow a moving point call `director.chase("ride", eye, target, 45.0, 20)` instead each step. Keep the same name for a smooth move. When the ride is over go on with `step`: the camera glides back over the last number, here 20 steps. `director.skip(0)` cuts back at once. In both cases draw with `director.seen(cam, p.between, p.calm)`.

## Figures
Models with a skeleton that move: a person, a fox. What is stiff in itself, a golem or a robot, needs none: it is models that hang on each other, see "An opponent of stone or metal" in `docs/looks.md` of the engine. Any ordinary `.glb` will do, whatever its size and its joints' names. Name the file, keep an actor in the game, tell it in every step what it does, and draw it:
```blood
// in `impl kit.Game for Play`; the files lie in assets/
fn figures() -> Vec<str> { ["fox.glb"] }

// in the struct `fox: kit.Actor`, and in `start`: 0.7 m tall, whatever the file's units are, with its feet at `place`
fox: kit.actor("fox.glb", 0.7, place),

// in EVERY `step`, after the game's own rules, also when it is won or lost: who isn't stepped stands frozen
g.fox.play(if g.fast { "Run" } else { "Walk" })              // the same clip goes on, another fades in
if near { g.fox.look("neck", g.ball) } else { g.fox.look_away("neck") }
g.fox.step(g.at, g.way)                                      // last: where its feet are, and which way it goes

// in `draw`
p.actor(g.fox)
p.held(g.man, "hand.R", kit.Thing { shape: .Model(0), at: kit.vec3(0.0, -0.1, 0.0) })    // a sword: it turns with the hand
p.hangs(g.man, "hand.L", kit.Thing { shape: .Model(1), at: kit.vec3(0.0, -0.2, 0.0) })   // a lantern: it stays upright
p.lamp_on(g.man, "hand.L", kit.Lamp { at: kit.vec3(0.0, -0.2, 0.0), color: kit.rgb(0xFFB040), reach: 7.0, bright: 2.0 })   // and its light
```
- **Carry another figure:** `p.actor_on(g.man, "shoulder.L", g.guard, kit.vec3(-0.87, 0.17, 0.19), kit.turn_about(kit.vec3(0.0, 0.0, 1.0), -std.f32.PI * 0.5))` places the guard on the shoulder. Draw the man with `p.actor(g.man)`. Calling `p.actor(g.guard)` as well draws the guard twice. Use `reach_to` between figures drawn with `p.actor`, since a passenger drawn with `p.actor_on` keeps the hand motion from its clip. Give identical figures at the same place different `reach_id` numbers so each keeps its own attachments. `orc see --inspect` lists passengers after the other actors, where they are carried.
  - While carrying, keep the guard at the pickup point with `g.guard.step(pickup, way)`. The picture moves the guard with the shoulder. If both figures share the same file, height, place, facing and tint, the game reports a loop. Give them different tints if they start in the same place. To put the guard down, call `g.guard.jump_to(place)` and switch back to `p.actor(g.guard)`.
  - The offset places the guard's feet in metres in the axes of `p.held`. Adjust it for the guard's height. The turn replaces the guard's own facing. Things held by the guard and anyone they carry follow along. Use the same actor in each call. Both figures keep their clips and sizes. Both files must be in `figures`. To follow only the man's yaw, push a `kit.ActorOn` with `hangs: true` into `p.actors_on`.
- **Drag along the ground:** start with `kit.drag(at, 1.05, 0.38)` at the feet, with line length and radius in metres. In each step call `g.drag.step(g.hero.at, g.solids)` or `g.drag.step_on(g.hero.at, g.solids, g.hills)`, then `g.guard.step(g.drag.at, g.drag.way)` with a clip for being dragged. A taut line pulls at up to 12 m/s. A wall can hold the body back. For a plain object draw it at `g.drag.seen_at(p.between)`.
- **At a barrel's end:** a muzzle flash, a tracer and a laser have to stay at the gun while the arm swings, and the rules never know where a joint is. `p.sprite_on(g.man, "hand.R", kit.Sprite { look: .Spark, at: kit.vec3(0.0, 0.05, -0.6), tail: kit.vec3(0.0, 0.05, -0.45), size: 0.15, color: kit.rgb(0xFFD080), bright: 6.0 })` is a flash 60 cm ahead of the hand, by the axes of `p.held`. `p.line_on(g.man, "hand.R", barrel, g.hit, 0.02, kit.rgb(0xFF3020), 4.0)` is a line of light from there to a place in the world; where a shot hits is worked out in `step` as always, from the game's own numbers, so the barrel and that place may be a few centimetres apart. `p.tether(from, to, width, color, bright)` joins two ends, each `kit.End { at }` in the world or `kit.at_joint(g.man, "belt", at)`. `p.lamp_held` is `p.lamp_on` for a light that turns with the hand, on a gun. All of them show once the figure's file is there.
- **`orc model assets/fox.glb` first:** it draws the figure, and on a second sheet each clip at 12 moments with the second under each (`--clip Walk` one clip larger), and tells the names of its clips and joints. Look at both sheets. A name that isn't in the file stops the game at the next picture, with those that are: so draw every actor, even one that appears for a moment, and run `orc play`. Use `p.actor_on` for passengers and `p.actor` for the rest. `orc check` finds it before that, where the name stands as plain text in the call. For `stride`, `point` and `stop_point`, run the play. **Every figure needs its line in CREDITS.md**, as every model, picture, font and sound: `- assets/fox.glb: WHO MADE IT, WHERE FROM, LICENCE`.
- **Tell it once in `start` as well,** `play` and `step` with a way: until its first step an actor stands as the file has it at rest, often with its arms out, and looks ahead. A game that begins again with `g = Play.start(..)` shows that for a picture, too.
- `play` goes on where a clip was while that is still fading out, and else begins at its start.
- With no way at all, `kit.Vec3 {}`, it stays turned as it is. It turns round by itself, not at once.
- For steps that keep up by themselves, use `g.fox.stride("Walk", 1.54, 0.8, 0.3)` in place of `play`. From `orc model` take the heights a second, seconds in a round and the second a foot lands. Look at the sheets and pick the same foot in Walk and Run so they stay in step while one fades into the other. With height 0 give metres a second instead. `step` counts the ground covered, even when pushed or slowed. Use `jump_to` for a jump to another place.
- On a bend, `stride` keeps a low sole on its print as far as the leg can reach. It looks for two steps half a round apart, with the other foot down on the second. A long shove can pull a foot off its print.
- **Pace by hand:** `g.fox.pace = speed / (1.54 * 0.7)`. The 1.54 is how fast the clip's feet go, in heights a second: `orc model` tells it for each clip. The 0.7 is how tall the actor is; with 0, which leaves it as large as in its file, take the height there. A clip looks right near the speed it was made for, and like slow motion far below it. It is near for a walk and rougher for a run: look from the side at a play that walks at once, `orc see walk --strip 12 --for 1s --from 0,1,5 --to 0,0.5,0 --lens 25`: the foot that is down has to stay at one place. `pace` counts for `play` and `act`.
- A file without a clip for standing: `stay("Walk", 0.85)` stands as the clip has it at that second. `orc model` names the best second for each clip, one with all feet down. Many walks have none, a leg would hang in the air; then `stay_between("Walk", 0.67, 1.7)` stands halfway between two steps, and `orc model` names those two. With neither of them take a file that has a clip for standing. A clip without a name is called `clip 1`, `clip 2`.
- `play_once("Jump")` plays one time and stays at its end: call it in every step while the jump lasts. After a pause it begins anew; `again("Jump")` begins anew in the middle of it, so call that in one step only.
- **A blow by the rule's own count:** `g.man.act("Slam", g.since)` in every step of the blow, where `since` counts its steps from 0. At step 30 the clip shows what it has at half a second, so set the step in which it hurts by what `orc model` shows there. 0 begins it anew, also in the middle of itself; the same count again holds it. `pace` 0.5 makes it half as fast, for the same blow from somebody twice as large. `play_once` and `again` don't know `pace`.
- **Only an arm, over what the rest does:** `play_on("shoulder.R", "Carry")` until `stop_on("shoulder.R")`. `play_on_once("shoulder.R", "Wave")` goes by itself, and one call is enough. It is that joint and all that hangs on it: take one that the clip moves, for the left arm stands still in a wave of the right. `orc model` tells the uppermost joints that a clip moves; what hangs on them goes along, and may move by itself, too. To trigger sounds or one-time gameplay actions on a limb clip (such as refilling ammo at the end of a reload), check `g.man.passes_on("shoulder.R", "Reload", 1.2, [1.2])` after `step`: it is true in the single step the clip crosses each second, and never after `stop_on`. `g.man.done_once("Jump", 0.6)` and `g.man.done_on_once("shoulder.R", "Reload", 1.2)` tell whether a one-shot clip has reached `long` seconds and stay true until it is restarted, replaced on that joint, or stopped with `stop_on`.
- **Light behind a blade.** Call `p.sweep(g.man, "hand.R", kit.vec3(0.0, 0.0, -0.3), kit.vec3(0.0, 0.0, -1.1), kit.rgb(0xFFE0A8), 1.0)` in `draw`. The two places are the ends of the edge in metres from the joint, in the same axes as `held`. The last number is brightness. The newest body clip gives the path over the last 0.09 seconds at its current speed. Light starts at 5 m/s at the tip and reaches full strength at 9. When the blade slows down, what is already there fades within those 0.09 seconds. Turning or running alone leaves none.
- **What is held** is any thing; `.Model(0)` is the first `.model(..)` of `about`, for figures have a list of their own. It has its place in metres from the joint, by the figure's axes: ahead is -z, its right +x, up +y. With `p.held` these turn with the joint from how it is at rest, so in a figure that rests with its arms out they lean when the arms hang down. With `p.hangs` they turn only as the figure does.
- Somewhere else at once, after a fall or at the start of a round: `g.fox.jump_to(place)`. If the very next `step` has a way, it looks there at once, too; else it turns round as ever when it goes.
- **Moments in a clip (animation events):** after `g.man.step(..)`, `g.man.passes("Strike", 0.9, [0.48])` is true in the single step in which that clip crosses 0.48 s — for the moment a blow lands, a cue, a spark or a sound (not only footsteps, see Sound below). It is a moment, not a window.
- **How long a jump or a blow lasts is the game's own rule,** a number of steps, never the file's: the game doesn't know the file, and goes the same way before it has come. Nor does it know where a hand is. Let shots start from places of its own, and touch things with a `Walker` or a solid of its own, which the figure only follows.
- `g.fox.point("shoulder.R", "hand.R", ball)` turns the arm so the hand points at the ball. It keeps the bend of the elbow. Call again when the ball moves, and `g.fox.stop_point("shoulder.R")` to let go.
- For steps, call `g.fox.ground(floors.view_of())` before `g.fox.step`. It keeps the nearest 32 solids by their bounds. Ramps and other tilted solids count as they lie. For ground that is no solid, such as a hill, add up to four planes with `g.fox.slope(place, up)`. The next `ground` replaces the whole set, so `ground([])` clears it. Call again as the fox moves. Only the picture bends the legs and lowers the hips. Move the actor and check collisions as before.
- To put a hand at a place, use `g.fox.reach("upperarm.L", "hand.L", place)`. Give the joint where the limb starts and the joint at its end. It bends near the middle and stretches softly when the place is too far. With `g.fox.bend("upperarm.L", way)` choose which way the elbow points in the actor's axes (ahead is -z). Zero lets the clip decide.
- To take another actor's hand, give the other actor a unique `reach_id` in the picture, for example `friend.reach_id = .Some(7)`. Before `hero.step`, call `hero.reach_to("shoulder.R", "hand.R", 7, "hand.L", kit.Vec3 {})` and `hero.bend("shoulder.R", kit.vec3(0.0, -1.0, 0.0))`. Draw both with `p.actor` in either order. If the hand you take follows another hand with `reach_on`, that other hand can reach for a third actor too. Each can hold the other's chest. Two hands cannot both drive each other. If the partner or file is missing, the hand follows the clip.
- Start reaching 15 steps before contact. After `hero.stop_reach("shoulder.R")`, keep the partner in the picture for the 15 steps it takes to let go. Wait that long before taking someone else's hand.
- For a shared frame and a single contact, use `let hold = kit.pair(at, way, 24, 53)`. Call `hold.step(paused)` once per step. Begin reaching on step 9. Count only steps that run. `hold.hits()` fires once on step 24 and `hold.holding()` lasts from then until step 53 or `hold.let_go()`. `hold.place(offset)` keeps both offsets in the frame where the pair met.
- To hold a tool in two hands, attach it with `p.held` and use `g.fox.reach_on("upperarm.L", "hand.L", "hand.R", kit.vec3(0.0, 0.0, -0.3))` in the step. The offset is in metres along the same axes as the thing in the right hand. The other hand follows after clips, looks and reaches in the world. The joint it follows must be outside its own arm. The reach stays until `g.fox.stop_reach("upperarm.L")`. Use the joint names from your file.
- **Faces and blendshapes (morph targets):** `g.fox.shape("Smile", 1.0)` sets a target by its name (`orc model` lists `shapes:`; `0.0` is rest, `1.0` full, clamped to `-4..4`), and `g.fox.clear_shape("Smile")` hands it back to the clips or rest from the next step on. Set for the first time, it starts at full weight from that step on (for a soft fade-in, pass a growing number each step); later changes glide smoothly between steps, and `jump_to` leaves shapes alone. Up to 64 active shapes at once (`Actor.odd()` stops more or non-finite weights), and the graphics card draws the 8 strongest targets on each mesh.

### Thousands of walkers

Keep the hero as an actor. For people repeating one walk or idle clip, declare the file as a figure and name the loop. Each pair gets a number starting at zero.

```blood
fn figures() -> Vec<str> { ["guard.glb"] }
fn crowds() -> Vec<(str, str)> { [("guard.glb", "Walk")] }
// in draw, after choosing the camera
let people = [kit.Person { at: w.at, yaw: kit.yaw_of(w.way), phase: w.distance / 1.3 } for w in g.guards]
p.crowd(0, move people)
```

Use the distance one full round of the walk covers in place of 1.3 metres. Offset each phase a little. Give someone who stands still a phase with both feet down. A turn of 0 faces -z. As for an actor, the file faces +z. Set `tall` in metres (default 1.8, including anything carried) and `color` for a tint. Interpolate the place and distance with `p.between` for smooth movement. The game decides where people go, for example with `Ways` and `apart_all`.

Use at most four pairs, one list each per picture, at most 20,000 people in all. Use an opaque figure with one skinned mesh and one part, 6 to 6,000 vertices, at most 2,000 triangles, no morphs. Keep it centred above the origin and use a loop that walks in place. Prefer a few hundred triangles, painted at the corners or with a colour texture. The nearer figures use the full material. The middle and far rings use matte colour and moving normals. Put lamps in the picture separately.

The painter samples each loop sixteen times and makes a sheet of views on the graphics card. Up close, up to 128 people use ordinary actors. Beyond them, the card moves the vertices for up to 1,536 people and blends into two triangles per distant person. How many heights fit in the picture decides where the rings meet. A packed crowd brings the boundaries closer. Only the two nearer rings throw shadows. The far silhouettes look a little wider and brighter and turn in steps. Below a sixty-fourth of the picture height they use the nearest of the sixteen poses. Check the transition at play size, particularly through a telescope. The limits bound work, without guaranteeing a frame rate.

For passers-by on a level street call `kit.bystanders(mut g.people, camera, 2.4, 20.0, g.tick, g.seed)` in `step` with a persistent `Vec<kit.Person>`. This considers one person each step, by index. Someone out of sight behind or far away can reappear outside a side ahead and face inwards. Supply the game's camera, a fixed maximum width divided by height, the reach in metres, a step count and a seed. Keep walking them yourself. For wider screens, mirrors or long visible shadows, check the margin. Use this only for scenery, on clear ground, away from walls. See `kit/example/march` in the engine checkout.

## Knocks

Keep one `kit.Knocks.new()` in the game. Call `step` once per game step, even in silence. Give it the strongest hit of each body, with a stable number, a world position, the speed into the surface in metres per second and the mass in kilograms.

```blood
g.knocks.step()
for hit in g.heap.hits {
    if g.knocks.hit(hit.part, hit.at, hit.speed, 1.5) is .Some(how) {
        s.play(.Hit, kit.How { who: .Some(hit.part), ..how })
    }
}
```

Use the sound of the material. An optional fifth argument to `hit` gives its length in seconds (0.19 by default). Heavy things sound lower and ring longer, up to 1.5 kg. A speed below 0.33 m/s or a bad number gives `.None`. For 120 ms the same body needs a 30% louder hit to sound again. The second knock sounds at 80% and the third at 64%. After three, a hit must be at least 30% louder than every hit still in that window. It sounds at its full level. Give `play` the body's number so different bodies can be heard in the same step.

## Sound
`step` has a third argument, `mut s: kit.Sound`. One line where it happens:
```blood
s.play(.Pass, kit.How {})                                           // once, in the step in which it begins
s.play(.Hit, kit.How { loud: 0.8, at: .Some(rock), reach: 200.0 })  // at a place in the world, heard 200 m far
s.hold(.Engine, kit.How { loud: 0.5, pitch: 0.7 + speed / 60.0 })   // a loop: in EVERY step in which it is to be heard
```
- Once: `Boost`, `Pass`, `Near` (something just missed), `Hit`, `Break`, `Win`, `Lose`, `Step`, `Jump`, `Land`, `Click`. Loops: `Engine`, `Wind`, `Sea`.
- **`play` belongs behind a condition that is true for one step**: `if hero.steer.jumped { .. }`, a count that has just grown, or for a landing `if !stood && hero.on_ground() { .. }` with `let stood = hero.on_ground()` before `hero.step`. Without one it sounds sixty times a second.
- Footsteps: `orc model` says for each clip when a foot comes down, in seconds of the clip. After `g.man.step(..)`: `if g.man.passes("Walk", 0.8, [0.3, 0.7]) { s.play(.Step, kit.How { at: .Some(g.at) }) }`; the 0.8 is how long the clip is. Whoever stops sets a foot down, too, and no clip passes there: one quieter `.Step` in the step in which the walk ends. A play only counts sounds, so look at one of these moments: `orc see win --at 7.6s`, or a strip from there, `--strip 12 --at 7.6s --for 1s`.
- For a motor behind a wall, take the camera's place as `ear` (`let ear = g.eye.seen(1.0).at` for a follow camera). Call `s.hold(.Engine, kit.heard(ear, at, walls, open).from(kit.How { loud: 0.6 }))` every step. One ray decides. Give it the walls and shut doors. Leave out posts and furniture, and the motor's own box or it will muffle itself. As `open` goes from 0 to 1, a nearby door lets through 30 to 60 percent of the level and raises the cutoff from 700 to 2600 Hz. A clear ray leaves the sound alone. The page glides between steps.
- To stop a sound early, give its source a number. Start it with `s.play(.Hit, kit.How { who: .Some(7) })`. Later, `s.hush(7)` fades out all earlier plays with that number, even in the same step. Other sources, notes and loops keep going.
- Several loops of one name: give each a number, `who: .Some(k)`. Without it hold them in the same order each step, the lasting ones first: the page tells them apart by it.
- The same sound twice in a step is heard once, the louder one, unless each has a `who` of its own. Each `s.note` is heard. More than 64 in a step is a fault.
- Hand it on as `mut s` where a part of the game asks by itself. It never changes a play.
- `about` changes one, `.retune(.Hit, kit.Tone { like: .Hit, pitch: 0.8, body: 0.9 })`, or adds one, `.sound("gate", kit.Tone { like: .Pass, bright: 0.8 })`, which is then `.Own(0)`. `like` has to be said each time, and a loop stays a loop. A `Tone` has `pitch`, `long`, `bright`, `body`, `rough`, `room` and `seed`.
- **Files of your own**, .wav or .mp3 below `assets/`: `.sound_file("gate", "gate.wav")`, and for a loop `.loop_file("rain", "rain.wav")`. They are `.Own(k)` too, counted together with `.sound(..)` in the order in which they stand. Take a .wav for loops: many an .mp3 begins with a short silence. A long loop such as music is too big for that, so give an .mp3 a tenth of a second more before (its end) and behind (its beginning), and say which part goes round: `.loop_part("music", "music.mp3", 0.12, 55.38)`, from 0.12 s on, 55.38 s long. ffmpeg makes such a file from a loop of 55.38 s: `ffmpeg -stream_loop 2 -i loop.wav -ss 55.26 -t 55.62 -c:a libmp3lame -q:a 2 music.mp3`. Hold music in every step, on the title and after the end too, with a small `loud`. One piece is enough: a minute in stereo takes 23 MB of memory, and two parts of one file take it twice. A file sounds the same each time, so give steps from one a `pitch` of their own. **Each needs its line in CREDITS.md** before `orc publish` takes the game: `- assets/rain.wav: WHO MADE IT, WHERE FROM, LICENCE`. If you don't know, don't guess: ask whoever brought the file, or take it out.
- **Sounds of your own out of numbers** (`recipe.blood`), for whatever the kit's don't have:
  ```blood
  .recipe("motor", kit.loop_of(2.0).hum(kit.Hum { hz: 58.0, rich: 0.75 }).rush(kit.Rush { hz: 260.0, beat: 58.0 }))
  .recipe("spit", kit.once(0.07).grains(kit.Grains { many: 7, over: 0.035, hz: 1800.0, to: 6500.0, long: 0.007, noise: 0.75 }))
  ```
  `kit.once(seconds)` is played, `kit.loop_of(seconds)` is held and has no seam. Lay over each other: `slide` (a tone that glides), `air` (a burst of noise), `strike` (wood, metal, stone, glass, a string), `grains` (up to 20,000 tiny ones), and what goes on: `hum` and `rush`. All come out equally loud, `.loud(0.5)` goes from there. A deep one needs fewer numbers: `.rate(.Half)` with nothing above 5000 Hz, `.rate(.Quarter)` above 2000. They are `.Own(k)` as well, counted with the others. Things that fall, boil or roll are hundreds of tiny ones, never one long noise: that sounds like a leaking pipe.
- **A sound that answers the game:** hold it and let its numbers follow, in every step. Nothing jumps, the page glides. `below` and `above` (Hz) take away the bright or the dark, `ring` lets one pitch ring out (a bowl that fills: `ring: 260.0 * (5.0f32).pow(full)`), `side` is left and right, `fade_in` and `fade_out` are seconds. A motor is two sounds, its hum by its speed and its breath by its load:
  ```blood
  s.hold(.Own(MOTOR), kit.How { loud: 0.4, pitch: 0.75 + 1.9 * turns, below: 500.0 + 3500.0 * turns })
  s.hold(.Own(LOAD), kit.How { loud: 0.45 * load, pitch: 0.75 + 1.9 * turns, below: 900.0 + 8000.0 * load })
  ```
- **Many small ones:** `s.scatter(.Own(SPIT), 2.0 + 24.0 * heat, kit.How { loud: 0.4 }, kit.Spread { pitch: 0.6, loud: 0.8, side: 0.3 })` in every step strews so many a second (240 at most), unevenly, and the same in every play.
- **Music:** `s.note` is heard each time, as high as it says, and keeps the beat however unevenly pictures come. `kit.tempo(92.0, 4)` says when: 92 beats a minute, four parts each. In every step `if g.tempo.step() is .Some(t) { if t.part == 0 { s.note(.Own(BASS), kit.How { late: t.late, pitch: kit.semitones(-5.0), loud: kit.decibels(-12.0), long: 0.4 }) } }`. `t` has `bar`, `beat`, `part`, `count` and `late`. Let it follow the game: more instruments when more goes on, another speed. `.preload` the instruments, or the first notes are missing. `late` (seconds, up to 0.1) is also for what happens between two steps. `kit.semitones` is how much higher; `kit.decibels` is how loud.
- The whole of it in one file, with a motor, a pan, a bowl and a band: `live-sound.blood` among the examples of the skill `orc-blood`.
- **A signal in a crowd.** In `about`, give a one-shot sound priority with `.priority("bell", 2)`. At 24 voices, dialogue comes first, then higher priorities (0 to 255, default 0), then louder sounds. Priority counts only above 0.02 loudness after distance falloff. A tie goes to the newer sound. Loops take none of these places.
- **Muffled sound.** In each step under water, call `s.muffle(.Sfx, 650.0)` and `s.muffle(.Ambient, 500.0)` to soften high sounds and keep speech clear. The cutoff is in Hz, from 200 to 20000. The last call per channel counts. Leave it out to open the channel again.
- **Mixer channels, speech priority and ducking:** assign any sound in `about` with `.channel("music", .Music)`, `.channel("radio", .Dialogue)` or `.channel("rain", .Ambient)` (default `.Sfx`; works for kit sounds too, in any order). Set a channel's loudness in `step` with `s.mix(.Music, g.music)` (`0.0` to `1.0`): like `hold`, it applies to the step that calls it, and a step without one means `1.0`, so restarting a game leaves no channel turned down. A slider from 0 to 1 sounds even in equal steps, and is really silent at 0: `s.mix(.Music, if k == 0.0 { 0.0 } else { kit.decibels(-40.0 * (1.0 - k)) })`. Named mixes fade together with `kit.MixFade`. Keep `mix: kit.mix_fade(CALM)` on the game, and in every step, also while paused:
  ```blood
  const CALM: kit.MixScene = kit.MixScene { music: 0.4 }
  const FIGHT: kit.MixScene = kit.MixScene { ambient: 0.2 }
  const PAUSED: kit.MixScene = kit.MixScene { sfx: 0.0, dialogue: 0.0, ambient: 0.0 }
  let _ = g.mix.go(if g.paused { PAUSED } else if g.fight { FIGHT } else { CALM }, 45)
  g.mix.step(mut s)
  ```
  A change halfway goes on from what one hears, without a jump. A step without `g.mix.step` leaves every channel at 1, as a step without `s.mix` does. `s.mix` after `g.mix.step` is the call that counts. Voices on `.Dialogue` are never cut off by other channels at the 24-voice cap, and while any `.Dialogue` voice is audible (`level * dialogue_mix > 0.02`), `music` and `ambient` smoothly step back and recover once speech ends, identically in live playback and `orc see --film --sound`.
- The host sees to the rest: in the built-in browser runner, sound begins with the first key or click, is asked to be heard on an iPhone also with its switch on silent (never tried on a real one), a hidden page is silent, and M mutes once the game has asked for a sound, unless it uses M itself. For a critical cue that must not be dropped if it decodes late (such as spoken dialogue from a file), add `.preload("radio")` in `about`: the host loads and reads it behind the loading page. Keep preloaded sounds few so first load stays fast. On a live page, `window.orcSound.stats()` counts requested, started, late-dropped and unavailable cues.
- **You can't hear it, so measure it:** `orc sound` lists every sound with its length, loudness and tones and finds faults, `orc sound hit` also draws it, and `orc check` makes them all once. In a play: `expect sound.hit >= 1`.

## Flight and zoom

Use `kit.scope(70.0, 16.0)` for a lens that narrows over ten steps. Pass the result of `breath.step(hold)` as `steady`. The sway settles and returns over ten steps. Aim from the eyes after they move.

```blood
let (x, y) = sight.step(aiming, steady, i.now.look_x, i.now.look_y)
eyes.lens = sight.lens
eyes.step(hero, x, y, level)
```

Start a moving shot with `kit.projectile(at, velocity, radius)`. Call `shot.step(wind, level)` or `shot.step_on(wind, level, land)` until it hits or runs out of life. Let it begin in the open, at the eyes rather than at a muzzle that may stick in a wall: with a radius it leaves a solid it begins in. Wind is in metres per second. Draw at `shot.seen(p.between)`.

## Guided flight

Keep a `kit.LockOn {}` and stable target indices. A new candidate starts the timer. Losing sight drains it. In `step`:

```blood
let locked = g.lock.step(aim, targets, level)
if fire && locked is .Some(id) {
    g.shots.push(kit.missile(muzzle, aim.way, 24.0, 2.0, id))
}
for shot in mut g.shots {
    let goal: Option<kit.Vec3> = if shot.target < targets.len() { .Some(targets[shot.target]) } else { .None }
    if shot.step(goal, level, 0.1) is .Some(hit) { g.blast = .Some(hit.at) }
}
```

Pass `.None` for straight flight. Remove inactive shots after handling impacts and fuel expiry. In `draw`, use `seen_at`, `seen_turn` and `p.trail(shot.trail, 0.1, ink, 1.0)`.

## What things say of themselves
`orc sense` tells in words what the player has before them, in every game. It knows a thing by the name of its file (`birch_a.glb` is a birch) and a shape of your own by `mesh.called("bridge")` in `meshes`. A box is only a box to it. What a thing is, what state it is in and what one can do with it, only the game can say:

```blood
fn senses(g: Self, mut s: kit.Senses) {
    s.me(g.hero.at, g.eye.yaw)
    let door = kit.sensed("cellar door", DOOR, 2.0).is_now(if g.open { "open" } else { "closed" })
    s.thing(if g.key { door.can("open", USE, 1.5) } else { door.cannot("open", USE, 1.5, "a key") })
    s.thing(kit.sensed("loose stone", STONE, 0.4).hidden())
}
```

Then `orc sense walk --do "open cellar door"` walks there, turns to it, presses the key of `USE` and says what changed.

- `s.me(feet, yaw)` says where the player stands and looks. Without it the camera counts, so a game whose camera goes round the hero needs it, or `go` measures from the camera.
- **Never say more than the player could know.** A locked door is "closed" until somebody has tried it. What they aren't to know gets `.hidden()`: only `orc sense --all` tells it, for tests. A secret drawn with the same model file as others is called like them, so nothing marks it.
- `at` is the foot of the thing, where it is drawn. Each name is there once: "left lever", "right lever".
- The verb is one word, and the last number is from how near it works, in metres: over the floor, and up or down only what is missing between feet and eyes, foot and top. So a bell on a gallery is out of reach. Use the same rule in `step`, best in one function that both ask, or the text says what isn't so.
- Say what matters for the rules, and not each stone. Nobody asks in a step or for a picture, so it costs a player nothing, and it can't change the game.
- It is for whoever builds and tests the game. For somebody IN the game who sees and hears, take `kit.Eyes` and `kit.Noise` in `sense.blood`.
- Glass, crowds, signs, marks on things, what a monitor shows and what has a painter of its own aren't told. `orc sense` says so each time under "Not sure here". Figures are as their joints bend them, and leaves let through what one sees between them. Only where no drawing shows a figure, as in a crowd, it counts as a slim box, and only where a model's picture can't be read its leaves count as closed: then it says of what stands behind a bush "at most 60 % of it behind birch, not sure".


## Looks
A game fills `kit.Picture` and never paints. What it gets without asking: sunlight with soft shadows (`engine/sun`), automatic half-resolution screen-space ambient occlusion / SSAO (`engine/lens`: darkens corners, folds and the ground under things in ambient and diffuse lamp light, and to a lesser extent direct sunlight; off on low and on the two lowest steps of medium), the sky mirrored in what is smooth, light that may be brighter than white with a tone curve that brings it to the screen, glow around whatever is bright, clouds, worn edges on boxes and cylinders, a little unevenness in every plain colour, smooth edges. So leave out painted shadows and stand-in lights, and don't fill large surfaces with full-strength or pure white colours: `0xE9E4D8` looks better than `0xFFFFFF`.

**Models.** Name them in `about`: `kit.about("Moon Race").model("ship.glb").model("ring.glb")`, files below `assets/`, and draw them with `p.add(kit.Thing { shape: .Model(0), at, turn })`. `color` tints a model, `size` stretches it. A file that is missing or broken stops the game with its name. `orc publish` takes the game only with a line in CREDITS.md for each file, and `orc check` prints the line to write: `- assets/ship.glb: WHO MADE IT, WHERE FROM, LICENCE`.
- With many models or sounds (some hundreds), split the fluent chain every ~200 calls (`let a = kit.about("Game").model(..)` then `a = a.model(..)`) or use `.add_models(["a.glb", "b.glb"])`, so Blood does not hit its expression nesting ceiling. Positional `.Model(n)` and `.Own(n)` indices stay the same.
- **Large games begin sooner** when what isn't needed at once comes while one plays: `.later(["cave.glb", "troll.glb"])` in `about`, models and figures by their files, the soonest needed first. All others are waited for before the first picture, as without it. Is one needed before it is here, the game stands still until it is, says "Loading", and goes on where it was: there is never a hole in the picture, and a play comes out the same. It only helps when `draw` leaves out what is far away or in another room, for a picture waits for every model it holds, also for one behind the camera. Numbers stay as they are. With `orc_spare` from the starter in `game/web.blood`, `orc check` suggests a list when the first picture leaves at least 10 MB unused. Check the order against your own route. `orc publish` reports the packed startup size beside the full folder size.
- Metres, +y up, **front to -z**, the origin where the game puts it: the foot of a tree, the middle of a ship. glTF 2.0 in one `.glb`, triangles with indices and normals.
- One file is one stiff thing, except a figure. What moves by itself, such as a wheel, is a file of its own with its pivot in the origin.
- Materials with colour, metal, roughness and emission; colours in the corners multiply the material's. Emission 1 in the file is 4 here, so it glows.
- Pictures inside the file, PNG or JPEG: colour, normal, roughness and metal (closed-in places in red), emission. Up to 512, 1024 and 2048 a side are shown on low, medium and high. Closed-in places are read from that same picture, not from one of their own. They are decoded on another thread; until then the material's plain colour stands there.
- Refused with a reason: node matrices, compressed meshes, cameras, lights, every extension but `KHR_materials_specular`. A file with bones stands stiff as a model; what is to move with them is a figure.
- **Bending the view.** Say `fn refracts() -> bool { true }` in `impl kit.Game`. Set `refract: 0.35` on a `kit.Thing` to give it the look of thin glass, like a bubble. Use a curve or tilt the pane to see the bend. From 0 (ordinary finish) to 1 (strongest). This replaces the material with tinted glass that reflects the sky and casts no shadow. For a magnifier use `p.warp(kit.Warp { kind: .Lens, at: spot, radius: 0.2, strength: 0.8 })`. For rising hot air use `.Heat` (the default), `tall: 2.0` and `speed` in cycles a second (1.8 by default, a fifth as fast with `p.calm`). Keep `speed` steady. Changing it changes the phase for all the time since the game started. The nearest 64 visible patches face the camera. Equally distant patches draw in picture order. `strength` and `refract` stay in 0..1. All use one copy of the lit picture, so the nearer glass hides another refracting pane behind it. Next to something that stands in front of the glass, what is seen through it can jump. Wet floors and mirrors leave refracting glass out. Smoke, sparks and ordinary glass are drawn afterwards and appear in front, even when behind the heat. To prepare the shaders before play, put glass or a warp in the first picture, even out of view.
- **Glass:** a material with `alphaMode` `BLEND`; its alpha says how much it covers, 0.15 for clear glass and 0.6 for dark. One sees what is behind it, and it mirrors the sky, most at a flat angle. Use one thin layer facing outwards, roughness near 0.05. Panes are drawn farthest first by the middle of each mesh. Give overlapping panes separate things. The triangles within one mesh keep their order. A material with `MASK` cuts holes wherever texture, vertex and material alpha multiplied together fall below `alphaCutoff` (0.5 by default), including in shadows. A sheet with `doubleSided: true` shows both sides, each lit from its own side.
- As a rule up to 15,000 triangles for the hero, 3,000 for a thing, 500 for what stands there a hundred times, 150,000 in a picture, each counted once. The number that `orc check` tells is up to four times as large, because shadows draw everything again. All copies of one model are one draw for each material with pictures, and one for all the others together.

**Figures** (how to move one stands above) have the same light, shadows and materials as models, with these differences:
- Files of others do as they are: any units, for `tall` in metres sets the size, and the feet stand on the actor's place. The front in the file is +z, as glTF has it, and not -z as for a model; `front` on the actor is for files made another way: `orc model` reads it from the feet and gives the line to write, for example `fox.front = kit.vec3(0.0, 0.0, -1.0)`. Without it such a figure walks backwards.
- Glass (`BLEND`) is painted with other panes, ordered by the middle of the pose. Use it for visors and lenses. Figures also show holes with `MASK`. Both sides of every triangle are drawn, and `doubleSided` turns the normal towards the side you see.
- For a blow from the front, call `a.jolt("chest", kit.RIGHT, 0.35, 14)` before `step`. The chest and its children lean back. A negative angle about `kit.RIGHT` bows them forward. A positive angle about `kit.AHEAD` tips them to the actor's right. The hit peaks on that step and fades over the next 14. Use up to 16 joints, ±1.4 radians and 1 to 180 steps. Another hit on a joint replaces its turn. A seventeenth joint waits for a new hit after one of the first 16 has settled.
- In `draw`, `p.sign_on(a, "hand.R", kit.Sign { at: kit.UP.times(0.08), text: "12" })` puts the sign on the hand, with the axes of `held`. Joint signs wholly outside the picture do not count towards the limit. It faces the actor. To face out, set `turn: kit.turn_about(kit.UP, std.f32.PI)` on the sign.
- `a.hide("Hat")` hides every part using that material. `a.hide_camera("Head")` keeps its shadow. `a.show_part("Head")` restores it. `a.tint_part("Coat", kit.rgb(0xff8040))` multiplies the figure's colour on that material until `a.clear_tint("Coat")`. Each list holds 16 names. When full, it ignores new names until you clear one. `a.opacity = 0.25` draws a translucent cloak with the glass. Like glass, a translucent figure stays out of live monitors, wall mirrors and wet floor reflections, even at `opacity = 0.99`. Inner and back faces show through it. The shadow stays solid until the figure disappears at 0.001. Set `a.casts = false` to drop it sooner. What the figure holds stays visible. Hiding a material also turns off its light. Tinting it colours the light it gives. Hidden parts do not count towards the triangles in `orc see --inspect`.
- A figure gives off less light as its opacity falls. Set `a.lights = false` to keep the figure glowing without lighting its surroundings.
- `color` tints the whole figure, `glow` is for its glowing parts as in a model, and what glows lights what is near it.
- What a hand holds is a thing like any other, with its own size in metres.
- However many figures there are of one file, visible neighbours share a draw for each solid part with one material. Each figure is posed anew in every picture, so a crowd costs the processor and not only the graphics card. Small ones, lower than about 7 % of the picture, share a pose if they only play the same clip at the same moment: a far crowd costs less than half.

**Marks on solids.** Say `fn decals() -> bool { true }` in `impl kit.Game`, then try `p.decal(kit.Decal { at: kit.Vec3 {}, kind: .Footprint, size: kit.vec3(0.22, 0.25, 0.34), color: kit.rgb(0x453224) })`. The box projects onto opaque surfaces inside it. Splashes, footprints, treads and puddles fade on steep sides. Give the whole width, depth of projection and length in metres. A side of zero or less leaves no mark. Neither does one that has faded away, and one outside the picture costs next to nothing. A wet floor doesn't mirror marks. Turn its up towards the surface normal with `turn`. Keep the depth small to avoid marking the other side of a wall. A mark still shows with the eye inside the box. Only the sun and sky light a mark, so it can look almost black in a room lit by lamps. The box marks figures too, so keep it shallow where people walk.

Choose `.Splat`, `.Footprint`, `.Tread`, `.Scorch`, `.Crack` or `.Puddle`. Set `seed` for variation and `fade` from 1 to 0 as a mark wears away. Keep and age marks in the game. Draw at most 2048 per picture, oldest first. To avoid a pause when the first mark appears, put one out of sight in the opening picture.

**Surfaces** of a thing without a file: `rough` (0 a mirror, 1 chalk), `metal`, and `glow` (1 is as bright as white in the sun, from 3 on it spills over). In a model `glow` is for its glowing parts: 0 as made, 1 twice as bright, -1 off. `casts: false` for what throws no shadow, such as a flame. `shaded: false` for what no shadow of others falls on: clouds made as a shape, for with sharp shadows on it a sea of clouds looks like snow. A coloured glow keeps its colour up to about 2; then it gets paler, as a real light does, and with 6 red is pink. 0.5 to 1 for a sign or a stone that shines, 1.4 to 2 for embers and lamps, 3 and more for what is to dazzle.

**Many small round things:** a `p.ball` has 224, 960 or 2,208 triangles on low, medium and high. For a hundred apples put `kit.ball_mesh(10)` into `meshes` and draw it as `.Own(0)`: 80 triangles each.

**What it is made of:** `stuff` on a thing, or `p.of(.Stone)` right after `p.box(..)` and the like: `Stone`, `Brick`, `Tile`, `Wood`, `Metal`, `Rust`, `Sand`, `Earth`, `Grass`, `Snow`, `Cloth`, `Limestone` (pale and even, for paving and columns; also by the name sandstone), `Leaves` (treetops, bushes, hedges: green all round, while `Grass` is ground, green on top and earth on its sides). Cracks, joints, boards and scratches are worked out in metres; `color` stays the colour. In a model the material's name does it: anything with `stone`, `brick`, `wood`, `rust`, `steel` and so on in it, as long as the material has no pictures. On the low level the finest layers and the relief are left out. A `match` over `kit.Stuff` should have a line `_ => ..`: later versions bring more names.

`Limestone` and `Leaves` are more than that: the engine brings real pictures of them, made with Bloodshot, and lays them on every box, ball, column, own shape and material of that name, two metres and one metre large, without a seam. There is nothing to load or to name. Equal things side by side show the same spots; `seed: 1`, `seed: 2` and so on give each another part of the picture, so keep the number with the thing. `p.pictured = false` brings the worked-out patterns back.

**Harm:** what has happened to a thing: burnt, wet, frozen. The game says once that it uses it, in `impl kit.Game` like `figures`, and sets it anew in every `draw`, from numbers that it keeps:
```blood
fn harms() -> bool { true }
// in draw
p.add(kit.Thing { shape: .Model(0), at, harm: kit.Harm { burnt: g.burnt, embers: g.embers, from: kit.vec3(0.0, -0.5, 0.0), reach: 1.2 } })
```
- `burnt` goes from 0 over brown and black to charcoal at 1, from the place `from` as far as `reach` metres, both in the thing's own axes. Leave `reach` out and it burns everywhere at once. A fire that spreads has a `reach` that grows from 0.01: `reach: std.f32.max(0.01, g.fire_age * 0.4)`. Below 0 nothing burns yet, and 0 is everywhere. `embers` lets what is burnt glow. It lights nothing: put a `kit.Lamp` beside it, and flames and smoke as sprites.
- `wet` from 0 to 1 soaks into wood and hide, runs down in the grain and hangs in drops on metal and tusk; `frost` from 0 to 1 begins on edges, on tips and on what looks up. Rain that puts out a fire: `embers` down while `wet` goes up.
- **Name the materials** of a model: wood, iron or steel, hide or leather or cord, tusk or bone or horn, reed or straw, stone or clay. Each burns in its own way. Without a name, what the file says is metal takes it as metal and all else as wood, whose grain runs upwards in the file. In a material without any picture only the names of `stuff` count (wood, metal, stone, cloth and so on); hide and tusk burn like wood there.
- It is the look alone. Nothing spreads by itself, nothing in the game changes, and figures, glass and cutouts don't take it.
- Its shaders are begun with the first picture, behind the loading screen, and made beside the game, so the game doesn't wait for them when the first thing burns. In the first second or two a thing may still be drawn unharmed; what the very first picture shows harmed is waited for. Without `harms` a game has nothing of all this to load, and a thing with `harm` is an error that says what to write. What a figure holds is drawn unharmed then, without that error.
- With `p.painted_light` it is lit like everything else. Leaves of trees with seasons don't take it.
- One picture shows at most about 4,000 harmed parts; more than that are drawn unharmed. A model has a part for each material with pictures.

**Plants:** a hedge that is only a box with a pattern has the outline of a box. Make a rough body and grow leaves on it, both in `meshes`: `let body = ..` and `kit.leaves_on(body, kit.Leaf { long: 0.25, many: 60.0 }, 7)`. Draw the body with `stuff: .Leaves` in a dark green, the leaves at the same place with `stuff: .Leaves`, `thin: true`, `color: kit.rgb(0xFFFFFF)` and `casts: false`: the body throws the shadow, and the sun shines through the leaves. `kit.ivy_along(mut m, path, out, leaf, seed)` grows ivy along a wall, `kit.tuft(..)` grass in a joint or on a meadow. A leaf is two triangles (`fine: true` makes it four, rounder, for what stands right in front of the camera), and one call grows at most 200,000 of them. So make a second mesh for what is far away, with leaves twice as long and a fifth as many, and make a long hedge out of several pieces, so that those out of sight cost less.

**Weather.** Start with `let sky = kit.weather(seed)`. Set `sky.set(.Storm, kit.steps_of(15.0))` once and call `sky.step()` every step. `sky.thunder` lasts one step. Use `.Clear`, `.Overcast`, `.Rain`, `.Storm`, `.Snow` or `.Blizzard`. In draw, after daylight and the camera, use `let at = p.camera.at` and `sky.apply(mut p, at)`. Set `sky.ground_level` to the height of the floor. `apply` keeps a wet floor and wind already set. Clouds dim the sun and stars and soften shadows. Over a painted sky set `p.painted.mix = 1.0 - sky.cloudy`, or one sees neither the clouds nor the lightning. Calm pictures have fewer drops or flakes and no flash. Rain and snow fall through roofs, so indoors skip `apply` or set `rain` and `snow` to zero on a copy. From the first drops a wet floor costs what the section 'What these two cost' describes.

For rain alone use `p.precipitation(seed, .Rain, at, kit.vec3(16.0, 10.0, 16.0), 400, sky.wind, kit.rgb(0xBECFE0))`. The box may follow the camera.

**Wind:** `p.wind = kit.Wind { way: kit.vec3(0.9, 0.0, -0.4), strong: 0.6 }` lets gusts run through everything that has a `sway`: so many metres its loosest twig goes when `strong` is 1. 0.1 to 0.15 for grass and ferns, 0.25 for an oak, 0.6 for a birch. Shadows of the sun and of lamps sway along. What sways little sways fast, as on real plants: grass 1.4 times a second, a tree with 0.25 half as often, one with 0.5 every three and a half seconds. Each plant and each branch has a time of its own, and the graphics card works it out, not the game. Which part moves how much stands in the shape:
- `kit.tuft(..)` says it by itself. `kit.leaves_on(..)` and `kit.ivy_along(..)` don't: they stand still.
- An own shape: `m.blown(corner, bend, loose, cluster, flutter)`. `bend` is how far the corner goes along when the whole plant leans, 0 at the ground and 1 at the farthest tip. `loose` is how much it swings with its own branch, 0 where that leaves the trunk; `cluster` is the branch's number, below 64. `flutter` is for the tips of leaves. All but the number go from 0 to 1.
- A model **without pictures**: `TEXCOORD_0.x` is `bend`, `TEXCOORD_0.y` the cluster's number plus `loose` (up to 0.98), and the fourth of `COLOR_0` is 1 minus `flutter`. What hangs on something shares at least one corner with it exactly: the same place, and the same bend, looseness, cluster and flutter. A leaf that begins in the middle of a twig's triangle moves otherwise than the twig does there, and slips off it. With pictures it says the first two in `TEXCOORD_1`, its leaves flutter by themselves, and one that shines stands still.
- Leaves in a model: a material called `thin_leaves` lets the sun through and gets no pattern.
- The game asks how strong it blows somewhere: `wind.at(place, p.time)`, for the sound of it or for leaves that fly. It never changes the rules by itself.

**Trees and seasons:** `orc make` grows trees out of numbers (`docs/models.md`, "A tree"). One number from 0 to 1 is their year: 0 midwinter, 0.25 buds, 0.5 summer, 0.8 the height of autumn, 1 is 0 again.
```blood
p.add(kit.Thing { shape: .Model(OAK), at: oak.at, sway: 0.25, season: g.season })
let trees = [kit.Shed { at: oak.at, reach: 7.5, low: 2.5, high: 12.0, season: g.season }]     // where leaves come from
p.leaves_fall(g.seed, trees, kit.Thing { shape: .Model(LEAF), at: kit.Vec3 {} }, 300, { (x: f32, z: f32) -> f32 => g.height(x, z) })
p.leaves_lie(g.seed, trees, kit.Thing { shape: .Model(LITTER), at: kit.Vec3 {} }, 300, { (x: f32, z: f32) -> f32 => g.height(x, z) })
```
- Leaves turn one by one, the outer and upper ones first, come loose, turn and drift with the wind down to the ground, more of them when a gust goes through the crown. Under the tree a carpet grows, and in spring it is gone. All of it is worked out from `season`, `p.time` and the seed: the same play gives the same leaves, and nothing has to be kept.
- Name all three files in `about`, `.model("oak.glb").model("oak_leaf.glb").model("oak_litter.glb")`, and give each its line in CREDITS.md. Without `p.wind = kit.Wind { strong: 0.5 }` nothing sways, and leaves fall straight.
- Only the tree gets `season`. The leaf and the patch are autumn's already.
- `season` is yours to move: a day a minute, one step for each level, or a place on the way. Move it slowly, a whole year in 20 seconds at the fastest. A thing that says nothing of it has summer, 0.5, and is what it always was.
- The last numbers of both calls are the most leaves and patches in one picture. Trees further away than 48 metres shed none. Give all trees that shed in one list.
- `rich` in `Shed` is how richly a tree sheds. 1, as one of a wood, is what it has without it. An oak that stands alone in a meadow looks thin so: give it `rich: 12.0` and let both calls have more, 1500 say. That is up to twelve times the leaves in the air and up to four times the carpet.
- A file may have several forms of the same thing, one of them shown by distance: mesh nodes called `form_0`, `form_28` and `form_70`, from so many metres on. Trees have them already, and any other model may. A thing twice as large changes twice as far away.

**Shadows while one walks:** how far the sharpest shadows reach is chosen by what stands near, in big steps, and in a wood one would see them change. `p.shadow_reach = 14.0` holds it, metres, 4 to 64.

**Old stone:** `stuff: .Limestone` with `old: true` (or `p.old()` after `p.of(.Limestone)`) is pale stone that has stood outside for long, with rain streaks, lichen, dirt in its corners and moss on what looks up. Without `old` it is the same stone, kept clean. Old limestone is worked out by the shader and asks for no picture.

**Old and worn:** a room or a street looks lived in, with nothing to download:

```blood
fn wears() -> bool { true }                                    // once, in the game's `impl kit.Game`: without it a game carries nothing of this
p.wear = .Some(kit.worn(0.6))                                  // everything that is made of a stuff: 0 new, 0.3 used, 0.6 old, 1 a ruin
p.add(kit.Thing { .., stuff: .Brick, wear: .Some(kit.worn(0.9)) })     // one thing by itself; kit.worn(0.0) stays new in an old room
```

- Where it comes from, each 0 to 1: `kit.Wear { age: 0.7, rain: 0.8, touch: 0.3, damp: 0.6, knocks: 0.5 }`. `rain` runs down below ledges, sills and tops and brings moss, so take little of it inside; `touch` is hands and feet; `damp` climbs from the ground; `knocks` break edges and corners.
- It follows the shape. So build it: a sill as a box that stands out of the wall, a coping on top, bolts as small cylinders on a plate. The kit sees what touches what (boxes, cylinders, planes), puts dirt in the seams, streaks below what stands out, rust round the bolts, and leaves the joints alone where a wall is made of several boxes in one plane. Edges of boxes that stand free really break away, 7.5 cm at most, and one sees what stands behind: a hollow wall needs a core. Only the picture does that: shadows and collisions stay as they are. Metal and cloth keep their outline. Each side of a thing knows of seven others at most, the largest: put twenty bolts on two plates rather than on one.
- Each `stuff` ages in its own way: `.Brick` loses mortar and corners, `.Stone` and `.Limestone` chip, crack and grow lichen, `.Metal` and `.Rust` rust from edges, seams and bolts (with `metal: 0.0` it is painted and the paint comes off), `.Tile` cracks, `.Cloth` fades, `.Plain` is paint that flakes. `.Wood` greys and splits along its grain; it is the weakest of them and looks best at low amounts (up to about 0.4) and from some distance. Earth, sand, grass, snow and leaves don't age.
- `.Plaster` is a wall of plaster in the thing's `color`. New it is smooth; old it comes off in plates with a thickness and shows the brick behind.
- Things of the same size and `seed` have the same spots: give each stone and each board of a row its own `seed`.
- Plain stone and old stone look different: plain `.Stone` has large dark cracks, and old stone is rough and has none of them, from the smallest age on. So where both stand side by side give the plain one a small age too, such as `wear: .Some(kit.worn(0.2))`, and let a wall that grows old slowly begin there and not at 0.
- What it costs: on the low and the medium level what boxes show is drawn once and kept on the card, 32 MB at most (16 on the low level), so build rooms of boxes there. The first picture is finished behind the loading page, so loading takes longer: on the card named below it came after 0.87 seconds instead of 0.70 on medium, after 0.79 instead of 0.70 on low, and no later on high. Those were games opened before; a first visit takes longer. Later it comes in small portions: after a quick turn, when a new place comes into view, or when one steps straight back from a wall, it can be a little soft for a moment, and what turns old in the middle of the game does so in about a second. So does everything old that comes right after a picture without anything old in it, such as a saved game loaded from a menu, or an old room behind the door of a new one: for a moment it stands there new. On the low level 16 MB are too little for a whole room in view: its walls stay clearly soft. Measured on a Radeon 610M, a small card built into a desktop's processor, at 1920x1080, on a walk through an old room beside the same walk with everything new: on medium about 1.1 ms more for a picture in the middle and 2.8 ms in the worst of 2,400, on low about the same in the middle and 2.0 ms more in the worst of 1,200. Everything that isn't a box, and all of it on the high level, is worked out in each picture: on high the same walk took 31 ms more for a picture, 77 instead of 46, and the first one 173 ms more, so a card like that should stay on medium. The patterns for it take 39 MB there. The processor works out what touches what, and does all of it again in each picture in which a box moves: among 500 old boxes that is nothing one would notice, among 2,000 it took a desktop's processor about 2.5 ms more than without wear. What is neither old nor a box, a cylinder or a plane moves for nothing.
- What moves keeps its spots. What changes its size is plain until it has stayed the same for ten pictures, and on the low and the medium level so is what rolls or tumbles without being a box. What is old and harmed (`harm`) shows only the harm.
- Not yet: glass, cutouts, figures, crowds, and models with pictures of their own stay as they are. Balls, cylinders, models and own shapes get all but the broken outline. The finest looks, such as brush strokes and the lip of each flake, are left to the high level.

**A corner's own colour:** `m.painted(at, normal, kit.rgb(0x4F7233).light())` instead of `m.corner(at, normal)`; it is multiplied with the thing's `color`.

**A helper for an own shape** is a `fn` beside the one that builds it, not a closure in a `let`, which cannot use the local values of the function around it: `priv fn at(first: u32, wide: u64, row: u64, col: u64) -> u32 { first + (row * wide + col).to_u32() }`, called as `m.join(at(first, wide, r, c), ..)`. More in `../docs/blood.md`, point 14.

**Changing a mesh:** Say `fn meshes_change() -> bool { true }` in `impl kit.Game` and reserve a place in `meshes` (an empty `kit.Mesh.new()` works). Once a shape changes, give its current mesh in **every** `draw`, even if it goes back to its starting shape. Steps can pass without a draw, and a picture may be skipped while a file loads. Keep the mesh in the game and change collision in `step`.

`p.update_mesh(0, m)` replaces `.Own(0)` before shadows and reflections. The last change in a picture wins. An empty mesh hides it. To skip sending the same bytes to the card again, use `p.update_mesh(0, m, version)`. Give each different shape at that index a different nonzero `u64` number, including after a restart. Zero or no number always sends it.

Keep meshes small (65536 corners at most). In one WebAssembly run, building a moving grid of 4096 corners and writing the drawing commands took 5 ms on average over 30 draws, 39 ms on the first draw. This excludes the graphics card.

**Which mesh is which:** `.Own(3)` is the fourth in `meshes`: its number is its place. New ones go to the end, because one put in the middle moves all others. There may be hundreds, and one with nothing in it does no harm: it isn't drawn. What costs time is how many different ones are in one picture, for each is a draw of its own, and how many triangles they have.

**A painted sky:** `.sky("evening.jpg")` in `about` shows a picture of your own in place of the engine's sky, and nothing else has to be done. It is a PNG or a JPEG below `assets/` that goes once round: four times as wide as it is high, from the horizon at its lower edge to straight up (4096 by 1024 is best), or twice as wide, with the horizon in its middle. Below the horizon only the colour of the air is shown, so the lower half of such a picture is never seen. Its left and right edges have to meet. It needs its line in CREDITS.md. What lies far off fades into the colours that the picture has at its horizon, on every side its own, so `p.haze` fits, and smooth things mirror it.
- `p.painted.yaw = kit.yaw_of(p.sun)` puts the middle of the picture where the sun is. The engine draws no sun into it: paint it, or its glow, there.
- **It is one hour of one day.** It doesn't follow `p.daylight`, and it lights nothing: choose `sun`, `sun_color`, `sky`, `horizon` and `shade` to go with it. Over a day fade it out, `p.painted.mix = d.day`, so that evening and night are the engine's own, or name up to four pictures and choose one with `p.painted.map`. While it is there one sees neither `clouds` nor `stars`.
- `bright` 1 makes its white as bright as a white wall in the sun. On the card a picture of 4096 by 1024 takes 22 MB. Medium shows 2048 across, low 1024.

**Shadows of clouds:** `p.cloud_shade = .Some(kit.CloudShade { much: 0.45, large: 70.0, fast: 5.0 })` lets them drift over ground, plants, figures, water and the haze. `much` is the share of the land in shade, `large` how wide a cloud is in metres, `fast` how many metres a second they go, and `dark` how much of the sun they keep away, 0.65 if you say nothing. They go where `p.wind` blows, or along `way`. They follow the sun, down slopes and up trees. They aren't the clouds that one sees in the sky, and no rule of the game knows of them. Things with `shaded: false` stay in the sun, and so does the light that a mirror shows.

**Painted light:** `p.painted_light = true` lights things as a painter lays it on: a warm side, a cool side and a soft edge between them. It pays where matt things fill the picture and the light costs the card most (`orc speed` says so), as in a meadow, a wood or a toy village, and what it costs is gloss, fine relief, the grain of plain paint and the darkest corners: between blades of grass and under animals it gets lighter. Leave it off for wet stone, leather and rooms that live from deep shade.
- What is smooth, wet or metal keeps the usual light, and so do glass, water and sprites. Shadows, clouds and haze work as before. Lamps light painted things with their colour and shadow, but without the bright gleam on the ground below them.
- It is off unless a game asks, and changes nothing but the picture. It has shaders of its own. A game whose first picture asks for it opens with them. If a later picture is the first to ask, or the picture of a loaded save, they are made beside the game, which can take several seconds on somebody's first visit: until all are there it goes on in the light it had, and then it changes in one picture. After that it may change from one picture to the next. `orc see` and films always show the light that was asked for. Compare both with `orc see` before you choose.

**Water:** `p.sea = .Some(kit.Sea { level: -1.0 })` is a sea up to the horizon, with waves, foam where something stands in it, the sky and the sun on it. `clear` says how far down one sees the ground, and `foam` (0 to 2, default 1.0) controls shore foam (`0.0` for a calm brook or pond). `surf: 0.35` lets waves break in the shallows and run up the beach, so many metres above `level`, and leave dark sand and lace behind; without it the shore is still. The ground has to rise gently out of the water, one metre in five to twelve: on a slope of one in eight 0.35 is nearly three metres of beach. Walls, legs and steep rocks get none. It is only a picture: whoever falls in is the game's business.

Pools, `below`, `caustics` and `surf` need `fn pools() -> bool { true }` in `impl kit.Game`.

Set `below: true` to see the sea from below. Distant things fade into the water colour. Through a rippling window overhead you see the sky alone. Signs, sparks, glass and pools are drawn afterwards and keep their colours. Leave `below` off in a dry tunnel.

Set `caustics` from 0 (off) to 1 to throw moving sunlight onto the bottom and walls. It reaches about a metre above sea level on any sunlit wall, even inland. Advance `p.time` in seconds.

**Pools.** Draw up to 64 patches at different heights with `p.pool(kit.Liquid { at: kit.UP, color: kit.rgb(0xFF4810), glow: 2.2, flow: kit.RIGHT })`. Give the full width and length in `size.x` and `size.z`, turn by `yaw` radians and use `round: true` for an ellipse. A width or length of zero or less hides the pool. Set `waves` from 0 to 1 and `flow` in metres per second along world x and z. Keep `flow` steady. Changing it moves the pattern by the whole time since the start. `kit.Pool` is something else: places for things that come and go.

Lay a pool about 2 cm above the floor to keep it in sight. Of the pools in view, the nearest 64 are drawn, farthest first. For a smooth start, put one in the first picture, even out of sight. Pools have no underwater view. Leave out a pool below the sea or it will show through.

Only the sun, sky and the pool's own `glow` light it. Leave `glow` at 0 for water. Add `p.lamp` to light things nearby.

**Speed (dynamic resolution):** played in a live host (such as the built-in browser runner) on `medium` without `?level=`, the kit scales internal 3D rendering height live across eight steps capped at up to 432p to 1760p (beginning on the third step, up to 680p, alongside shadow/lamp detail and SSAO from that step upward), richer while the graphics card has room to spare and cheaper when pictures come too late (`pace.blood`). HUD words (`p.words`) stay sharp at screen resolution, and it changes only the picture, never the game. Whoever puts `?level=low`, `medium` or `high` into the address gets that fixed level and nothing else, and so do `orc see`, `orc check` and `orc speed`. On a live page, `window.orcTook` exposes `{ between, work }` (milliseconds since the previous picture, and milliseconds until the card reported it done; set with `?level=` too; for looking, may change).

**Mirrors:** smooth metal and glass mirror the sky with its clouds or nebula and the ground's colour. Inside a closed hall, ship or cave, name a 2:1 picture of all round in `about`: `.reflection("hall.jpg")` (PNG or JPEG below `assets/`, ahead in its middle and straight up along its top, with a line in CREDITS.md), and choose it in `draw`: `p.reflect = .Some(kit.Reflect { map: 0 })` (with `mix`, `bright` and `yaw`). Without `p.reflect`, or with `mix: 0.0`, mirrors show the sky again. Only a wet floor mirrors moving things live, see below.

For a room, say `fn rooms() -> bool { true }` in `impl kit.Game`, and give the opposite corners in world metres and the place `at` where the picture was taken. Keep it strictly inside on all three axes. As you move, the reflection meets the walls. Rough surfaces pick up the light nearby. Outside the box, or without `room`, the panorama stays far away. This uses the same picture, so it cannot show a hidden side of the furniture.

```blood
let room = kit.ReflectionRoom { low: kit.vec3(-4.0, 0.0, -5.0), high: kit.vec3(4.0, 3.0, 5.0), at: kit.vec3(0.0, 1.5, 0.0) }
p.reflect = .Some(kit.Reflect { room: .Some(room) })
```

**Lamps:** what glows lights what is near it, by itself, so a gate, a flame or a lamp in a model needs nothing more. The light grows with the size of what glows: a small lantern that is to light the ground needs a lamp beside it. `p.lamp(at, color, reach, bright)` is for light without a body; reach in metres. With `bright` 1 its light has half its greatest strength 2.5 m away, with 2 at 3.6 m and with 4 at 5 m; it ends at `reach`, so make that at least twice as far. More than `bright` 1 makes the lit ground wider, hardly brighter in its middle. In a figure's hand it is `p.lamp_on(g.man, "hand.L", kit.Lamp { .. })`, because only the picture knows where the hand is; its `at` is by the same axes as in `p.hangs`. Put it 0.2 m further out from the body than the lantern, or the outer side of the arm stays dark. The sixteen lights that count most for what the camera sees are used, twelve on the medium level and four on low. They throw no shadow unless they are told to.

**What the camera can't see** isn't painted: neither in the picture nor in a wet floor's mirror, and you do nothing for it. Figures are tested in their pose, except those with changes of shape (morph targets), which are always drawn. It goes by whole things: a level that is one large mesh is always painted whole, so make it out of pieces of a room's or a street corner's size. Whatever you put into the picture still throws its shadow and its light from behind the camera, so leave that in: what is too far away for its shadow to fall near the camera is left out of the shadows by itself. `orc see` says how many things were in sight, `5/220 things in sight`. The sun's shadow maps leave out what can't throw its shadow into the picture or the wet floor's mirror, so a wood behind the player costs little when the sun stands in front of them. To look at it: `orc see --left-out --from 0,60,0.1 --to 0,0,0` shows from above what the player's own camera keeps, `orc see --whole` leaves out nothing, and `orc see --unseen` says how many of the things and triangles that went to the card are seen, and why the rest isn't: outside, smaller than a point, turned away or behind others.

**A light that must not go out:** many things that glow near the camera can push a lamp out of those four on the low level, a red warning light too. `priority: true` on a `kit.Lamp` keeps it: lamps with priority come before everything else, and of more of them than there is room for, those that count most for what the camera sees. A lamp with `casts: true` has priority by itself. A lamp whose reach lies wholly behind the camera keeps no priority place, so torches in another room don't push out what is seen. For the other side, `lights: false` on a `kit.Thing` or a `kit.Actor` keeps its glow and its bloom, and lets it light nothing: panels, signs and screens that are only to be seen. A glowing model is up to six lights; with `lights: false` it is none. `orc see` shows how many lights were kept, how many were left out, and whether any with priority were left out.

**Flashlight.** Say `fn cones() -> bool { true }` in `impl kit.Game`. Without it the lamp shines in all directions and the game tells you what to add. In `draw`, aim along the camera. Like `at`, `way` follows the axes of the figure with `p.lamp_on` and of the hand with `p.lamp_held`. The full angle `cone` is in radians (0.05 to 2.6). With no angle or no direction the lamp lights all round. A cone uses one shadow map. The share that fades at the rim is `soft` (0 to 1, normally 0.25). Set `beam` from 0 to 1 to see the light in the air, even with no sun. A beam shows best from the side. The person holding the light hardly sees it. Without a shadow map it shines through walls, so set `casts: true` near walls and keep to two such lamps on low. Use `kit.Eyes` for detection in `step`.

```blood
p.lamps.push(kit.Lamp { at: p.camera.at, way: p.camera.ahead, cone: 0.6, soft: 0.3, beam: 0.15,
    color: kit.rgb(0xFFF2D6), reach: 20.0, bright: 3.0, casts: true })
```

**Lamps that throw shadows:** `p.lamps.push(kit.Lamp { at, color: kit.rgb(0xFFA048), reach: 5.0, bright: 1.5, casts: true })`. A flame in a room looks real only with them: the pillar beside it darkens the wall. At most two such lamps on the low level, eight on the medium one and twelve on high; any more light without shadows. **A lamp's light goes through whatever has `casts: false`, walls too,** so a lamp near a wall also lights the next room: put a dark box with `casts` behind the wall. Give `casts` to those that stand nearest to something. What is nearer to the lamp than `clear`, 0.15 m and never more than half of `reach`, throws none, so that a lantern's own glass and handle don't darken the room: make it larger if they are. A thing with `casts: false` throws none here either; use that for floors, outer walls and flames. Let a lamp stand still if it can. Its `bright` and `color` may flicker for nothing, but when it moves, all of its shadows are drawn again, and when something moves in its light, that side is. Seen by `orc see --level medium`, for low shows only two.

For a broad lamp say `fn soft_shadows() -> bool { true }` in `impl kit.Game` and try `size: 0.2` with `casts: true`. That is its radius in metres, at most its reach. The shadow is sharp at a foot and softens farther away. The lamp also lights nearby things less harshly. This costs 36 looks into the same map per pixel, and 48 where the edge is wide. Leave `size` at zero for the usual shadows.

**Wet floor:** `p.wet = .Some(kit.Wet { level: 0.0, much: 0.45 })` lays water on the flat floor at that height: damp stone that mirrors softly, and puddles that mirror sharply. `much` goes from 0, dry, over 0.3, damp with a few puddles, to 1, all under water. Nothing has to be done to the floor itself, but only what lies within 3 cm of `level` and looks up is wet, so steps and slopes stay dry, and there is one such height in a picture. Things, figures and the sky are mirrored; sprites and glass are not, so a flame should be a shape with `glow` and not only a sprite. On the low level, and while the kit keeps the picture cheap because pictures come too late, the floor is as wet but mirrors only the sky. It is only a picture: whether one slips is the game's business.

**Light beams:** `p.beams = .Some(kit.Beams { much: 0.15, reach: 18.0 })` makes the air dusty where the sun or the moon shines into it, so that beams stand below a hole in a roof, a window or treetops. `much` 0.1 is a clean hall, 0.15 one with a fire in it, 0.4 thick smoke. From 0.2 on a whole room looks as if milk were in it. `reach` is how far from the eye they are looked for: as short as the room is long, for the same few looks are spread over it. They follow `sun` and `sun_color`, and stand only where that light has something that throws a shadow round it: a roof of boxes with holes, never one large picture of a sky. Without sunlight there are none, and they cost nothing. The air outside the room is lit as well, so any gap shows as a bright blue line, mostly along the foot of a wall: lay a dark box under the floor that ends behind the walls. Lamps have their own `beam`. Neither kind is mirrored in a wet floor.

**What these two cost:** a wet floor paints all that stands on it a second time at half the size, and beams look for the sun many times for every fourth pixel. Together they can take a large part of a picture's time, most on a slow graphics card. So use them where they are seen, and not in every scene.

**Memory in steady play:** a picture asks the memory for a fixed number of short lists, about 120 in a plain scene, however many things stand in it and however long somebody plays. It isn't none, and a test in `engine/plain` holds the limit. What your own `step` and `draw` ask for comes on top: a text put together for `p.words` is one request each, and a list that `step` only adds to grows until the game runs out of memory. Take out what is over.
**Electric arcs.** `p.arc(g.seed, "wire", a, b, kit.Arc { forks: 2 })` joins two places with sparks. Set `rate` to zero to keep one shape. With `p.calm` there are at most two shapes a second. If bolts fill a large part of the picture, set `rate` to 3 or less. The game decides what gets a shock.

**Sparks, smoke, dust, trails:** `p.burst`, `p.stream`, `p.trail`, `p.ring`, `p.motes`, and `p.debris` for thousands of tumbling pieces of one shape, all in `effects.blood`. They are worked out from an age or from `p.time` and a named seed, so there is nothing to keep, and the rules can't depend on them.

**Wall mirrors.** With `fn wall_mirrors() -> bool { true }` in `impl kit.Game`, `p.mirror(kit.WallMirror { at: kit.vec3(0.0, 1.4, -3.95), crack: 0.7, crack_at: (0.3, 0.6) })` faces +z like a sign. Set `turn`, `wide` and `high` to fit the wall. `crack_at` runs from (0, 0) at the top left to (1, 1) at the bottom right. Set `tint`, `bright` and `rough` for dusty glass. Up to two visible mirrors within `reach` (18 m) reflect opaque things, figures and sky at half size, nearest first. Low detail shows the surroundings from the sky map. Mirrors leave out other mirrors, monitors, glass, water, pools, beams of light, signs, sparks and marks from `p.decal`. Only the members of a crowd nearest the player appear. Wet floors look dry. Edges can look stepped at half size. In first person the player needs a body in the picture to have a reflection. A part hidden with `hide_camera` is missing in the mirror, too. Surfaces look smoother in it. To prepare the shader before play, put a mirror in the first picture, even out of view.

**Live monitors.** With `fn monitors() -> bool { true }` in `impl kit.Game`, `p.screen(kit.Screen { at: kit.vec3(0.0, 1.5, -3.0), camera: kit.camera(kit.vec3(8.0, 3.0, 0.0), kit.vec3(8.0, 1.0, -4.0), 50.0), scanlines: 0.25 })` shows opaque things, figures and sky, without other screens. Place it like a sign. The camera uses `wide / high` (0.8 by 0.45 metres by default). Set `tint` and `glow` for a coloured or brighter display. The nearest four facing you within `reach` (25 m) and in view are drawn, in picture order for a tie. Each costs another view at 256, 384 or 512 pixels per side. Its camera shares the main view's lamps (up to 16), sun shadows and level of detail. A distant room can lose lamps and lie beyond the sun's shadow maps. Set `p.shadow_reach` (4 to 64 metres) to extend their reach. Only the members of a crowd nearest the player appear. For a remote camera use `p.actor`. The monitor shows no glass, signs, particles, pools or marks from `p.decal`. A spotlight lights surfaces on the monitor, but its beam in the air shows only in the main view. Where the sea would be it shows the bottom or the sky, and wet floors look dry. Wet floors do not reflect the monitor. It casts no light of its own. Use `p.lamp` to light the room around it. Up close, edges in the feed can look stepped. To prepare the shader before play, put a screen in the first picture, even out of view.

**In-world text:** `p.sign(kit.Sign { at, turn, wide: 0.6, high: 0.2, color: kit.rgb(0xE6F5FF), back: .Some(kit.rgb(0x0B1520)), glow: 1.2, text: "101.3 kPa" })` puts a depth-tested text surface in 3D space, for cockpit gauges, airlock readouts and panel labels. At rest (`Turn {}`) it stands upright facing `+z` with right along `+x` and up along `+y`; set `at` a few millimetres in front of its panel. Opaque geometry in front of it occludes it cleanly, and every character uses the same tabular advance width so live numeric readouts never jitter. `size: 0.0` fits the text inside `wide` and `high`. Printable ASCII (32..126), newlines and `°` are drawn; any other character shows as `?`. More than 16,000 letters and panels in one picture stops the game. `back` isn't lit by the room's light, so a pale one shines in a dark hall; a sign below the sea's surface is drawn over the water without its colour, and signs aren't mirrored in a wet floor.

**Screen filters.** Say `fn filters() -> bool { true }` in `impl kit.Game`. In `draw`, set `p.filter = .Some(kit.ScreenFilter { vignette: 0.8, vignette_color: kit.rgb(0x901818), desaturate: 0.5 })` for red edges and faded colours. Each strength runs from 0 to 1. Use `tint_mix` to wash the whole picture in `tint`. Set `night_vision` to brighten dim light in that colour (white gives green night vision), or `raindrops` for drops on the lens. They run with `p.time`. With `p.calm` they stay still and bend light less, and night vision has no grain. Words and boxes keep their colours. Leave `Picture.filter` at `.None` for the usual picture.

**Thermal vision and shapes behind walls.** Say `fn highlights() -> bool { true }` in `impl kit.Game`. Set `highlight = .Some(kit.rgb(0xFFA060))` on a `Thing` or `Actor` to see its shape behind walls. Take it off while the body is in plain sight: a foot that sinks a little into the floor is hidden there and shows its colour. Set its `heat` from 0 (cold) to 1 (hot) and turn `p.thermal` from 0 (ordinary light) to 1 (cold colours for the room and warm ones for hot bodies). Heat shows through glass and hot air, though what one sees through stays cold itself, a figure with `opacity` below 1 too. Only things and actors are warm: lava in `p.pool` looks cold. Mirrors and monitors show neither heat nor shapes behind walls. The soft background of `p.sharp_at` grows sharp as `p.thermal` rises. To prepare the shaders before play, highlight a thing or an actor in the first picture, even out of view.

**Light and air:** `sun` (where it stands), `sun_color`, `sky` (straight up), `horizon`, `shade` (how much light comes from everywhere: 0.15 in space, 0.45 on a clear day, 0.8 under clouds at noon), `haze`, `clouds`, `exposure`, `bloom`, `vivid` (1: darker darks and fuller colours), and mist that lies low: `mist`, `mist_level`, `mist_high`. Below `mist_level` it gets thicker still, up to 20 times: put the level on the lowest ground one sees. In space: `stars: 1.0`, `nebula: 0.7` with `nebula_color`, dark `sky` and `horizon`. A night on the ground: `shade: 0.3`, `sun_color` 0x4A5F8C as the moon, `sky` 0x060A18, `horizon` 0x141D33, `stars: 0.7`, and lamps for what matters. In a closed room `sun_color` 0x000000: then the sun's shadows aren't worked out at all, and `sky` and `horizon` are the colour of the room's own dim light, not of the sky outside.

When model and figure textures exceed the graphics budget, the least recently seen files keep only a copy up to 64 pixels across. Returning to a room brings the full textures back automatically. If a file can't be loaded then, its small copy stays, the game goes on, and it is tried again later.
If the current picture alone goes over budget, the largest textures lose detail first, down to 512 pixels on the long side. A page at default quality may retry once at low before play if the card runs out of memory. It never restarts in play or with an explicit level.
