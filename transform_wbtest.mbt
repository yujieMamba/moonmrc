///|
test "density scaling clamping and standardization" {
  let g = Grid::new(3, 1, 1, [-1.0, 0.0, 1.0])
  assert_eq(g.affine(2.0, 1.0).values(), [-1.0, 1.0, 3.0])
  assert_eq(g.clamp(0.0, 0.5).values(), [0.0, 0.0, 0.5])
  assert_eq(g.normalize_range(0.0, 10.0).values(), [0.0, 5.0, 10.0])
  assert_true(g.standardize().statistics().mean.abs() < 1.0e-12)
  assert_true(
    try {
      ignore(Grid::new(1, 1, 1, [1.0]).standardize())
      false
    } catch {
      _ => true
    },
  )
}
