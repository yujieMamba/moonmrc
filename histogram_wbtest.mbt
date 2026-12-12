///|
test "histogram closed final bin and density CDF" {
  let g = Grid::new(7, 1, 1, [-1.0, 0.0, 0.5, 1.0, 1.5, 2.0, 3.0])
  let h = g.histogram(2, 0.0, 2.0)
  assert_eq(h.counts, [2, 3])
  assert_eq(h.below, 1)
  assert_eq(h.above, 1)
  assert_eq(h.cdf(), [0.4, 1.0])
  assert_true(
    try {
      ignore(g.histogram(0, 0.0, 1.0))
      false
    } catch {
      _ => true
    },
  )
}
