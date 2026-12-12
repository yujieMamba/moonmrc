///|
pub fn DensityMap::reorder(
  self : DensityMap,
  order : Array[Int32],
  limits~ : Limits = Limits::default(),
) -> DensityMap raise MrcError {
  guard order.length() == 3 else { raise Invalid("permutation length") }
  for i = 0; i < 3; i = i + 1 {
    guard order[i] >= 0 && order[i] < 3 else {
      raise Invalid("permutation axis")
    }
    for j = 0; j < i; j = j + 1 {
      guard order[i] != order[j] else { raise Invalid("duplicate permutation") }
    }
  }
  let shape = order.map(axis => self.header.shape[axis])
  ignore(volume_size(shape[0], shape[1], shape[2], limits))
  let data : Array[Double] = []
  let old = [0, 0, 0]
  for z = 0; z < shape[2]; z = z + 1 {
    for y = 0; y < shape[1]; y = y + 1 {
      for x = 0; x < shape[0]; x = x + 1 {
        old[order[0]] = x
        old[order[1]] = y
        old[order[2]] = z
        data.push(self.grid.at(old[0], old[1], old[2]))
      }
    }
  }
  let grid = Grid::new(shape[0], shape[1], shape[2], data, limits~)
  derive_map(
    self,
    grid,
    order.map(axis => self.header.axes[axis]),
    order.map(axis => self.header.starts[axis]),
    self.header.origin,
    self.header.sampling,
    limits,
  )
}

///|
pub fn DensityMap::canonical_axes(
  self : DensityMap,
  limits~ : Limits = Limits::default(),
) -> DensityMap raise MrcError {
  let order = [0, 0, 0]
  for i = 0; i < 3; i = i + 1 {
    order[self.header.axes[i] - 1] = i
  }
  self.reorder(order, limits~)
}
