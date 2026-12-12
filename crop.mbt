///|
fn derive_map(
  map : DensityMap,
  grid : Grid,
  axes : Array[Int32],
  starts : Array[Int32],
  origin : Array[Double],
  sampling : Array[Int32],
  limits : Limits,
) -> DensityMap raise MrcError {
  let source = map.header
  let header = Header::new(
    grid.shape(),
    cell=source.cell,
    angles=source.angles,
    axes~,
    starts~,
    origin~,
    sampling~,
    mode=source.mode,
    endian=source.endian,
    space_group=source.space_group,
    labels=source.labels,
    limits~,
  )
  DensityMap::new(header, grid)
}

///|
pub fn DensityMap::crop(
  self : DensityMap,
  start : Array[Int32],
  shape : Array[Int32],
  limits~ : Limits = Limits::default(),
) -> DensityMap raise MrcError {
  guard start.length() == 3 && shape.length() == 3 else {
    raise Invalid("crop vectors")
  }
  let count = volume_size(shape[0], shape[1], shape[2], limits)
  for axis = 0; axis < 3; axis = axis + 1 {
    guard start[axis] >= 0 &&
      shape[axis] <= self.header.shape[axis] &&
      start[axis] <= self.header.shape[axis] - shape[axis] else {
      raise Invalid("crop outside map")
    }
  }
  let data : Array[Double] = []
  for z = 0; z < shape[2]; z = z + 1 {
    for y = 0; y < shape[1]; y = y + 1 {
      for x = 0; x < shape[0]; x = x + 1 {
        data.push(self.grid.at(x + start[0], y + start[1], z + start[2]))
      }
    }
  }
  guard data.length() == count else { raise Invalid("crop internal count") }
  let origin = self.header.world(start.map(value => value.to_double()))
  let grid = Grid::new(shape[0], shape[1], shape[2], data, limits~)
  derive_map(
    self,
    grid,
    self.header.axes,
    [0, 0, 0],
    origin,
    self.header.sampling,
    limits,
  )
}
