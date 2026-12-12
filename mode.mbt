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
  let bits = Float::from_double(value).reinterpret_as_uint()
  let sign = ((bits >> 16) & 32768U).reinterpret_as_int()
  let exponent = ((bits >> 23) & 255U).reinterpret_as_int() - 127 + 15
  let fraction = bits & 8388607U
  if exponent <= 0 {
    if exponent < -10 {
      return sign
    }
    let full = fraction | 8388608U
    let shift = 14 - exponent
    let quotient = full >> shift
    let remainder = full & ((1U << shift) - 1U)
    let midpoint = 1U << (shift - 1)
    let rounded = quotient +
      (if remainder > midpoint ||
        (remainder == midpoint && (quotient & 1U) == 1U) {
        1U
      } else {
        0U
      })
    sign | rounded.reinterpret_as_int()
  } else {
    let quotient = fraction >> 13
    let remainder = fraction & 8191U
    let rounded = quotient +
      (if remainder > 4096U || (remainder == 4096U && (quotient & 1U) == 1U) {
        1U
      } else {
        0U
      })
    sign | ((exponent << 10) + rounded.reinterpret_as_int())
  }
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
