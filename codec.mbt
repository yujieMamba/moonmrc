///|
#derive(@debug.Debug)
pub struct DensityMap {
  header : Header
  grid : Grid
}

///|
pub fn DensityMap::new(
  header : Header,
  grid : Grid,
) -> DensityMap raise MrcError {
  guard header.shape == grid.shape() else {
    raise Invalid("header and grid shapes differ")
  }
  { header, grid, }
}

///|
pub fn DensityMap::header(self : DensityMap) -> Header {
  self.header
}

///|
pub fn DensityMap::grid(self : DensityMap) -> Grid {
  self.grid
}

///|
pub fn read_mrc(
  data : Bytes,
  limits~ : Limits = Limits::default(),
  allow_trailing~ : Bool = false,
) -> DensityMap raise MrcError {
  let header = read_header(data, limits~)
  let shape = header.shape
  let size = volume_size(shape[0], shape[1], shape[2], limits)
  let offset = 1024 + header.extended.length()
  let count = size * header.mode.width()
  guard data.length() - offset >= count else { raise Truncated("voxel data") }
  guard allow_trailing || data.length() - offset == count else {
    raise Invalid("trailing bytes")
  }
  let values : Array[Double] = []
  for i = 0; i < size; i = i + 1 {
    values.push(
      decode_voxel(
        data,
        offset + i * header.mode.width(),
        header.mode,
        header.endian,
      ),
    )
  }
  DensityMap::new(
    header,
    Grid::new(shape[0], shape[1], shape[2], values, limits~),
  )
}

///|
pub fn write_mrc(
  map : DensityMap,
  mode~ : Mode = map.header.mode,
  endian~ : Endian = map.header.endian,
  limits~ : Limits = Limits::default(),
) -> Bytes raise MrcError {
  let header = map.header
  let grid = map.grid
  ignore(volume_size(grid.nx, grid.ny, grid.nz, limits))
  guard header.extended.length() <= limits.max_extended_bytes else {
    raise Limit("extended header")
  }
  let offset = 1024 + header.extended.length()
  let data = Array::make(offset + grid.size() * mode.width(), (0 : Byte))
  for i = 0; i < 3; i = i + 1 {
    put_int(data, i * 4, header.shape[i], endian)
    put_int(data, 16 + i * 4, header.starts[i], endian)
    put_int(data, 28 + i * 4, header.sampling[i], endian)
    put_real(data, 40 + i * 4, header.cell[i], endian)
    put_real(data, 52 + i * 4, header.angles[i], endian)
    put_int(data, 64 + i * 4, header.axes[i], endian)
    put_real(data, 196 + i * 4, header.origin[i], endian)
  }
  put_int(data, 12, mode.number(), endian)
  put_int(data, 88, header.space_group, endian)
  put_int(data, 92, header.extended.length(), endian)
  for i = 0; i < 100; i = i + 1 {
    data[96 + i] = header.extra[i]
  }
  put_int(data, 108, if mode == Float16 { 20141 } else { 20140 }, endian)
  data[208] = 77
  data[209] = 65
  data[210] = 80
  data[211] = 32
  data[212] = if endian == Little { 68 } else { 17 }
  data[213] = if endian == Little { 68 } else { 17 }
  put_int(data, 220, header.labels.length(), endian)
  for line = 0; line < header.labels.length(); line = line + 1 {
    let label = header.labels[line]
    for pos = 0; pos < label.length(); pos = pos + 1 {
      data[224 + line * 80 + pos] = label[pos].to_int().to_byte()
    }
  }
  for i = 0; i < header.extended.length(); i = i + 1 {
    data[1024 + i] = header.extended[i]
  }
  let mut low = grid.values[0]
  let mut high = low
  let mut mean = 0.0
  let mut m2 = 0.0
  for i = 0; i < grid.size(); i = i + 1 {
    encode_voxel(data, offset + i * mode.width(), grid.values[i], mode, endian)
    let value = decode_voxel(
      Bytes::from_array(
        data[offset + i * mode.width():offset + (i + 1) * mode.width()],
      ),
      0,
      mode,
      endian,
    )
    if i == 0 {
      low = value
      high = value
    }
    if value < low {
      low = value
    }
    if value > high {
      high = value
    }
    let delta = value - mean
    mean = mean + delta / (i + 1).to_double()
    m2 = m2 + delta * (value - mean)
  }
  put_real(data, 76, low, endian)
  put_real(data, 80, high, endian)
  put_real(data, 84, mean, endian)
  put_real(data, 216, (m2 / grid.size().to_double()).sqrt(), endian)
  Bytes::from_array(data)
}
