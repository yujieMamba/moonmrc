///|
fn read_word(
  data : Bytes,
  offset : Int32,
  endian : Endian,
) -> UInt32 raise MrcError {
  guard offset >= 0 && offset <= data.length() - 4 else {
    raise Truncated("32-bit word")
  }
  let mut value = 0U
  for k = 0; k < 4; k = k + 1 {
    let at = if endian == Little { offset + 3 - k } else { offset + k }
    value = (value << 8) | data[at].to_uint()
  }
  value
}

///|
fn put_word(
  data : Array[Byte],
  offset : Int32,
  word : UInt32,
  endian : Endian,
) -> Unit {
  for k = 0; k < 4; k = k + 1 {
    let shift = if endian == Little { k * 8 } else { (3 - k) * 8 }
    data[offset + k] = ((word >> shift) & 255U).to_byte()
  }
}

///|
fn read_int(
  data : Bytes,
  offset : Int32,
  endian : Endian,
) -> Int32 raise MrcError {
  read_word(data, offset, endian).reinterpret_as_int()
}

///|
fn put_int(
  data : Array[Byte],
  offset : Int32,
  value : Int32,
  endian : Endian,
) -> Unit {
  put_word(data, offset, value.reinterpret_as_uint(), endian)
}

///|
fn read_real(
  data : Bytes,
  offset : Int32,
  endian : Endian,
) -> Double raise MrcError {
  Float::reinterpret_from_uint(read_word(data, offset, endian)).to_double()
}

///|
fn put_real(
  data : Array[Byte],
  offset : Int32,
  value : Double,
  endian : Endian,
) -> Unit raise MrcError {
  let narrowed = Float::from_double(value)
  guard narrowed.to_double().is_finite() else {
    raise Invalid("float32 overflow")
  }
  put_word(data, offset, narrowed.reinterpret_as_uint(), endian)
}

///|
fn read_short(
  data : Bytes,
  offset : Int32,
  endian : Endian,
) -> Int32 raise MrcError {
  guard offset >= 0 && offset <= data.length() - 2 else {
    raise Truncated("16-bit word")
  }
  if endian == Little {
    data[offset].to_int() + data[offset + 1].to_int() * 256
  } else {
    data[offset].to_int() * 256 + data[offset + 1].to_int()
  }
}

///|
fn put_short(
  data : Array[Byte],
  offset : Int32,
  value : Int32,
  endian : Endian,
) -> Unit {
  let low = (value & 255).to_byte()
  let high = ((value >> 8) & 255).to_byte()
  data[offset] = if endian == Little { low } else { high }
  data[offset + 1] = if endian == Little { high } else { low }
}

///|
fn half_decode(bits : Int32) -> Double {
  let sign = if (bits & 32768) == 0 { 1.0 } else { -1.0 }
  let exponent = (bits >> 10) & 31
  let fraction = bits & 1023
  if exponent == 31 {
    if fraction == 0 {
      sign / 0.0
    } else {
      0.0 / 0.0
    }
  } else if exponent == 0 {
    sign * fraction.to_double() / 16777216.0
  } else {
    let mut scale = 1.0
    let power = exponent - 15
    let steps = if power < 0 { -power } else { power }
    for step = 0; step < steps; step = step + 1 {
      scale = if power < 0 { scale / 2.0 } else { scale * 2.0 }
    }
    sign * scale * (1.0 + fraction.to_double() / 1024.0)
  }
}
