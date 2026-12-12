///|
#derive(@debug.Debug)
pub(all) struct SpatialMoments {
  total_weight : Double
  center : Array[Double]
  covariance : Array[Array[Double]]
}

///|
pub fn DensityMap::spatial_moments(
  self : DensityMap,
  threshold~ : Double = 0.0,
  limits~ : Limits = Limits::default(),
) -> SpatialMoments raise MrcError {
  guard threshold.is_finite() else { raise Invalid("moment threshold") }
  validate_work(self.grid.size(), 64, limits)
  let mut scale = 0.0
  for value in self.grid.values {
    if value > threshold {
      scale = scale.max(value)
    }
  }
  guard scale > 0.0 else { raise Invalid("no positive selected density") }
  let center = [0.0, 0.0, 0.0]
  let covariance = [[0.0, 0.0, 0.0], [0.0, 0.0, 0.0], [0.0, 0.0, 0.0]]
  let mut total = 0.0
  for z = 0; z < self.grid.nz; z = z + 1 {
    for y = 0; y < self.grid.ny; y = y + 1 {
      for x = 0; x < self.grid.nx; x = x + 1 {
        let value = self.grid.at(x, y, z)
        if value <= threshold || value <= 0.0 {
          continue
        }
        let weight = value / scale
        let next = total + weight
        let point = self.header.world([
          x.to_double(),
          y.to_double(),
          z.to_double(),
        ])
        let delta = Array::makei(3, i => point[i] - center[i])
        for i = 0; i < 3; i = i + 1 {
          center[i] = center[i] + weight / next * delta[i]
        }
        for i = 0; i < 3; i = i + 1 {
          for j = 0; j < 3; j = j + 1 {
            covariance[i][j] = covariance[i][j] +
              weight * delta[i] * (point[j] - center[j])
          }
        }
        total = next
      }
    }
  }
  for i = 0; i < 3; i = i + 1 {
    for j = 0; j < 3; j = j + 1 {
      covariance[i][j] = covariance[i][j] / total
    }
  }
  let total_weight = total * scale
  guard total_weight.is_finite() else { raise Invalid("total mass overflow") }
  validate_vector(center, 3)
  for row in covariance {
    validate_vector(row, 3)
  }
  { total_weight, center, covariance, }
}
