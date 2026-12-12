///|
test "physical radial bins include the final boundary" {
  let map = DensityMap::new(
    Header::new([3, 1, 1], cell=[3.0, 1.0, 1.0]),
    Grid::new(3, 1, 1, [2.0, 4.0, 8.0]),
  )
  let profile = map.radial_profile([0.0, 0.0, 0.0], [0.0, 1.0, 2.0])
  assert_eq(profile.counts, [1, 2])
  assert_eq(profile.means, [2.0, 6.0])
  assert_eq(profile.above, 0)
  assert_true(
    try {
      ignore(map.radial_profile([0.0, 0.0, 0.0], [1.0, 1.0]))
      false
    } catch {
      _ => true
    },
  )
}
