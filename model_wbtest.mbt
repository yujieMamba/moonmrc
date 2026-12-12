///|
test "validated immutable scalar grids" {
  let data = [1.0, 2.0]
  let grid = Grid::new(2, 1, 1, data)
  data[0] = 99.0
  assert_eq(grid.at(0, 0, 0), 1.0)
  assert_eq(grid.updated(1, 0, 0, 5.0).values(), [1.0, 5.0])
  assert_true(
    try {
      ignore(Grid::new(0, 1, 1, []))
      false
    } catch {
      _ => true
    },
  )
  assert_true(
    try {
      ignore(grid.at(-1, 0, 0))
      false
    } catch {
      _ => true
    },
  )
}
