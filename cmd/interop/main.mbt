///|
fn main {
  for mode in [@mrc.Int8, @mrc.Int16, @mrc.Float32, @mrc.UInt16, @mrc.Float16] {
    for endian in [@mrc.Little, @mrc.Big] {
      let grid = @mrc.Grid::new(
        3,
        2,
        2,
        Array::makei(12, i => {
          if mode == @mrc.UInt16 {
            (i + 1).to_double()
          } else {
            (i - 5).to_double()
          }
        }),
      ) catch {
        _ => abort("grid")
      }
      let header = @mrc.Header::new(
        [3, 2, 2],
        mode~,
        endian~,
        cell=[6.0, 8.0, 10.0],
        angles=[80.0, 100.0, 110.0],
        axes=[3, 1, 2],
        sampling=[3, 4, 5],
        starts=[-1, 2, 0],
        origin=[1.0, -2.0, 3.0],
        labels=["MoonMRC independent interoperability"],
      ) catch {
        _ => abort("header")
      }
      let map = @mrc.DensityMap::new(header, grid) catch { _ => abort("map") }
      let bytes = @mrc.write_mrc(map) catch { _ => abort("write") }
      let order = if endian == @mrc.Little { "little" } else { "big" }
      println(
        "\{mode.number()} \{order} \{@debug.to_string(bytes.to_array().map(byte => byte.to_int()))}",
      )
    }
  }
}
