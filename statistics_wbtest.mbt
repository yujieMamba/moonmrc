///|
test "scaled moments and quantile endpoints" {
  let g = Grid::new(4, 1, 1, [1.0, 2.0, 3.0, 4.0])
  let stats = g.statistics()
  assert_eq(stats.mean, 2.5)
  assert_true((stats.standard_deviation - 1.25.sqrt()).abs() < 1.0e-12)
  assert_eq(g.quantile(0.5), 2.5)
  assert_eq(g.quantile(1.0), 4.0)
  assert_eq(Grid::new(1, 1, 1, [1.0e200]).statistics().mean, 1.0e200)
  assert_true(
    try {
      ignore(g.quantile(-0.1))
      false
    } catch {
      _ => true
    },
  )
}
