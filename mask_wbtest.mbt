///|
test "logical masks and selected density statistics" {
  let g = Grid::new(4, 1, 1, [0.0, 1.0, 2.0, 3.0])
  let a = g.threshold(1.0, 2.0)
  let b = g.threshold(2.0, 3.0)
  assert_eq(a.intersection(b).count(), 1)
  assert_eq(a.union(b).count(), 3)
  assert_eq(a.complement().count(), 2)
  assert_eq(g.apply_mask(a, outside=-1.0).values(), [-1.0, 1.0, 2.0, -1.0])
  assert_eq(g.masked_statistics(a).mean, 1.5)
  assert_true(
    try {
      ignore(g.masked_statistics(g.threshold(8.0, 9.0)))
      false
    } catch {
      _ => true
    },
  )
}
