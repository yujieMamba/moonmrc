///|
#derive(Eq, @debug.Debug)
pub(all) struct Histogram {
  counts : Array[Int32]
  below : Int32
  above : Int32
  low : Double
  high : Double
}

///|
pub fn Grid::histogram(
  self : Grid,
  bins : Int32,
  low : Double,
  high : Double,
) -> Histogram raise MrcError {
  guard bins > 0 && bins <= 65536 else { raise Limit("histogram bins") }
  guard low.is_finite() && high.is_finite() && low < high else {
    raise Invalid("histogram range")
  }
  let magnitude = low.abs().max(high.abs())
  let width = high / magnitude - low / magnitude
  let counts = Array::make(bins, 0)
  let mut below = 0
  let mut above = 0
  for value in self.values {
    if value < low {
      below = below + 1
    } else if value > high {
      above = above + 1
    } else {
      let fraction = (value / magnitude - low / magnitude) / width
      let index = (fraction * bins.to_double()).to_int().max(0).min(bins - 1)
      counts[index] = counts[index] + 1
    }
  }
  { counts, below, above, low, high, }
}

///|
pub fn Histogram::cdf(self : Histogram) -> Array[Double] raise MrcError {
  let mut count = 0
  for value in self.counts {
    guard value >= 0 && value <= 16_000_000 - count else {
      raise Invalid("histogram counts")
    }
    count = count + value
  }
  guard count > 0 else { raise Invalid("empty histogram") }
  let mut cumulative = 0
  self.counts.map(value => {
    cumulative = cumulative + value
    cumulative.to_double() / count.to_double()
  })
}
