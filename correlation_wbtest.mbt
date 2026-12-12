///|
test "normalized correlation and registration mismatch" {
  let g = Grid::new(3, 1, 1, [1.0, 2.0, 3.0])
  let c = g.compare(g.affine(2.0, 1.0))
  assert_true((c.correlation - 1.0).abs() < 1.0e-12)
  assert_eq(c.mean_difference, -3.0)
  assert_true((c.rmse - (29.0 / 3.0).sqrt()).abs() < 1.0e-12)
  let m = DensityMap::new(Header::new([3, 1, 1]), g)
  let shifted = DensityMap::new(
    Header::new([3, 1, 1], origin=[1.0, 0.0, 0.0]),
    g,
  )
  assert_true(
    try {
      ignore(m.compare_registered(shifted))
      false
    } catch {
      _ => true
    },
  )
  assert_true(
    try {
      ignore(g.compare(Grid::new(3, 1, 1, [2.0, 2.0, 2.0])))
      false
    } catch {
      _ => true
    },
  )
}
