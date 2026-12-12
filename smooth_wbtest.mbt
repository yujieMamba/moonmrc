///|
test "separable Gaussian preserves constants and impulse symmetry" {
  let constant = Grid::new(3, 2, 1, Array::make(6, 7.0)).gaussian(1.0, 1)
  for value in constant.values {
    assert_true((value - 7.0).abs() < 1.0e-12)
  }
  let impulse = Grid::new(3, 1, 1, [0.0, 1.0, 0.0]).gaussian(1.0, 1)
  assert_eq(impulse.values[0], impulse.values[2])
  assert_true(impulse.values[1] > impulse.values[0])
  assert_true(
    try {
      ignore(impulse.gaussian(0.0, 1))
      false
    } catch {
      _ => true
    },
  )
  assert_true(
    try {
      ignore(impulse.gaussian(1.0, 17))
      false
    } catch {
      _ => true
    },
  )
}
