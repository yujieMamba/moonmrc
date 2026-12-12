///|
#derive(@debug.Debug)
pub struct Header {
  shape : Array[Int32]
  mode : Mode
  endian : Endian
  starts : Array[Int32]
  sampling : Array[Int32]
  cell : Array[Double]
  angles : Array[Double]
  axes : Array[Int32]
  origin : Array[Double]
  space_group : Int32
  labels : Array[String]
  extra : Bytes
  extended : Bytes
}

///|
pub fn Header::new(
  shape : Array[Int32],
  cell~ : Array[Double] = [1.0, 1.0, 1.0],
  angles~ : Array[Double] = [90.0, 90.0, 90.0],
  sampling~ : Array[Int32] = shape,
  axes~ : Array[Int32] = [1, 2, 3],
  starts~ : Array[Int32] = [0, 0, 0],
  origin~ : Array[Double] = [0.0, 0.0, 0.0],
  mode~ : Mode = Float32,
  endian~ : Endian = Little,
  space_group~ : Int32 = 1,
  labels~ : Array[String] = [],
  extended~ : Bytes = b"",
  extra~ : Bytes = Bytes::make(100, 0),
  limits~ : Limits = Limits::default(),
) -> Header raise MrcError {
  guard shape.length() == 3 &&
    starts.length() == 3 &&
    sampling.length() == 3 &&
    axes.length() == 3 else {
    raise Invalid("header vector length")
  }
  ignore(volume_size(shape[0], shape[1], shape[2], limits))
  validate_vector(cell, 3)
  validate_vector(angles, 3)
  validate_vector(origin, 3)
  for i = 0; i < 3; i = i + 1 {
    guard cell[i] > 0.0 && sampling[i] > 0 else {
      raise Invalid("cell or sampling")
    }
    guard angles[i] > 0.0 && angles[i] < 180.0 else {
      raise Invalid("cell angle")
    }
    guard starts[i] >= -16_000_000 && starts[i] <= 16_000_000 else {
      raise Limit("grid start")
    }
    guard axes[i] >= 1 && axes[i] <= 3 else { raise Invalid("axis identifier") }
    for j = 0; j < i; j = j + 1 {
      guard axes[i] != axes[j] else { raise Invalid("duplicate axis") }
    }
  }
  guard space_group >= 0 && space_group <= 230 else {
    raise Unsupported("space group or volume stack")
  }
  guard extended.length() <= limits.max_extended_bytes &&
    extended.length() % 4 == 0 else {
    raise Limit("extended header length or alignment")
  }
  guard labels.length() <= 10 else { raise Invalid("too many labels") }
  for label in labels {
    guard label.length() <= 80 else {
      raise Invalid("label exceeds 80 ASCII bytes")
    }
    for ch in label {
      guard ch.to_int() >= 32 && ch.to_int() <= 126 else {
        raise Invalid("labels must be printable ASCII")
      }
    }
  }
  guard extra.length() == 100 else {
    raise Invalid("reserved header must be 100 bytes")
  }
  let result : Header = {
    shape: shape.copy(),
    mode,
    endian,
    starts: starts.copy(),
    sampling: sampling.copy(),
    cell: cell.copy(),
    angles: angles.copy(),
    axes: axes.copy(),
    origin: origin.copy(),
    space_group,
    labels: labels.copy(),
    extended,
    extra,
  }
  ignore(result.basis())
  result
}

///|
pub fn Header::shape(self : Header) -> Array[Int32] {
  self.shape.copy()
}

///|
pub fn Header::mode(self : Header) -> Mode {
  self.mode
}

///|
pub fn Header::endian(self : Header) -> Endian {
  self.endian
}

///|
pub fn Header::axes(self : Header) -> Array[Int32] {
  self.axes.copy()
}

///|
pub fn Header::starts(self : Header) -> Array[Int32] {
  self.starts.copy()
}

///|
pub fn Header::sampling(self : Header) -> Array[Int32] {
  self.sampling.copy()
}

///|
pub fn Header::cell(self : Header) -> Array[Double] {
  self.cell.copy()
}

///|
pub fn Header::angles(self : Header) -> Array[Double] {
  self.angles.copy()
}

///|
pub fn Header::origin(self : Header) -> Array[Double] {
  self.origin.copy()
}

///|
pub fn Header::labels(self : Header) -> Array[String] {
  self.labels.copy()
}

///|
pub fn Header::extra(self : Header) -> Bytes {
  self.extra
}

///|
pub fn Header::extended(self : Header) -> Bytes {
  self.extended
}

///|
pub fn Header::space_group(self : Header) -> Int32 {
  self.space_group
}

///|
pub fn read_header(
  data : Bytes,
  limits~ : Limits = Limits::default(),
) -> Header raise MrcError {
  limits.validate()
  guard data.length() >= 1024 else { raise Truncated("MRC header") }
  guard data[208] == 77 && data[209] == 65 && data[210] == 80 && data[211] == 32 else {
    raise Invalid("MAP signature")
  }
  let endian = if data[212] == 68 && (data[213] == 65 || data[213] == 68) {
    Little
  } else if data[212] == 17 && data[213] == 17 {
    Big
  } else {
    raise Unsupported("unknown machine stamp; no endian guessing")
  }
  let shape = [
    read_int(data, 0, endian),
    read_int(data, 4, endian),
    read_int(data, 8, endian),
  ]
  ignore(volume_size(shape[0], shape[1], shape[2], limits))
  let mode = parse_mode(read_int(data, 12, endian))
  let extra = read_int(data, 92, endian)
  guard extra >= 0 && extra <= limits.max_extended_bytes && extra % 4 == 0 else {
    raise Limit("extended header size")
  }
  guard data.length() - 1024 >= extra else {
    raise Truncated("extended header")
  }
  let count = read_int(data, 220, endian)
  guard count >= 0 && count <= 10 else { raise Invalid("label count") }
  let labels : Array[String] = []
  for line = 0; line < count; line = line + 1 {
    let mut text = ""
    for pos = 0; pos < 80; pos = pos + 1 {
      let ch = data[224 + 80 * line + pos].to_int()
      guard ch == 0 || (ch >= 32 && ch <= 126) else {
        raise Invalid("non-ASCII label")
      }
      text = text +
        (if ch == 0 { " " } else { ch.unsafe_to_char().to_string() })
    }
    labels.push(text.trim().to_owned())
  }
  let header = Header::new(
    shape,
    mode~,
    endian~,
    starts=[
      read_int(data, 16, endian),
      read_int(data, 20, endian),
      read_int(data, 24, endian),
    ],
    sampling=[
      read_int(data, 28, endian),
      read_int(data, 32, endian),
      read_int(data, 36, endian),
    ],
    cell=[
      read_real(data, 40, endian),
      read_real(data, 44, endian),
      read_real(data, 48, endian),
    ],
    angles=[
      read_real(data, 52, endian),
      read_real(data, 56, endian),
      read_real(data, 60, endian),
    ],
    axes=[
      read_int(data, 64, endian),
      read_int(data, 68, endian),
      read_int(data, 72, endian),
    ],
    origin=[
      read_real(data, 196, endian),
      read_real(data, 200, endian),
      read_real(data, 204, endian),
    ],
    space_group=read_int(data, 88, endian),
    labels~,
    extra=Bytes::from_array(Array::makei(100, i => data[96 + i])),
    extended=Bytes::from_array(Array::makei(extra, i => data[1024 + i])),
    limits~,
  )
  header
}
