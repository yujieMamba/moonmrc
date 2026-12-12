///|
pub fn DensityMap::resample(
  self : DensityMap,
  target : Header,
  boundary~ : Boundary = Fill(0.0),
  limits~ : Limits = Limits::default(),
) -> DensityMap raise MrcError {
  let shape = target.shape
  let count = volume_size(shape[0], shape[1], shape[2], limits)
  validate_work(count, 64, limits)
  let data : Array[Double] = []
  let source_shape = self.grid.shape()
  for z = 0; z < shape[2]; z = z + 1 {
    for y = 0; y < shape[1]; y = y + 1 {
      for x = 0; x < shape[0]; x = x + 1 {
        let world = target.world([x.to_double(), y.to_double(), z.to_double()])
        let point = self.header.grid_coordinates(world)
        for axis = 0; axis < 3; axis = axis + 1 {
          let last = (source_shape[axis] - 1).to_double()
          if point[axis] < 0.0 && point[axis] > -1.0e-10 {
            point[axis] = 0.0
          }
          if point[axis] > last && point[axis] < last + 1.0e-10 {
            point[axis] = last
          }
        }
        data.push(self.grid.trilinear(point, boundary~))
      }
    }
  }
  let grid = Grid::new(shape[0], shape[1], shape[2], data, limits~)
  let map = DensityMap::new(target, grid)
  derive_map(
    map,
    grid,
    target.axes,
    target.starts,
    target.origin,
    target.sampling,
    limits,
  )
}
