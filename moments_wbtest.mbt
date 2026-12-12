///|
test "density weighted physical centroid and covariance" {
  let map = DensityMap::new(
    Header::new([3, 1, 1], cell=[3.0, 1.0, 1.0], origin=[10.0, 0.0, 0.0]),
    Grid::new(3, 1, 1, [1.0, 0.0, 1.0]),
  )
  let moments = map.spatial_moments()
  assert_eq(moments.total_weight, 2.0)
  assert_eq(moments.center, [11.0, 0.0, 0.0])
  assert_eq(moments.covariance[0][0], 1.0)
  assert_true(
    try {
      ignore(map.spatial_moments(threshold=2.0))
      false
    } catch {
      _ => true
    },
  )
}
