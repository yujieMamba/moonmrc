///|
test "resample affine density onto physical target grid" {
  let m = DensityMap::new(
    Header::new([2, 2, 1], cell=[2.0, 2.0, 1.0]),
    Grid::new(2, 2, 1, [0.0, 2.0, 4.0, 6.0]),
  )
  let target = Header::new([3, 3, 1], cell=[2.0, 2.0, 1.0], sampling=[4, 4, 1])
  let r = m.resample(target, boundary=Reject)
  assert_true((r.grid.at(1, 1, 0) - 3.0).abs() < 1.0e-12)
  assert_true((r.grid.at(2, 2, 0) - 6.0).abs() < 1.0e-12)
  assert_true(
    try {
      ignore(
        m.resample(target, limits={
          max_voxels: 100,
          max_extended_bytes: 0,
          max_work: 1,
        }),
      )
      false
    } catch {
      _ => true
    },
  )
}
