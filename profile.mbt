///|
#derive(@debug.Debug)
pub(all) struct RadialProfile {
  counts : Array[Int32]
  means : Array[Double]
  below : Int32
  above : Int32
}

///|
pub fn DensityMap::radial_profile(
  self : DensityMap,
  center : Array[Double],
  edges : Array[Double],
  limits~ : Limits = Limits::default(),
) -> RadialProfile raise MrcError {
  validate_vector(center, 3)
  guard edges.length() >= 2 && edges.length() <= 4097 else {
    raise Limit("radial edges")
  }
  for i = 0; i < edges.length(); i = i + 1 {
    guard edges[i].is_finite() && edges[i] >= 0.0 else {
      raise Invalid("radial edge")
    }
    if i > 0 {
      guard edges[i] > edges[i - 1] else {
        raise Invalid("radial edges must increase")
      }
    }
  }
  validate_work(self.grid.size(), 64, limits)
  let counts = Array::make(edges.length() - 1, 0)
  let means = Array::make(edges.length() - 1, 0.0)
  let mut below = 0
  let mut above = 0
  for z = 0; z < self.grid.nz; z = z + 1 {
    for y = 0; y < self.grid.ny; y = y + 1 {
      for x = 0; x < self.grid.nx; x = x + 1 {
        let world = self.header.world([
          x.to_double(),
          y.to_double(),
          z.to_double(),
        ])
        let delta = Array::makei(3, i => world[i] - center[i])
        let scale = delta[0].abs().max(delta[1].abs()).max(delta[2].abs())
        let distance = if scale == 0.0 {
          0.0
        } else {
          scale *
          (@math.pow(delta[0] / scale, 2.0) +
          @math.pow(delta[1] / scale, 2.0) +
          @math.pow(delta[2] / scale, 2.0)).sqrt()
        }
        if distance < edges[0] {
          below = below + 1
          continue
        }
        if distance > edges[edges.length() - 1] {
          above = above + 1
          continue
        }
        let mut low = 0
        let mut high = edges.length() - 1
        while high - low > 1 {
          let middle = (low + high) / 2
          if distance < edges[middle] {
            high = middle
          } else {
            low = middle
          }
        }
        let index = low.min(counts.length() - 1)
        counts[index] = counts[index] + 1
        let count = counts[index].to_double()
        means[index] = means[index] * ((count - 1.0) / count) +
          self.grid.at(x, y, z) / count
      }
    }
  }
  for value in means {
    guard value.is_finite() else { raise Invalid("radial mean overflow") }
  }
  { counts, means, below, above, }
}
