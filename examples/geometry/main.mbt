///|
fn main {
  let header = @mrc.Header::new(
    [2, 2, 2],
    cell=[4.0, 6.0, 8.0],
    angles=[80.0, 100.0, 110.0],
    axes=[3, 1, 2],
    starts=[1, 0, -1],
  ) catch {
    _ => abort("header")
  }
  let grid = @mrc.Grid::new(2, 2, 2, [0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0]) catch {
    _ => abort("grid")
  }
  let map = @mrc.DensityMap::new(header, grid) catch { _ => abort("map") }
  let canonical = map.canonical_axes() catch { _ => abort("axes") }
  let point = header.world([0.5, 0.5, 0.5]) catch { _ => abort("world") }
  let sample = map.sample_world(point) catch { _ => abort("sample") }
  let shell = map.radial_profile(point, [0.0, 4.0, 20.0]) catch {
    _ => abort("profile")
  }
  println("canonical axes: \{@debug.to_string(canonical.header().axes())}")
  println("center density: \{sample}")
  println("radial counts: \{@debug.to_string(shell.counts)}")
}
