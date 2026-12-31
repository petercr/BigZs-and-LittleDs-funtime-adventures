// Only the back of the box is drawn, even with the eye inside.
// Read the solid already at that pixel, never the depth of the box.
@group(2) @binding(0) var depth_picture: texture_depth_2d;
// painted light, in shaders of its own (own_light.blood)
const BRUSH = false;

struct Mark {
  @builtin(position) at: vec4f,
  @location(0) @interpolate(flat) center: vec4f,
  @location(1) @interpolate(flat) x: vec3f,
  @location(2) @interpolate(flat) y: vec3f,
  @location(3) @interpolate(flat) z: vec3f,
  @location(4) @interpolate(flat) color: vec4f,
  @location(5) @interpolate(flat) seed: u32,
}

@vertex fn vs(@builtin(vertex_index) i: u32, @location(0) center: vec4f,
              @location(1) wide: vec4f, @location(2) high: vec4f, @location(3) long: vec4f,
              @location(4) x: vec4f, @location(5) y: vec4f, @location(6) z: vec4f, @location(7) color: vec4f) -> Mark {
  let corners = array<u32, 36>(0,2,1, 1,2,3, 4,5,6, 6,5,7, 0,4,2, 2,4,6,
                               1,3,5, 5,3,7, 0,1,4, 4,1,5, 2,6,3, 3,6,7);
  let b = corners[i];
  let corner = vec3f(vec3u(b, b >> 1u, b >> 2u) & vec3u(1u)) - 0.5;
  let place = center.xyz + wide.xyz * corner.x + high.xyz * corner.y + long.xyz * corner.z;
  return Mark(frame.matrix * vec4f(place, 1.0), center, x.xyz, y.xyz, z.xyz, color, u32(wide.w) | (u32(high.w) << 16u));
}

// A soft edge at a signed distance of zero.
fn ink(d: f32, pixel: f32) -> f32 { return 1.0 - smoothstep(-pixel, pixel, d); }

fn mask(kind: u32, uv: vec2f, seed: f32, pixel: f32) -> f32 {
  let p = uv * 2.0;
  let r = length(p);
  let angle = atan2(p.y, p.x + 0.000001) + seed;
  let rim = sin(5.0 * angle + seed + 1.17) * 0.11 + sin(9.0 * angle) * 0.07 + sin(17.0 * angle) * 0.04;
  switch kind {
    case 0u: {
      let spray = pow(max(0.0, sin(angle * 11.0)), 8.0);
      let body = ink(r - 0.52 - rim - spray * 0.2, pixel);
      let drops = ink(abs(r - 0.81 - 0.35 * rim) - 0.055 * spray, pixel) * spray;
      return max(body, drops);
    }
    case 1u: {
      let shoe = p + vec2f(0.07 * sin(seed), 0.0);
      let toe = length((shoe + vec2f(0.06, 0.38)) * vec2f(1.35, 1.83)) - 1.0;
      let heel = length((shoe - vec2f(0.05, 0.59)) * vec2f(1.65, 3.0)) - 1.0;
      let grooves = ink(abs(fract(shoe.y * 6.0 + 0.25 * abs(shoe.x)) - 0.5) - 0.38, pixel * 6.0);
      return ink(min(toe, heel), pixel * 2.0) * (0.28 + 0.72 * grooves);
    }
    case 2u: {
      let row = abs(fract(uv.y * 10.0 - abs(p.x) * 0.63 + seed) - 0.5);
      let rib = ink(abs(abs(p.x) - 0.47) - 0.065, pixel);
      return ink(abs(p.x) - 0.91, pixel) * (1.0 - rib) * ink(row - 0.32, pixel * 5.0);
    }
    case 3u: {
      return 1.0 - smoothstep(0.12, 0.88, r + rim * r);
    }
    case 4u: {
      let split = angle * (7.0 / (2.0 * PI)) + 0.15 * sin(25.0 * r + seed) + 0.07 * sin(54.0 * r);
      let line = abs(fract(split) - 0.5) * r;
      return ink(line - 0.013, pixel) * (1.0 - smoothstep(0.58, 0.96, r + rim));
    }
    default: { return ink(r - 0.76 - rim, pixel); }
  }
}

@fragment fn fs(m: Mark) -> @location(0) vec4f {
  let depth = textureLoad(depth_picture, vec2i(m.at.xy), 0);
  let ndc = m.at.xy * frame.size.zw * 2.0 - 1.0;
  let way = frame.ahead.xyz + frame.right.xyz * ndc.x - frame.up.xyz * ndc.y;
  let place = way * (frame.matrix[3].z / max(depth, 0.0000001));
  let from_center = place - m.center.xyz;
  let local = vec3f(dot(from_center, m.x), dot(from_center, m.y), dot(from_center, m.z));
  let pixel = clamp(length(fwidth(local.xz)), 0.001, 0.07);
  let face = cross(dpdy(place), dpdx(place));
  let normal = face * inverseSqrt(max(dot(face, face), 1e-20));
  let kind = u32(m.center.w);
  let seed = f32((m.seed * 2654435761u) >> 8u) * (6.2831853 / 16777216.0);
  // Most of a box shows no mark: the sky, what lies behind it, the gaps in a print. Only where one shows is there any light to work out.
  var cover = 0.0;
  if (depth > 0.0 && all(abs(local) <= vec3f(0.5))) {
    cover = mask(kind, local.xz, seed, pixel) * m.color.a;
    // A print on a stair tread would stretch into a stripe on the riser.
    if (kind == 0u || kind == 1u || kind == 2u || kind == 5u) {
      cover *= smoothstep(0.15, 0.55, dot(normal, normalize(m.y)));
    }
  }
  var color = vec3f(0.0);
  if (cover > 0.0) { color = in_haze(marked(m, kind, seed, local.xz, pixel, normal, way, place), place); }
  // last, or Safari can make NaN of what a loop after it gives
  if (cover <= 0.0) { discard; }
  return vec4f(color, cover);
}

// The light on a mark. Painted light lays it as on the matt ground below (`brushed` in thing.wgsl); a puddle is wet and shines in both.
fn marked(m: Mark, kind: u32, seed: f32, spot: vec2f, pixel: f32, normal: vec3f, way: vec3f, place: vec3f) -> vec3f {
  let matt = BRUSH && kind != 5u;
  var shade = cloud_shade(place);
  if (any(sun.sun_light.rgb > vec3f(0.0))) { shade *= sun_shadow_by(place, normal, m.at.xy, select(i32(sun.maps.y), min(4, i32(sun.maps.y)), matt)); }
  if (matt) {
    let warm = smoothstep(-0.14, 0.92, dot(normal, sun.to_sun.xyz)) * shade;
    let edge = warm * (1.0 - warm) * 4.0;
    let sunny = sun.sun_light.rgb / PI;
    let cool = ambient_from(vec3f(0.0, 1.0, 0.0)) * mix(vec3f(0.84, 0.93, 1.22), vec3f(1.0), warm) * (0.80 + 0.20 * normal.y);
    return m.color.rgb * (sunny * warm * 0.92 + cool * (1.0 - 0.25 * warm) + sunny * vec3f(1.05, 0.70, 0.52) * edge * 0.07);
  }
  let day = sun.sun_light.rgb * shade * saturate(dot(normal, sun.to_sun.xyz)) / PI;
  var color = m.color.rgb * (ambient_from(normal) + day);
  if (kind == 5u) {
    let view = normalize(way);
    let ray = reflect(view, normal);
    let shine = pow(saturate(dot(ray, sun.to_sun.xyz)), 90.0);
    let fresnel = 0.06 + 0.94 * pow(1.0 - saturate(dot(-view, normal)), 5.0);
    let bank = 1.0 - mask(kind, spot * 1.05, seed, pixel);
    color = mix(color, ambient_from(ray), fresnel) + sun.sun_light.rgb * shade * (shine * 0.6 + bank * 0.09);
  }
  return color;
}
