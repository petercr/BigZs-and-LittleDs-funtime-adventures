// Waves that run up a beach (kit.Sea.surf). Behind heavens.wgsl and before sea.wgsl, whose marks surf.blood fills; without surf none
// of this is there. Nothing is built for it: how deep the water is, and how high the ground beside it, is read from the picture of
// how far away things are, so any shore will do. After a change: node kit/plain/make-shader.mjs

// Seconds from one wave to the next.
const TURN = 6.0;

struct Wash {
  // how high the wave stands on the beach here, metres above still water
  run: f32,
  // how high the sand is still wet: it dries over two waves
  damp: f32,
  // 0 when the wave comes to the shore, 1 when the next one does
  part: f32,
}

// Which wave it is, and how far it has got. The shore doesn't get it everywhere at once.
fn wave_at(world: vec2f) -> f32 { return frame.more.w / TURN - cloudy(vec3f(world * 0.09, 57.0)) * 1.4; }

// How high this wave gets here. Each comes in tongues of its own, and not all are as strong.
fn height_of(world: vec2f, wave: f32) -> f32 {
  let tongue = smoothstep(0.15, 0.85, cloudy(vec3f(world * 0.32, wave * 7.3)));
  return frame.eye.w * (0.30 + 0.70 * tongue) * (0.70 + 0.30 * chance(vec3i(i32(wave), 3, 1), 5u));
}

fn wash_at(world: vec2f) -> Wash {
  let t = wave_at(world);
  let wave = floor(t);
  let part = t - wave;
  // up in two seconds, and back more slowly
  let up = height_of(world, wave) * smoothstep(0.0, 0.32, part);
  return Wash(up * (1.0 - smoothstep(0.34, 0.97, part)), max(up, max(height_of(world, wave - 1.0) * (1.0 - 0.5 * part), height_of(world, wave - 2.0) * 0.5 * (1.0 - part))), part);
}

fn torn_at(world: vec2f) -> f32 {
  let t = frame.more.w;
  return cloudy(vec3f(world * 3.7, t * 0.3)) * 0.55 + cloudy(vec3f(world * 11.0, t * 0.5)) * 0.3 + cloudy(vec3f(world * 29.0, t * 0.8)) * 0.15;
}

// Foam isn't paint: it is a heap of bubbles, white, lit from the sun's side and grey in its hollows. Fades out where a pixel is larger than a heap.
fn froth(world: vec2f, pixel: f32) -> vec3f {
  let t = frame.more.w * 0.4;
  let to = sun.to_sun.xz * 0.05;
  let big = cloudy(vec3f(world * 9.0, t)) - cloudy(vec3f((world + to) * 9.0, t));
  let small = cloudy(vec3f(world * 31.0, t)) - cloudy(vec3f((world + to * 0.35) * 31.0, t));
  let heaps = big * 0.9 * (1.0 - saturate(pixel * 9.0)) + small * 0.7 * (1.0 - saturate(pixel * 28.0));
  return vec3f(0.84, 0.90, 0.95) * clamp(1.0 + heaps, 0.55, 1.3);
}

// In the water: by how much it stands higher, how much foam a breaking wave has here, and how dark its steep front is. A wave gets
// slower where it is shallow, so the way to the shore counts by the root of the depth: the lines bend with the coast by themselves.
fn shore_at(world: vec2f, still: f32) -> vec3f {
  let surf = frame.eye.w;
  if (still > surf * 5.0) { return vec3f(0.0); }
  let q = wave_at(world) + sqrt(max(still, 0.0)) * 1.5 + (cloudy(vec3f(world * 0.6, 71.0)) - 0.5) * 0.14;
  let behind = fract(q);
  let strong = (1.0 - smoothstep(surf * 1.5, surf * 5.0, still)) * (0.35 + 0.65 * cloudy(vec3f(world * 0.22, floor(q) * 5.1)));
  let front = smoothstep(0.80, 0.97, behind) * (1.0 - smoothstep(0.97, 1.0, behind));
  return vec3f(wash_at(world).run * exp(-still / surf), strong * smoothstep(0.0, 0.015, behind) * exp(-behind * 8.0), strong * front);
}

// Where the thing at a pixel is, from the eye.
fn thing_at(pixel: vec2f) -> vec3f {
  // a pixel's own place ends in .5: left in, every neighbour stands half a pixel too high, and flat sand looks like a wall
  let at = floor(clamp(pixel, vec2f(0.0), frame.size.xy - 1.0));
  let uv = (at + 0.5) * frame.size.zw * 2.0 - 1.0;
  return (frame.ahead.xyz + frame.right.xyz * uv.x - frame.up.xyz * uv.y) * (frame.matrix[3].z / max(textureLoad(depth_picture, vec2i(at), 0), 0.0000001));
}

// How much the thing at a pixel looks up. Of two neighbours the nearer one counts, or every edge would look like a wall. At the
// picture's rim one of them isn't there, and the other counts.
fn looks_up(pixel: vec2f, place: vec3f) -> f32 {
  let l = place - thing_at(pixel - vec2f(1.0, 0.0));
  let r = thing_at(pixel + vec2f(1.0, 0.0)) - place;
  let o = place - thing_at(pixel - vec2f(0.0, 1.0));
  let u = thing_at(pixel + vec2f(0.0, 1.0)) - place;
  let first = pixel < vec2f(1.0);
  let last = pixel > frame.size.xy - 1.0;
  let n = cross(select(r, l, last.x || (!first.x && dot(l, l) < dot(r, r))), select(u, o, last.y || (!first.y && dot(o, o) < dot(u, u))));
  return abs(n.y) / max(length(n), 1e-9);
}

// Above still water: dark sand that the last wave left, the thin water of this one, and foam at its rim. alpha -1: none here
fn swash(s: Spot, there: f32) -> vec4f {
  let place = s.way * there;
  let high = max(place.y - frame.sea_at.x, 0.0);
  if (high >= frame.eye.w) { return vec4f(0.0, 0.0, 0.0, -1.0); }
  let world = place.xz + sun.eye.xz;
  let wash = wash_at(world);
  // nothing that stands gets a film of water, only what lies
  let lies = smoothstep(0.92, 0.97, looks_up(s.at.xy, place));
  let damp = smoothstep(0.0, 0.05 + 0.12 * frame.eye.w, wash.damp - high) * lies;
  if (damp <= 0.0) { return vec4f(0.0, 0.0, 0.0, -1.0); }
  let view = normalize(-place);
  let pixel = length(place) * length(frame.up.xyz) * 2.0 * frame.size.w / max(view.y, 0.03);
  let film = wash.run - high;
  let water = smoothstep(0.0, 0.012, film);
  let day = sun.sun_light.rgb / PI * max(sun.to_sun.y, 0.05) * sun_shadow(place, vec3f(0.0, 1.0, 0.0), s.at.xy) * cloud_shade(place) + ambient_from(vec3f(0.0, 1.0, 0.0));
  // layers, from below: dark sand, water, the sky in it, foam
  // under water the sand is hardly darker: beside it lie the shallows, whose ground knows nothing of being wet
  var a = mix(0.30, 0.10, water) * damp;
  var c = vec3f(0.0);
  // the same waves, colour, mirror and blur as in the sea beside it, or one would see where the sea ends
  let slope = slope_at(world, pixel * 0.5) * water;
  let n = normalize(vec3f(-slope.x, 1.0, -slope.y));
  var r = reflect(-view, n);
  r.y = abs(r.y) + 0.01;
  let q = r.xz / (abs(r.x) + abs(r.y) + abs(r.z));
  let mirrored = (0.02 + 0.98 * pow(1.0 - saturate(dot(n, view)), 5.0)) * mix(0.85 * damp, 1.0 - 0.45 * frame.sea.w, water);
  let sky = textureSampleLevel(around, soft_, q * 0.5 + 0.5, mix(2.0, clamp(log2(1.0 + pixel * 3.0) * 0.5, 0.0, 2.5), water)).rgb;
  let body = (frame.sea.rgb * 3.35 + vec3f(0.0, 0.05, 0.045)) * day * (0.8 + 0.9 * saturate(slope.x * 2.0 + slope.y));
  c = mix(c, mix(sky, mix(body, sky, mirrored), water), mirrored);
  a = mix(a, 1.0, mirrored);
  // the rim is not the same everywhere
  let torn = torn_at(world);
  let rim = (1.0 - smoothstep(0.0, 0.02 + 0.16 * frame.eye.w, film)) * (0.55 + 0.75 * cloudy(vec3f(world * 1.3, frame.more.w * 0.2)));
  let coming = 1.0 - smoothstep(0.30, 0.80, wash.part);
  let thick = torn + rim * mix(0.12, 0.38, coming) + coming * 0.06;
  // the thick of it, and a thin veil round it
  let lace = max(smoothstep(0.50, 0.74, thick), 0.35 * smoothstep(0.36, 0.56, thick));
  let foam = saturate(lace * water * mix(0.55, 0.95, coming) * (1.0 - 0.6 * saturate(pixel * 5.0)) * frame.sea_at.w);
  if (foam > 0.0) { c = mix(c, froth(world, pixel) * day, foam); }
  a = mix(a, 1.0, foam);
  // laid over with its alpha, and the haze goes only over what is there
  return vec4f(min(in_haze(c / max(a, 1e-4), place), vec3f(20000.0)), a);
}
