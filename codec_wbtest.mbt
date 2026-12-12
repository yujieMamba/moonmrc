///|
test "five scalar modes both byte orders and corrupt inputs" {
  for mode in [Int8, Int16, Float32, UInt16, Float16] {
    for endian in [Little, Big] {
      let header = Header::new(
        [2, 1, 1],
        mode~,
        endian~,
        labels=["independent fixture"],
        extended=b"abcd",
      )
      let map = DensityMap::new(header, Grid::new(2, 1, 1, [1.0, 12.0]))
      let bytes = write_mrc(map)
      let parsed = read_mrc(bytes)
      assert_eq(parsed.grid.values, [1.0, 12.0])
      assert_eq(parsed.header.endian, endian)
      assert_eq(parsed.header.extended, b"abcd")
      assert_eq(parsed.header.labels, ["independent fixture"])
      assert_true(
        try {
          ignore(read_mrc(bytes + b"x"))
          false
        } catch {
          _ => true
        },
      )
    }
  }
  assert_true(
    try {
      ignore(read_mrc(b"short"))
      false
    } catch {
      _ => true
    },
  )
  assert_true(
    try {
      ignore(Header::new([1, 1, 1], axes=[1, 1, 3]))
      false
    } catch {
      _ => true
    },
  )
}
