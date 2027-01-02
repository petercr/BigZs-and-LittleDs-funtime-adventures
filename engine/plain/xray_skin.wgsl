@group(0) @binding(1) var<storage, read> figure_joints: array<vec4f>;

@vertex fn vs(@builtin(vertex_index) vertex: u32, @location(0) corner: vec3f, @location(1) normal: vec3f,
              @location(10) joints: vec4u, @location(11) weights: vec4f, @location(12) figure: u32,
              @location(14) shape: u32, @location(15) mark: vec4f) -> Mark {
  let r = figure_rows(figure, joints, weights);
  let c = figure_corner(shape, vertex, corner, normal);
  let place = figure_place(r, c.place);
  return Mark(frame.matrix * vec4f(place, 1.0), place, figure_normal(r, c.normal), mark);
}
