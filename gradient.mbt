///|
pub fn DensityMap::gradient(
  self : DensityMap,
  limits~ : Limits = Limits::default(),
) -> Array[Grid] raise MrcError {
  validate_work(self.grid.size(), 48, limits)
  let origin = self.header.world([0.0, 0.0, 0.0])
  let baseline = self.header.grid_coordinates(origin)
  let inverse_columns : Array[Array[Double]] = []
  for axis = 0; axis < 3; axis = axis + 1 {
    let point = origin.copy()
    point[axis] = point[axis] + 1.0
    let coordinate = self.header.grid_coordinates(point)
    inverse_columns.push(Array::makei(3, i => coordinate[i] - baseline[i]))
  }
  let outputs : Array[Array[Double]] = [[], [], []]
  let shape = self.grid.shape()
  for z = 0; z < shape[2]; z = z + 1 {
    for y = 0; y < shape[1]; y = y + 1 {
      for x = 0; x < shape[0]; x = x + 1 {
        let indices = [x, y, z]
        let derivatives = [0.0, 0.0, 0.0]
        for axis = 0; axis < 3; axis = axis + 1 {
          if shape[axis] == 1 {
            continue
          }
          let left = indices.copy()
          let right = indices.copy()
          left[axis] = (indices[axis] - 1).max(0)
          right[axis] = (indices[axis] + 1).min(shape[axis] - 1)
          derivatives[axis] = (
              self.grid.at(right[0], right[1], right[2]) -
              self.grid.at(left[0], left[1], left[2])
            ) /
            (right[axis] - left[axis]).to_double()
        }
        for axis = 0; axis < 3; axis = axis + 1 {
          let coefficients = inverse_columns[axis]
          outputs[axis].push(
            derivatives[0] * coefficients[0] +
            derivatives[1] * coefficients[1] +
            derivatives[2] * coefficients[2],
          )
        }
      }
    }
  }
  let result : Array[Grid] = []
  for data in outputs {
    result.push(Grid::new(shape[0], shape[1], shape[2], data, limits~))
  }
  result
}
