///|
#derive(Eq, @debug.Debug)
pub(all) enum Mode {
  Int8
  Int16
  Float32
  UInt16
  Float16
}

///|
pub fn Mode::number(self : Mode) -> Int32 {
  match self {
    Int8 => 0
    Int16 => 1
    Float32 => 2
    UInt16 => 6
    Float16 => 12
  }
}

///|
pub fn Mode::width(self : Mode) -> Int32 {
  match self {
    Int8 => 1
    Float32 => 4
    _ => 2
  }
}

///|
fn parse_mode(number : Int32) -> Mode raise MrcError {
  match number {
    0 => Int8
    1 => Int16
    2 => Float32
    6 => UInt16
    12 => Float16
    _ => raise Unsupported("complex, packed or unknown MRC mode")
  }
}

///|
fn half_encode(value : Double) -> Int32 raise MrcError {
  guard value.is_finite() && value.abs() <= 65504.0 else {
    raise Invalid("float16 range")
  }
  let sign = ((Float::from_double(value).reinterpret_as_uint() >> 16) & 32768U).reinterpret_as_int()
  let target = value.abs()
  let mut low = 0
  let mut high = 31743
  while low < high {
    let middle = (low + high + 1) / 2
    if half_decode(middle) <= target {
      low = middle
    } else {
      high = middle - 1
    }
  }
  if low == 31743 {
    return sign | low
  }
  let below = half_decode(low)
  let above = half_decode(low + 1)
  let midpoint = (below + above) / 2.0
  let rounded = if target > midpoint || (target == midpoint && (low & 1) == 1) {
    low + 1
  } else {
    low
  }
  sign | rounded
}

///|
fn decode_voxel(
  data : Bytes,
  offset : Int32,
  mode : Mode,
  endian : Endian,
) -> Double raise MrcError {
  let value = match mode {
    Int8 => {
      guard offset >= 0 && offset < data.length() else {
        raise Truncated("int8 voxel")
      }
      let raw = data[offset].to_int()
      (if raw >= 128 { raw - 256 } else { raw }).to_double()
    }
    Int16 => {
      let raw = read_short(data, offset, endian)
      (if raw >= 32768 { raw - 65536 } else { raw }).to_double()
    }
    UInt16 => read_short(data, offset, endian).to_double()
    Float32 => read_real(data, offset, endian)
    Float16 => half_decode(read_short(data, offset, endian))
  }
  guard value.is_finite() else { raise Invalid("non-finite voxel") }
  value
}

///|
fn encode_voxel(
  data : Array[Byte],
  offset : Int32,
  value : Double,
  mode : Mode,
  endian : Endian,
) -> Unit raise MrcError {
  guard value.is_finite() else { raise Invalid("non-finite voxel") }
  match mode {
    Float32 => put_real(data, offset, value, endian)
    Float16 => put_short(data, offset, half_encode(value), endian)
    _ => {
      let (low, high) = match mode {
        Int8 => (-128.0, 127.0)
        Int16 => (-32768.0, 32767.0)
        _ => (0.0, 65535.0)
      }
      guard value >= low && value <= high && value == value.to_int().to_double() else {
        raise Invalid("integer voxel range or fraction")
      }
      if mode == Int8 {
        data[offset] = (value.to_int() & 255).to_byte()
      } else {
        put_short(data, offset, value.to_int(), endian)
      }
    }
  }
}
