///|
test "endian words signed shorts and IEEE binary16" {
  let b = Array::make(12, (0 : Byte))
  for endian in [Little, Big] {
    put_int(b, 0, -17, endian)
    assert_eq(read_int(Bytes::from_array(b), 0, endian), -17)
    put_real(b, 4, 1.25, endian)
    assert_eq(read_real(Bytes::from_array(b), 4, endian), 1.25)
    put_short(b, 8, 65535, endian)
    assert_eq(read_short(Bytes::from_array(b), 8, endian), 65535)
  }
  assert_eq(half_decode(15360), 1.0)
  assert_eq(half_decode(1), 1.0 / 16777216.0)
  assert_true(half_decode(31744).is_inf())
  assert_true(
    try {
      ignore(read_word(Bytes::from_array(b), 10, Little))
      false
    } catch {
      _ => true
    },
  )
}
