///|
fn main {
  let header = @mrc.Header::new(
    [3, 1, 1],
    cell=[3.0, 1.0, 1.0],
    mode=@mrc.Int16,
    endian=@mrc.Big,
  ) catch {
    _ => abort("header")
  }
  let grid = @mrc.Grid::new(3, 1, 1, [1.0, 2.0, 3.0]) catch {
    _ => abort("grid")
  }
  let source = @mrc.DensityMap::new(header, grid) catch { _ => abort("map") }
  let big = @mrc.write_mrc(source) catch { _ => abort("big endian") }
  let parsed = @mrc.read_mrc(big) catch { _ => abort("decode") }
  let converted = @mrc.write_mrc(parsed, mode=@mrc.Float32, endian=@mrc.Little) catch {
    _ => abort("conversion")
  }
  let restored = @mrc.read_mrc(converted) catch { _ => abort("restore") }
  let comparison = source.compare_registered(restored) catch {
    _ => abort("comparison")
  }
  println("converted bytes: \{converted.length()}")
  println("correlation: \{comparison.correlation}")
  println("rmse: \{comparison.rmse}")
}
