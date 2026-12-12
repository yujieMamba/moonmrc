///|
#derive(Eq, @debug.Debug)
pub(all) suberror MrcError {
  Invalid(String)
  Unsupported(String)
  Limit(String)
  Truncated(String)
}

///|
#derive(Eq, @debug.Debug)
pub(all) enum Endian {
  Little
  Big
}

///|
#derive(Eq, @debug.Debug)
pub(all) struct Limits {
  max_voxels : Int32
  max_extended_bytes : Int32
  max_work : Int32
}

///|
pub fn Limits::default() -> Limits {
  {
    max_voxels: 2_000_000,
    max_extended_bytes: 1_048_576,
    max_work: 32_000_000,
  }
}

///|
fn Limits::validate(self : Limits) -> Unit raise MrcError {
  guard self.max_voxels > 0 && self.max_voxels <= 16_000_000 else {
    raise Limit("voxel limit must be 1..16000000")
  }
  guard self.max_extended_bytes >= 0 && self.max_extended_bytes <= 16_777_216 else {
    raise Limit("extended-header limit")
  }
  guard self.max_work > 0 else { raise Limit("work limit must be positive") }
}

///|
#derive(@debug.Debug)
pub struct Grid {
  nx : Int32
  ny : Int32
  nz : Int32
  values : Array[Double]
}

///|
fn volume_size(
  nx : Int32,
  ny : Int32,
  nz : Int32,
  limits : Limits,
) -> Int32 raise MrcError {
  limits.validate()
  guard nx > 0 && ny > 0 && nz > 0 else {
    raise Invalid("dimensions must be positive")
  }
  guard nx <= limits.max_voxels && ny <= limits.max_voxels / nx else {
    raise Limit("voxel count")
  }
  let plane = nx * ny
  guard nz <= limits.max_voxels / plane else { raise Limit("voxel count") }
  plane * nz
}

///|
pub fn Grid::new(
  nx : Int32,
  ny : Int32,
  nz : Int32,
  values : Array[Double],
  limits~ : Limits = Limits::default(),
) -> Grid raise MrcError {
  let size = volume_size(nx, ny, nz, limits)
  guard values.length() == size else { raise Invalid("voxel array length") }
  for value in values {
    guard value.is_finite() else { raise Invalid("non-finite voxel") }
  }
  { nx, ny, nz, values: values.copy(), }
}

///|
pub fn Grid::shape(self : Grid) -> Array[Int32] {
  [self.nx, self.ny, self.nz]
}

///|
pub fn Grid::values(self : Grid) -> Array[Double] {
  self.values.copy()
}

///|
pub fn Grid::size(self : Grid) -> Int32 {
  self.values.length()
}

///|
fn Grid::index(
  self : Grid,
  x : Int32,
  y : Int32,
  z : Int32,
) -> Int32 raise MrcError {
  guard x >= 0 && x < self.nx && y >= 0 && y < self.ny && z >= 0 && z < self.nz else {
    raise Invalid("voxel index")
  }
  (z * self.ny + y) * self.nx + x
}

///|
pub fn Grid::at(
  self : Grid,
  x : Int32,
  y : Int32,
  z : Int32,
) -> Double raise MrcError {
  self.values[self.index(x, y, z)]
}

///|
pub fn Grid::updated(
  self : Grid,
  x : Int32,
  y : Int32,
  z : Int32,
  value : Double,
) -> Grid raise MrcError {
  guard value.is_finite() else { raise Invalid("non-finite voxel") }
  let data = self.values.copy()
  data[self.index(x, y, z)] = value
  { ..self, values: data, }
}

///|
pub fn validate_vector(
  values : Array[Double],
  count : Int32,
) -> Unit raise MrcError {
  guard values.length() == count else { raise Invalid("vector length") }
  for value in values {
    guard value.is_finite() else { raise Invalid("non-finite coordinate") }
  }
}

///|
pub fn validate_work(
  count : Int32,
  per_voxel : Int32,
  limits : Limits,
) -> Unit raise MrcError {
  limits.validate()
  guard per_voxel > 0 && count <= limits.max_work / per_voxel else {
    raise Limit("work budget")
  }
}
