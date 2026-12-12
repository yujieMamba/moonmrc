///|
#derive(@debug.Debug)
pub(all) struct Comparison {
  count : Int32
  correlation : Double
  mean_difference : Double
  rmse : Double
  maximum_absolute_difference : Double
}

///|
pub fn Grid::compare(
  self : Grid,
  other : Grid,
  mask~ : Mask = Mask::new(self.shape(), Array::make(self.size(), true)),
) -> Comparison raise MrcError {
  guard self.shape() == other.shape() && self.shape() == mask.shape else {
    raise Invalid("comparison shapes")
  }
  let selected_count = mask.count()
  guard selected_count >= 2 else {
    raise Invalid("comparison needs two selected voxels")
  }
  let left = self.masked_statistics(mask)
  let right = other.masked_statistics(mask)
  guard left.standard_deviation > 0.0 && right.standard_deviation > 0.0 else {
    raise Invalid("correlation undefined for constant map")
  }
  let mut correlation = 0.0
  let mut difference_mean = 0.0
  let mut maximum = 0.0
  let mut scale = 0.0
  let mut scaled_square_sum = 0.0
  let mut count = 0
  for i = 0; i < self.size(); i = i + 1 {
    if !mask.selected[i] {
      continue
    }
    let difference = self.values[i] - other.values[i]
    guard difference.is_finite() else {
      raise Invalid("map difference overflow")
    }
    count = count + 1
    difference_mean = difference_mean *
      ((count - 1).to_double() / count.to_double()) +
      difference / count.to_double()
    maximum = maximum.max(difference.abs())
    if difference != 0.0 {
      if difference.abs() > scale {
        let ratio = scale / difference.abs()
        scaled_square_sum = 1.0 + scaled_square_sum * ratio * ratio
        scale = difference.abs()
      } else {
        let ratio = difference / scale
        scaled_square_sum = scaled_square_sum + ratio * ratio
      }
    }
    let product = (
        self.values[i] / left.standard_deviation -
        left.mean / left.standard_deviation
      ) *
      (
        other.values[i] / right.standard_deviation -
        right.mean / right.standard_deviation
      )
    correlation = correlation + product / selected_count.to_double()
  }
  guard correlation.is_finite() && difference_mean.is_finite() else {
    raise Invalid("comparison overflow")
  }
  {
    count,
    correlation: correlation.max(-1.0).min(1.0),
    mean_difference: difference_mean,
    rmse: scale * (scaled_square_sum / count.to_double()).sqrt(),
    maximum_absolute_difference: maximum,
  }
}

///|
pub fn DensityMap::compare_registered(
  self : DensityMap,
  other : DensityMap,
  tolerance~ : Double = 1.0e-6,
) -> Comparison raise MrcError {
  guard tolerance.is_finite() &&
    tolerance >= 0.0 &&
    self.grid.shape() == other.grid.shape() else {
    raise Invalid("registration dimensions or tolerance")
  }
  for mask = 0; mask < 8; mask = mask + 1 {
    let point = Array::makei(3, i => {
      if (mask & (1 << i)) == 0 {
        0.0
      } else {
        (self.header.shape[i] - 1).to_double()
      }
    })
    let left = self.header.world(point)
    let right = other.header.world(point)
    for axis = 0; axis < 3; axis = axis + 1 {
      guard (left[axis] - right[axis]).abs() <= tolerance else {
        raise Invalid("maps are not physically registered")
      }
    }
  }
  self.grid.compare(other.grid)
}
