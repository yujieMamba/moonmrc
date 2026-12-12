///|
test "world masks respect nonzero physical origin" {
  let map = DensityMap::new(
    Header::new([3, 1, 1], cell=[3.0, 1.0, 1.0], origin=[10.0, 0.0, 0.0]),
    Grid::new(3, 1, 1, [1.0, 2.0, 3.0]),
  )
  assert_eq(map.sphere_mask([11.0, 0.0, 0.0], 0.5).values(), [
    false, true, false,
  ])
  assert_eq(map.box_mask([9.5, -1.0, -1.0], [10.5, 1.0, 1.0]).values(), [
    true, false, false,
  ])
  assert_true(
    try {
      ignore(map.sphere_mask([0.0, 0.0, 0.0], 0.0))
      false
    } catch {
      _ => true
    },
  )
}
