///|
#derive(@debug.Debug)
pub(all) struct Components {
  labels : Array[Int32]
  sizes : Array[Int32]
}

///|
pub fn Mask::components(
  self : Mask,
  diagonal~ : Bool = false,
  limits~ : Limits = Limits::default(),
) -> Components raise MrcError {
  validate_work(self.selected.length(), if diagonal { 27 } else { 7 }, limits)
  let labels = Array::make(self.selected.length(), 0)
  let sizes : Array[Int32] = []
  let nx = self.shape[0]
  let ny = self.shape[1]
  let nz = self.shape[2]
  for seed = 0; seed < self.selected.length(); seed = seed + 1 {
    if self.selected[seed] && labels[seed] == 0 {
      let label = sizes.length() + 1
      let queue = [seed]
      labels[seed] = label
      let mut cursor = 0
      while cursor < queue.length() {
        let index = queue[cursor]
        cursor = cursor + 1
        let x = index % nx
        let y = index / nx % ny
        let z = index / (nx * ny)
        for dz = -1; dz <= 1; dz = dz + 1 {
          for dy = -1; dy <= 1; dy = dy + 1 {
            for dx = -1; dx <= 1; dx = dx + 1 {
              let distance = dx.abs() + dy.abs() + dz.abs()
              if distance == 0 || (!diagonal && distance != 1) {
                continue
              }
              let xx = x + dx
              let yy = y + dy
              let zz = z + dz
              if xx < 0 || xx >= nx || yy < 0 || yy >= ny || zz < 0 || zz >= nz {
                continue
              }
              let next = (zz * ny + yy) * nx + xx
              if self.selected[next] && labels[next] == 0 {
                labels[next] = label
                queue.push(next)
              }
            }
          }
        }
      }
      sizes.push(queue.length())
    }
  }
  { labels, sizes, }
}

///|
pub fn Mask::remove_small(
  self : Mask,
  minimum : Int32,
  diagonal~ : Bool = false,
  limits~ : Limits = Limits::default(),
) -> Mask raise MrcError {
  guard minimum >= 1 else { raise Invalid("minimum component size") }
  let groups = self.components(diagonal~, limits~)
  let selected = groups.labels.map(label => {
    label != 0 && groups.sizes[label - 1] >= minimum
  })
  Mask::new(self.shape, selected, limits~)
}
