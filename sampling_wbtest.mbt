///|
test "trilinear affine field boundaries and singleton axes" {
  let g = Grid::new(2, 2, 1, [0.0, 2.0, 4.0, 6.0])
  assert_eq(g.trilinear([0.5, 0.25, 0.0]), 2.0)
  assert_eq(g.nearest([0.6, 0.0, 0.0]), 2.0)
  assert_eq(g.trilinear([-1.0, 0.0, 0.0], boundary=Fill(-7.0)), -7.0)
  assert_eq(g.trilinear([9.0, 0.0, 0.0], boundary=Clamp), 2.0)
  assert_true(
    try {
      ignore(g.trilinear([-0.1, 0.0, 0.0]))
      false
    } catch {
      _ => true
    },
  )
  let m = DensityMap::new(Header::new([2, 2, 1]), g)
  assert_true(
    (m.sample_world(m.header.world([0.5, 0.25, 0.0])) - 2.0).abs() < 1.0e-12,
  )
}
