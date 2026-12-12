///|
fn invalid_mrc(data : Bytes) -> Bool {
  try {
    ignore(read_mrc(data))
    false
  } catch {
    _ => true
  }
}

///|
test "header mutation matrix rejects malformed and resource hostile input" {
  let map = DensityMap::new(Header::new([1, 1, 1]), Grid::new(1, 1, 1, [1.0]))
  let bytes = write_mrc(map)
  for size in [0, 1, 207, 208, 1023, 1024, 1027] {
    assert_true(
      invalid_mrc(Bytes::from_array(Array::makei(size, i => bytes[i]))),
    )
  }
  for
    pair in [
      (0, 0),
      (0, -1),
      (0, 2147483647),
      (4, 2147483647),
      (12, 3),
      (28, 0),
      (64, 2),
      (88, 231),
      (92, -4),
      (92, 3),
      (92, 1048580),
      (220, 11),
      (220, -1),
    ] {
    let data = bytes.to_array()
    put_int(data, pair.0, pair.1, Little)
    assert_true(invalid_mrc(Bytes::from_array(data)))
  }
  for offset in [208, 212, 213] {
    let data = bytes.to_array()
    data[offset] = 0
    assert_true(invalid_mrc(Bytes::from_array(data)))
  }
  for offset in [40, 52] {
    let data = bytes.to_array()
    put_real(data, offset, 0.0, Little)
    assert_true(invalid_mrc(Bytes::from_array(data)))
  }
  let nonfinite = bytes.to_array()
  put_int(nonfinite, 1024, 2139095040, Little)
  assert_true(invalid_mrc(Bytes::from_array(nonfinite)))
  let label = bytes.to_array()
  put_int(label, 220, 1, Little)
  label[224] = 255
  assert_true(invalid_mrc(Bytes::from_array(label)))
  assert_eq(read_mrc(bytes + b"tail", allow_trailing=true).grid().values(), [
    1.0,
  ])
}

///|
test "input and output arrays do not mutate validated objects" {
  let data = [1.0, 2.0]
  let shape = [2, 1, 1]
  let grid = Grid::new(2, 1, 1, data)
  let header = Header::new(shape)
  data[0] = 99.0
  shape[0] = 99
  let output = grid.values()
  output[0] = 77.0
  let axes = header.axes()
  axes[0] = 3
  assert_eq(grid.at(0, 0, 0), 1.0)
  assert_eq(header.shape(), [2, 1, 1])
  assert_eq(header.axes(), [1, 2, 3])
  assert_true(
    try {
      ignore(
        Grid::new(2, 1, 1, [1.0, 2.0], limits={
          max_voxels: 1,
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

///|
test "integer narrowing rejects loss and boundary values survive" {
  for
    pair in [
      (Int8, -128.0, 127.0),
      (Int16, -32768.0, 32767.0),
      (UInt16, 0.0, 65535.0),
    ] {
    let map = DensityMap::new(
      Header::new([2, 1, 1]),
      Grid::new(2, 1, 1, [pair.1, pair.2]),
    )
    assert_eq(read_mrc(write_mrc(map, mode=pair.0)).grid().values(), [
      pair.1,
      pair.2,
    ])
    for bad in [pair.1 - 1.0, pair.2 + 1.0, 0.5] {
      let badmap = DensityMap::new(
        Header::new([1, 1, 1]),
        Grid::new(1, 1, 1, [bad]),
      )
      assert_true(
        try {
          ignore(write_mrc(badmap, mode=pair.0))
          false
        } catch {
          _ => true
        },
      )
    }
  }
}
