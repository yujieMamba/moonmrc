///|
pub fn Header::basis(self : Header) -> Array[Array[Double]] raise MrcError {
  let alpha = self.angles[0] * @math.PI / 180.0
  let beta = self.angles[1] * @math.PI / 180.0
  let gamma = self.angles[2] * @math.PI / 180.0
  let ca = @math.cos(alpha)
  let cb = @math.cos(beta)
  let cg = @math.cos(gamma)
  let sg = @math.sin(gamma)
  guard sg.abs() > 1.0e-12 else { raise Invalid("degenerate cell gamma") }
  let cy = (ca - cb * cg) / sg
  let cz2 = 1.0 - cb * cb - cy * cy
  guard cz2 > 1.0e-12 else {
    raise Invalid("cell angles do not form a positive volume")
  }
  let basis = [
    [self.cell[0], 0.0, 0.0],
    [self.cell[1] * cg, self.cell[1] * sg, 0.0],
    [self.cell[2] * cb, self.cell[2] * cy, self.cell[2] * cz2.sqrt()],
  ]
  for vector in basis {
    validate_vector(vector, 3)
  }
  basis
}

///|
pub fn Header::world(
  self : Header,
  grid : Array[Double],
) -> Array[Double] raise MrcError {
  validate_vector(grid, 3)
  let basis = self.basis()
  let point = self.origin.copy()
  for column = 0; column < 3; column = column + 1 {
    let axis = self.axes[column] - 1
    let fraction = (grid[column] + self.starts[column].to_double()) /
      self.sampling[axis].to_double()
    for coordinate = 0; coordinate < 3; coordinate = coordinate + 1 {
      point[coordinate] = point[coordinate] + basis[axis][coordinate] * fraction
    }
  }
  validate_vector(point, 3)
  point
}

///|
pub fn Header::grid_coordinates(
  self : Header,
  world : Array[Double],
) -> Array[Double] raise MrcError {
  validate_vector(world, 3)
  let basis = self.basis()
  let shifted = Array::makei(3, i => world[i] - self.origin[i])
  let fz = shifted[2] / basis[2][2]
  let fy = (shifted[1] - fz * basis[2][1]) / basis[1][1]
  let fx = (shifted[0] - fy * basis[1][0] - fz * basis[2][0]) / basis[0][0]
  let fractions = [fx, fy, fz]
  let result = Array::makei(3, i => {
    fractions[self.axes[i] - 1] * self.sampling[self.axes[i] - 1].to_double() -
    self.starts[i].to_double()
  })
  validate_vector(result, 3)
  result
}

///|
pub fn Header::voxel_volume(self : Header) -> Double raise MrcError {
  let basis = self.basis()
  let volume = basis[0][0] /
    self.sampling[0].to_double() *
    (basis[1][1] / self.sampling[1].to_double()) *
    (basis[2][2] / self.sampling[2].to_double())
  guard volume.is_finite() && volume > 0.0 else {
    raise Invalid("voxel volume overflow or underflow")
  }
  volume
}

///|
pub fn Header::bounds(self : Header) -> Array[Array[Double]] raise MrcError {
  let low = self.world([0.0, 0.0, 0.0])
  let high = low.copy()
  for mask = 0; mask < 8; mask = mask + 1 {
    let corner = Array::makei(3, i => {
      if (mask & (1 << i)) != 0 {
        (self.shape[i] - 1).to_double()
      } else {
        0.0
      }
    })
    let point = self.world(corner)
    for axis = 0; axis < 3; axis = axis + 1 {
      if point[axis] < low[axis] {
        low[axis] = point[axis]
      }
      if point[axis] > high[axis] {
        high[axis] = point[axis]
      }
    }
  }
  [low, high]
}
