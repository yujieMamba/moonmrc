///|
#derive(@debug.Debug)
pub(all) enum Boundary {
  Reject
  Clamp
  Fill(Double)
}

///|
fn Grid::sample_position(
  self : Grid,
  position : Array[Double],
  boundary : Boundary,
) -> Array[Double]? raise MrcError {
  validate_vector(position, 3)
  if boundary is Fill(value) {
    guard value.is_finite() else { raise Invalid("non-finite fill") }
  }
  let point = position.copy()
  let shape = self.shape()
  for axis = 0; axis < 3; axis = axis + 1 {
    if point[axis] < 0.0 || point[axis] > (shape[axis] - 1).to_double() {
      match boundary {
        Reject => raise Invalid("sampling outside voxel-center domain")
        Fill(_) => return None
        Clamp =>
          point[axis] = point[axis].max(0.0).min((shape[axis] - 1).to_double())
      }
    }
  }
  Some(point)
}

///|
pub fn Grid::nearest(
  self : Grid,
  position : Array[Double],
  boundary~ : Boundary = Reject,
) -> Double raise MrcError {
  match self.sample_position(position, boundary) {
    None =>
      match boundary {
        Fill(value) => value
        _ => raise Invalid("boundary state")
      }
    Some(point) =>
      self.at(
        (point[0] + 0.5).to_int(),
        (point[1] + 0.5).to_int(),
        (point[2] + 0.5).to_int(),
      )
  }
}

///|
pub fn Grid::trilinear(
  self : Grid,
  position : Array[Double],
  boundary~ : Boundary = Reject,
) -> Double raise MrcError {
  let point = match self.sample_position(position, boundary) {
    None =>
      return match boundary {
        Fill(value) => value
        _ => raise Invalid("boundary state")
      }
    Some(point) => point
  }
  let lower = point.map(value => value.to_int())
  let shape = self.shape()
  let upper = Array::makei(3, i => (lower[i] + 1).min(shape[i] - 1))
  let weights = Array::makei(3, i => point[i] - lower[i].to_double())
  let mut result = 0.0
  for mask = 0; mask < 8; mask = mask + 1 {
    let indices = Array::makei(3, i => {
      if (mask & (1 << i)) == 0 {
        lower[i]
      } else {
        upper[i]
      }
    })
    let mut weight = 1.0
    for axis = 0; axis < 3; axis = axis + 1 {
      weight = weight *
        (if (mask & (1 << axis)) == 0 {
          1.0 - weights[axis]
        } else {
          weights[axis]
        })
    }
    result = result + weight * self.at(indices[0], indices[1], indices[2])
  }
  guard result.is_finite() else { raise Invalid("interpolation overflow") }
  result
}

///|
pub fn DensityMap::sample_world(
  self : DensityMap,
  position : Array[Double],
  boundary~ : Boundary = Reject,
) -> Double raise MrcError {
  self.grid.trilinear(self.header.grid_coordinates(position), boundary~)
}
