///|
test "finite binary16 values roundtrip exhaustively and ties round to even" {
  for bits = 0; bits < 65536; bits = bits + 1 {
    if ((bits >> 10) & 31) == 31 {
      continue
    }
    assert_eq(half_encode(half_decode(bits)), bits)
  }
  assert_eq(half_encode(1.0 + 1.0 / 2048.0), 15360)
  assert_eq(half_encode(1.0 + 1.0 / 2048.0 + 1.0e-10), 15361)
  assert_eq(half_encode(1.0 + 3.0 / 2048.0), 15362)
}

///|
test "quantized statistics reserved bytes and malformed metadata" {
  let extra = Array::make(100, (0 : Byte))
  extra[8] = 70
  extra[9] = 69
  extra[10] = 73
  extra[11] = 49
  let h = Header::new(
    [2, 1, 1],
    mode=Float16,
    extended=b"abcd",
    extra=Bytes::from_array(extra),
  )
  let bytes = write_mrc(DensityMap::new(h, Grid::new(2, 1, 1, [1.0001, 1.001])))
  assert_true(audit_mrc(bytes).statistics_match)
  assert_eq(read_mrc(bytes).header.extra[8], 70)
  let bad = Array::makei(bytes.length(), i => bytes[i])
  put_real(bad, 84, 999.0, Little)
  assert_true(!audit_mrc(Bytes::from_array(bad)).statistics_match)
  bad[212] = 0
  assert_true(
    try {
      ignore(read_mrc(Bytes::from_array(bad)))
      false
    } catch {
      _ => true
    },
  )
  assert_true(
    try {
      ignore(Header::new([1, 1, 1], angles=[10.0, 10.0, 170.0]))
      false
    } catch {
      _ => true
    },
  )
}
