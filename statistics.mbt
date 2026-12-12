///|
#derive(@debug.Debug)
pub(all) struct Statistics {
  count : Int32
  minimum : Double
  maximum : Double
  mean : Double
  standard_deviation : Double
  rms : Double
}

///|
pub fn Grid::statistics(self : Grid) -> Statistics raise MrcError {
  let mut scale = 0.0
  let mut minimum = self.values[0]
  let mut maximum = minimum
  for value in self.values {
    if value.abs() > scale {
      scale = value.abs()
    }
    if value < minimum {
      minimum = value
    }
    if value > maximum {
      maximum = value
    }
  }
  let mut mean = 0.0
  let mut m2 = 0.0
  let mut square_mean = 0.0
  if scale > 0.0 {
    for i = 0; i < self.size(); i = i + 1 {
      let value = self.values[i] / scale
      let delta = value - mean
      mean = mean + delta / (i + 1).to_double()
      m2 = m2 + delta * (value - mean)
      square_mean = square_mean +
        (value * value - square_mean) / (i + 1).to_double()
    }
  }
  let variance = (m2 / self.size().to_double()).max(0.0)
  let result : Statistics = {
    count: self.size(),
    minimum,
    maximum,
    mean: mean * scale,
    standard_deviation: variance.sqrt() * scale,
    rms: square_mean.max(0.0).sqrt() * scale,
  }
  guard result.mean.is_finite() &&
    result.standard_deviation.is_finite() &&
    result.rms.is_finite() else {
    raise Invalid("statistics overflow")
  }
  result
}

///|
pub fn Grid::quantile(
  self : Grid,
  probability : Double,
) -> Double raise MrcError {
  guard probability.is_finite() && probability >= 0.0 && probability <= 1.0 else {
    raise Invalid("quantile probability")
  }
  let values = self.values.copy()
  values.sort()
  let position = probability * (values.length() - 1).to_double()
  let lower = position.to_int()
  let upper = (lower + 1).min(values.length() - 1)
  let weight = position - lower.to_double()
  values[lower] * (1.0 - weight) + values[upper] * weight
}
