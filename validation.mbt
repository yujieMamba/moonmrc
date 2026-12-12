///|
#derive(@debug.Debug)
pub(all) struct HeaderAudit {
  actual : Statistics
  declared_minimum : Double
  declared_maximum : Double
  declared_mean : Double
  declared_deviation : Double
  statistics_match : Bool
}

///|
pub fn audit_mrc(
  data : Bytes,
  relative_tolerance~ : Double = 1.0e-5,
  limits~ : Limits = Limits::default(),
) -> HeaderAudit raise MrcError {
  guard relative_tolerance.is_finite() && relative_tolerance >= 0.0 else {
    raise Invalid("audit tolerance")
  }
  let map = read_mrc(data, limits~)
  let endian = map.header.endian
  let actual = map.grid.statistics()
  let declared_minimum = read_real(data, 76, endian)
  let declared_maximum = read_real(data, 80, endian)
  let declared_mean = read_real(data, 84, endian)
  let declared_deviation = read_real(data, 216, endian)
  let expected = [
    actual.minimum,
    actual.maximum,
    actual.mean,
    actual.standard_deviation,
  ]
  let declared = [
    declared_minimum, declared_maximum, declared_mean, declared_deviation,
  ]
  let mut statistics_match = true
  for i = 0; i < 4; i = i + 1 {
    let scale = expected[i].abs().max(1.0)
    if !declared[i].is_finite() ||
      (declared[i] - expected[i]).abs() > relative_tolerance * scale {
      statistics_match = false
    }
  }
  {
    actual,
    declared_minimum,
    declared_maximum,
    declared_mean,
    declared_deviation,
    statistics_match,
  }
}
