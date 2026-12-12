///|
#derive(@debug.Debug)
pub struct Mask {
  shape : Array[Int32]
  selected : Array[Bool]
}

///|
pub fn Mask::new(
  shape : Array[Int32],
  selected : Array[Bool],
  limits~ : Limits = Limits::default(),
) -> Mask raise MrcError {
  guard shape.length() == 3 else { raise Invalid("mask shape") }
  guard selected.length() == volume_size(shape[0], shape[1], shape[2], limits) else {
    raise Invalid("mask length")
  }
  { shape: shape.copy(), selected: selected.copy(), }
}

///|
pub fn Mask::values(self : Mask) -> Array[Bool] {
  self.selected.copy()
}

///|
pub fn Mask::shape(self : Mask) -> Array[Int32] {
  self.shape.copy()
}

///|
pub fn Mask::count(self : Mask) -> Int32 {
  let mut count = 0
  for value in self.selected {
    if value {
      count = count + 1
    }
  }
  count
}

///|
pub fn Grid::threshold(
  self : Grid,
  low : Double,
  high : Double,
) -> Mask raise MrcError {
  guard low.is_finite() && high.is_finite() && low <= high else {
    raise Invalid("threshold bounds")
  }
  Mask::new(
    self.shape(),
    self.values.map(value => value >= low && value <= high),
  )
}

///|
pub fn Mask::intersection(self : Mask, other : Mask) -> Mask raise MrcError {
  guard self.shape == other.shape else { raise Invalid("mask shapes differ") }
  Mask::new(
    self.shape,
    Array::makei(self.selected.length(), i => {
      self.selected[i] && other.selected[i]
    }),
  )
}

///|
pub fn Mask::union(self : Mask, other : Mask) -> Mask raise MrcError {
  guard self.shape == other.shape else { raise Invalid("mask shapes differ") }
  Mask::new(
    self.shape,
    Array::makei(self.selected.length(), i => {
      self.selected[i] || other.selected[i]
    }),
  )
}

///|
pub fn Mask::complement(self : Mask) -> Mask raise MrcError {
  Mask::new(self.shape, self.selected.map(value => !value))
}

///|
pub fn Grid::apply_mask(
  self : Grid,
  mask : Mask,
  outside~ : Double = 0.0,
) -> Grid raise MrcError {
  guard self.shape() == mask.shape && outside.is_finite() else {
    raise Invalid("mask shape or fill")
  }
  Grid::new(
    self.nx,
    self.ny,
    self.nz,
    Array::makei(self.size(), i => {
      if mask.selected[i] {
        self.values[i]
      } else {
        outside
      }
    }),
  )
}

///|
pub fn Grid::masked_statistics(
  self : Grid,
  mask : Mask,
) -> Statistics raise MrcError {
  guard self.shape() == mask.shape else { raise Invalid("mask shape") }
  let values : Array[Double] = []
  for i = 0; i < self.size(); i = i + 1 {
    if mask.selected[i] {
      values.push(self.values[i])
    }
  }
  guard !values.is_empty() else { raise Invalid("empty selected region") }
  Grid::new(values.length(), 1, 1, values).statistics()
}
