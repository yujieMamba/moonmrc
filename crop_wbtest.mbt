///|
test "cropping preserves physical position and clears indexed extensions" {
  let h = Header::new(
    [3, 2, 2],
    cell=[6.0, 4.0, 4.0],
    starts=[2, -1, 0],
    extended=b"abcd",
  )
  let m = DensityMap::new(
    h,
    Grid::new(3, 2, 2, Array::makei(12, i => i.to_double())),
  )
  let c = m.crop([1, 0, 1], [2, 2, 1])
  assert_eq(c.grid.values, [7.0, 8.0, 10.0, 11.0])
  assert_eq(c.header.world([0.0, 0.0, 0.0]), h.world([1.0, 0.0, 1.0]))
  assert_eq(c.header.extended, b"")
  assert_true(
    try {
      ignore(m.crop([2, 0, 0], [2, 1, 1]))
      false
    } catch {
      _ => true
    },
  )
}
