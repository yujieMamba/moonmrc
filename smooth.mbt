///|
pub fn Grid::gaussian(
  self : Grid,
  sigma : Double,
  radius : Int32,
  boundary~ : Boundary = Clamp,
  limits~ : Limits = Limits::default(),
) -> Grid raise MrcError {
  guard sigma.is_finite() && sigma > 0.0 else {
    raise Invalid("Gaussian sigma")
  }
  guard radius >= 1 && radius <= 16 else {
    raise Limit("Gaussian radius must be 1..16")
  }
  validate_work(self.size(), 3 * (2 * radius + 1), limits)
  let weights : Array[Double] = []
  let mut total = 0.0
  for offset = -radius; offset <= radius; offset = offset + 1 {
    let distance = offset.to_double() / sigma
    let value = @math.exp(-0.5 * distance * distance)
    weights.push(value)
    total = total + value
  }
  let normalized = weights.map(value => value / total)
  let mut grid = self
  for axis = 0; axis < 3; axis = axis + 1 {
    let data : Array[Double] = []
    for z = 0; z < self.nz; z = z + 1 {
      for y = 0; y < self.ny; y = y + 1 {
        for x = 0; x < self.nx; x = x + 1 {
          let point = [x.to_double(), y.to_double(), z.to_double()]
          let center = point[axis]
          let mut value = 0.0
          for offset = -radius; offset <= radius; offset = offset + 1 {
            point[axis] = center + offset.to_double()
            value = value +
              normalized[offset + radius] * grid.nearest(point, boundary~)
          }
          data.push(value)
        }
      }
    }
    grid = Grid::new(self.nx, self.ny, self.nz, data, limits~)
  }
  grid
}
