///|
pub fn DensityMap::replace_grid(
  self : DensityMap,
  grid : Grid,
) -> DensityMap raise MrcError {
  guard grid.shape() == self.header.shape else {
    raise Invalid("replacement shape")
  }
  DensityMap::new(self.header, grid)
}

///|
pub fn Grid::affine(
  self : Grid,
  scale : Double,
  offset : Double,
) -> Grid raise MrcError {
  guard scale.is_finite() && offset.is_finite() else {
    raise Invalid("affine parameters")
  }
  let values = self.values.map(value => value * scale + offset)
  Grid::new(self.nx, self.ny, self.nz, values)
}

///|
pub fn Grid::clamp(
  self : Grid,
  low : Double,
  high : Double,
) -> Grid raise MrcError {
  guard low.is_finite() && high.is_finite() && low <= high else {
    raise Invalid("clamp interval")
  }
  Grid::new(
    self.nx,
    self.ny,
    self.nz,
    self.values.map(value => value.max(low).min(high)),
  )
}

///|
pub fn Grid::standardize(self : Grid) -> Grid raise MrcError {
  let stats = self.statistics()
  guard stats.standard_deviation > 0.0 else {
    raise Invalid("constant density has no z-score")
  }
  let scale = stats.standard_deviation
  let values = self.values.map(value => value / scale - stats.mean / scale)
  Grid::new(self.nx, self.ny, self.nz, values)
}

///|
pub fn Grid::normalize_range(
  self : Grid,
  low : Double,
  high : Double,
) -> Grid raise MrcError {
  guard low.is_finite() && high.is_finite() && low < high else {
    raise Invalid("target range")
  }
  let stats = self.statistics()
  guard stats.minimum < stats.maximum else {
    raise Invalid("constant density range")
  }
  let magnitude = stats.minimum.abs().max(stats.maximum.abs())
  let left = stats.minimum / magnitude
  let width = stats.maximum / magnitude - left
  let values = self.values.map(value => {
    let fraction = (value / magnitude - left) / width
    low * (1.0 - fraction) + high * fraction
  })
  Grid::new(self.nx, self.ny, self.nz, values)
}
