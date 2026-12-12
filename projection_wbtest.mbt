///|
test "orthogonal projections and extracted sections" {
  let g = Grid::new(2, 2, 2, Array::makei(8, i => i.to_double()))
  assert_eq(g.project(2, Sum).values(), [4.0, 6.0, 8.0, 10.0])
  assert_eq(g.project(0, Mean).values(), [0.5, 2.5, 4.5, 6.5])
  assert_eq(g.project(1, Maximum).values(), [2.0, 3.0, 6.0, 7.0])
  assert_eq(g.project(1, Minimum).values(), [0.0, 1.0, 4.0, 5.0])
  assert_eq(g.plane(2, 1).values(), [4.0, 5.0, 6.0, 7.0])
  assert_true(
    try {
      ignore(g.plane(3, 0))
      false
    } catch {
      _ => true
    },
  )
}
