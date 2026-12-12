///|
test "triclinic cell axes starts and inverse coordinates" {
  let header = Header::new(
    [4, 3, 2],
    cell=[8.0, 9.0, 10.0],
    angles=[80.0, 100.0, 110.0],
    axes=[3, 1, 2],
    starts=[-1, 2, 3],
    sampling=[4, 5, 6],
    origin=[1.0, -2.0, 4.0],
  )
  let point = [1.25, 0.5, 1.0]
  let back = header.grid_coordinates(header.world(point))
  for i = 0; i < 3; i = i + 1 {
    assert_true((back[i] - point[i]).abs() < 1.0e-10)
  }
  assert_true(header.voxel_volume() > 0.0)
  assert_eq(header.bounds().length(), 2)
  assert_true(
    try {
      ignore(Header::new([1, 1, 1], angles=[10.0, 10.0, 170.0]).basis())
      false
    } catch {
      _ => true
    },
  )
}
