///|
test "6 and 26 neighborhood component semantics" {
  let mask = Mask::new([3, 2, 1], [true, false, false, false, true, true])
  assert_eq(mask.components().sizes, [1, 2])
  assert_eq(mask.components(diagonal=true).sizes, [3])
  assert_eq(mask.remove_small(2).values(), [
    false, false, false, false, true, true,
  ])
  assert_eq(mask.components().labels, [1, 0, 0, 0, 2, 2])
}
