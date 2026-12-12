///|
#derive(Eq, @debug.Debug)
pub(all) enum Reduction {
  Sum
  Mean
  Maximum
  Minimum
}

///|
pub fn Grid::project(
  self : Grid,
  axis : Int32,
  reduction : Reduction,
) -> Grid raise MrcError {
  guard axis >= 0 && axis < 3 else { raise Invalid("projection axis") }
  let shape = self.shape()
  let length = shape[axis]
  shape[axis] = 1
  let data : Array[Double] = []
  let indices = [0, 0, 0]
  for z = 0; z < shape[2]; z = z + 1 {
    for y = 0; y < shape[1]; y = y + 1 {
      for x = 0; x < shape[0]; x = x + 1 {
        indices[0] = x
        indices[1] = y
        indices[2] = z
        indices[axis] = 0
        let mut value = self.at(indices[0], indices[1], indices[2])
        for pos = 1; pos < length; pos = pos + 1 {
          indices[axis] = pos
          let sample = self.at(indices[0], indices[1], indices[2])
          value = match reduction {
            Sum => value + sample
            Mean =>
              value * (pos.to_double() / (pos + 1).to_double()) +
              sample / (pos + 1).to_double()
            Maximum => value.max(sample)
            Minimum => value.min(sample)
          }
        }
        data.push(value)
      }
    }
  }
  Grid::new(shape[0], shape[1], shape[2], data)
}

///|
pub fn Grid::plane(
  self : Grid,
  axis : Int32,
  position : Int32,
) -> Grid raise MrcError {
  guard axis >= 0 && axis < 3 else { raise Invalid("plane axis") }
  let shape = self.shape()
  guard position >= 0 && position < shape[axis] else {
    raise Invalid("plane position")
  }
  shape[axis] = 1
  let data : Array[Double] = []
  for z = 0; z < shape[2]; z = z + 1 {
    for y = 0; y < shape[1]; y = y + 1 {
      for x = 0; x < shape[0]; x = x + 1 {
        let index = [x, y, z]
        index[axis] = position
        data.push(self.at(index[0], index[1], index[2]))
      }
    }
  }
  Grid::new(shape[0], shape[1], shape[2], data)
}
