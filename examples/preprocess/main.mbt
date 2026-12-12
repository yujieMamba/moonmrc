///|
fn main {
  let grid = @mrc.Grid::new(3, 3, 1, [
    0.0, 1.0, 0.0, 1.0, 8.0, 1.0, 0.0, 1.0, 0.0,
  ]) catch {
    _ => abort("grid")
  }
  let header = @mrc.Header::new([3, 3, 1], cell=[3.0, 3.0, 1.0], labels=[
    "synthetic preprocessing example",
  ]) catch {
    _ => abort("header")
  }
  let bytes = @mrc.write_mrc(
    @mrc.DensityMap::new(header, grid) catch {
      _ => abort("map")
    },
  ) catch {
    _ => abort("encode")
  }
  let source = @mrc.read_mrc(bytes) catch { _ => abort("decode") }
  let cropped = source.crop([1, 0, 0], [2, 3, 1]) catch { _ => abort("crop") }
  let processed = cropped.grid().gaussian(0.8, 1) catch { _ => abort("smooth") }
  let normalized = processed.standardize() catch { _ => abort("normalize") }
  let output = @mrc.write_mrc(
    cropped.replace_grid(normalized) catch {
      _ => abort("replace")
    },
  ) catch {
    _ => abort("write")
  }
  let audit = @mrc.audit_mrc(output) catch { _ => abort("audit") }
  println("voxels: \{audit.actual.count}")
  println("header statistics verified: \{audit.statistics_match}")
}
