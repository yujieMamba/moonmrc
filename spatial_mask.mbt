///|
pub fn DensityMap::sphere_mask(
  self : DensityMap,
  center : Array[Double],
  radius : Double,
  limits~ : Limits = Limits::default(),
) -> Mask raise MrcError {
  validate_vector(center, 3)
  guard radius.is_finite() && radius > 0.0 else {
    raise Invalid("sphere radius")
  }
  validate_work(self.grid.size(), 32, limits)
  let selected : Array[Bool] = []
  for z = 0; z < self.grid.nz; z = z + 1 {
    for y = 0; y < self.grid.ny; y = y + 1 {
      for x = 0; x < self.grid.nx; x = x + 1 {
        let world = self.header.world([
          x.to_double(),
          y.to_double(),
          z.to_double(),
        ])
        let distance = Array::makei(3, i => (world[i] - center[i]) / radius)
        selected.push(
          distance[0] * distance[0] +
          distance[1] * distance[1] +
          distance[2] * distance[2] <=
          1.0,
        )
      }
    }
  }
  Mask::new(self.grid.shape(), selected, limits~)
}

///|
pub fn DensityMap::box_mask(
  self : DensityMap,
  low : Array[Double],
  high : Array[Double],
  limits~ : Limits = Limits::default(),
) -> Mask raise MrcError {
  validate_vector(low, 3)
  validate_vector(high, 3)
  for i = 0; i < 3; i = i + 1 {
    guard low[i] <= high[i] else { raise Invalid("world box bounds") }
  }
  validate_work(self.grid.size(), 32, limits)
  let selected : Array[Bool] = []
  for z = 0; z < self.grid.nz; z = z + 1 {
    for y = 0; y < self.grid.ny; y = y + 1 {
      for x = 0; x < self.grid.nx; x = x + 1 {
        let point = self.header.world([
          x.to_double(),
          y.to_double(),
          z.to_double(),
        ])
        let mut inside = true
        for i = 0; i < 3; i = i + 1 {
          if point[i] < low[i] || point[i] > high[i] {
            inside = false
          }
        }
        selected.push(inside)
      }
    }
  }
  Mask::new(self.grid.shape(), selected, limits~)
}
