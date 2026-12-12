///|
test "axis permutation preserves data and physical coordinates" {
  let h = Header::new([2, 3, 1], axes=[3, 1, 2], cell=[6.0, 9.0, 12.0])
  let m = DensityMap::new(h, Grid::new(2, 3, 1, [0.0, 1.0, 2.0, 3.0, 4.0, 5.0]))
  let r = m.reorder([1, 2, 0])
  assert_eq(r.grid.shape(), [3, 1, 2])
  assert_eq(r.grid.values, [0.0, 2.0, 4.0, 1.0, 3.0, 5.0])
  assert_eq(r.header.world([2.0, 0.0, 1.0]), h.world([1.0, 2.0, 0.0]))
  assert_eq(m.canonical_axes().header.axes, [1, 2, 3])
  assert_true(
    try {
      ignore(m.reorder([0, 0, 1]))
      false
    } catch {
      _ => true
    },
  )
}
