///|
test "world gradient transforms oblique file-axis derivatives" {
  let h = Header::new(
    [2, 2, 2],
    cell=[4.0, 6.0, 8.0],
    angles=[80.0, 100.0, 110.0],
    axes=[3, 1, 2],
  )
  let data : Array[Double] = []
  for z = 0; z < 2; z = z + 1 {
    for y = 0; y < 2; y = y + 1 {
      for x = 0; x < 2; x = x + 1 {
        let point = h.world([x.to_double(), y.to_double(), z.to_double()])
        data.push(2.0 * point[0] - point[1] + 3.0 * point[2])
      }
    }
  }
  let result = DensityMap::new(h, Grid::new(2, 2, 2, data)).gradient()
  for axis = 0; axis < 3; axis = axis + 1 {
    for value in result[axis].values {
      assert_true((value - [2.0, -1.0, 3.0][axis]).abs() < 1.0e-10)
    }
  }
}
