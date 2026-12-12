# MoonMRC

面向 MoonBit 科学计算程序的 MRC2014 / CCP4 标量密度图交换与物理坐标处理库。模块：`yujieMamba/moonmrc@0.1.0`，MIT 许可。不是 NRRD 通用张量库，也不是冷冻电镜重构软件。

## 用户与完整工作流

1. 冷冻电镜预处理：读取外部字节 → 保物理坐标裁剪 → 高斯平滑、标准化 → 写回并核验头部统计；见 `examples/preprocess`。
2. 晶体学检查：解析 MAPC/MAPR/MAPS、非正交晶胞与 starts/origin → 世界坐标查询、剖面和梯度；见 `examples/geometry`。
3. 科学档案交换：读取大端 Int16 → 转小端 Float32 → 对齐检查、相关系数和 RMSE；见 `examples/exchange`。

## 安装与快速开始

验证工具链为 **moonc 0.10.22+124d61d05，moon/moonrun 0.1.20261119**。JS、Wasm、Wasm-GC 可本地运行；native 需要 C 编译器，CI 使用 Ubuntu。库不依赖 Python；Python 仅用于独立测试夹具。

```sh
moon new density-demo --user demo --name density-demo
cd density-demo
moon add yujieMamba/moonmrc@0.1.0
```

将生成的 `main/moon.pkg` 替换为：

```moonbit
import {
  "yujieMamba/moonmrc" @mrc,
}
options("is-main": true)
```

将 `main/main.mbt` 替换为以下完整程序（不需要磁盘样本）：

```moonbit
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
```

```sh
moon check --target js --deny-warn
moon build --target js --deny-warn
moon run main --target js --deny-warn
```

预期输出：`converted bytes: 1036`、`correlation: 1`、`rmse: 0`。Wasm/Wasm-GC 可将 target 改为 `wasm` / `wasm-gc`。

## 能力与 API 导航

| 能力 | 入口 |
|---|---|
| 有界不可变网格与头 | `Grid::new`、`Header::new`、`DensityMap::new` |
| 严格格式交换 | `read_header`、`read_mrc`、`write_mrc`、`audit_mrc` |
| 物理几何 | `Header::world`、`grid_coordinates`、`basis` |
| 几何变换 | `DensityMap::crop`、`reorder`、`canonicalize`、`resample` |
| 采样 | `Grid::nearest`、`trilinear`、`DensityMap::sample_world` |
| 密度处理 | 统计/分位数、仿射、截断、标准化、范围缩放、高斯平滑 |
| 分析 | 投影/切片、直方图/CDF、阈值/物理球盒掩码、6/26 连通域、物理梯度、配准比较、正密度矩、径向/线剖面 |

完整接口由 `moon info` 生成到 `pkg.generated.mbti`；参数与可复现样例见相应 `*_wbtest.mbt`。错误为 `MrcError` 的 Invalid/Unsupported/Limit/Truncated，不用猜测值修复损坏文件。

## 格式与几何约定

- 支持 mode **0/1/2/6/12**：有符号8/16位、IEEE32、无符号16、IEEE16；大小端均支持。严格 MAP 标记与机器戳，不猜测未知端序。binary16 使用最近偶数舍入，整数转换拒绝小数或越界。
- 解码拒绝非有限体素；默认拒绝尾随字节，允许调用者显式开启 `allow_trailing`。头标签最多10条，每条80个可打印 ASCII 字节。
- 三斜晶胞由长度和角度构造。**world = origin + 晶胞基底 × 按 MAPC/MAPR/MAPS 映射的 (网格坐标 + starts) / sampling**。origin 与 starts 相加；不会推断其他软件可能采用的替代约定。坐标单位沿用输入晶胞（通常为 Å）。
- 扩展头与100字节保留区不解释语义；普通交换保留，写出规范版本20140（Float16 为20141），更新统计。裁剪、轴重排和重采样会清除扩展/保留元数据，避免保留失效的逐切片信息；不会执行对称操作。
- 高斯 sigma 单位是体素，radius1..16；三轴可分离，不声称非正交晶胞上的物理各向同性。梯度中央差分、边缘单边、单例轴为零，再转换到物理基底。
- 相关系数对常量图无定义并返回错误；比较检查物理配准。正密度矩只使用大于阈值且为正的权重。径向空桶 count=0、mean=0，最后边界包含端点。

## 资源限制与非目标

默认最多 **2,000,000** 体素、**1,048,576** 扩展头字节、**32,000,000** 工作预算；可配置体素上限不超过16,000,000、扩展头不超过16,777,216字节。尺寸乘法先做除法界限校验。未接受 limits 参数的派生操作使用默认限制。网格与数组访问返回副本，代价是额外分配；这是内存内处理库，不承诺超大数据零拷贝。

不支持复数/packed mode、压缩封装、ISPG>230的体堆栈、旧式无 MAP 文件、任意 Unicode 标签、自动轴/端序修复、FFT、重构、精修、可视化及隐式文件/网络 I/O。生产应用应自行读取文件为 Bytes，并根据数据来源核实坐标约定。有限浮点仍可能在极端计算溢出，相关入口返回错误；未作临床用途或性能优越性保证。

## 开发、测试与复现

```sh
moon info
moon fmt --check
moon check --target js --deny-warn
moon build --target js --deny-warn
moon test --target js --deny-warn
moon run examples/preprocess --target js --deny-warn
moon run examples/geometry --target js --deny-warn
moon run examples/exchange --target js --deny-warn
python tools/oracle.py
moon fmt
 git diff --exit-code
```

同样对 wasm、wasm-gc、native 执行检查/构建/测试与三个示例。CI 固定上述工具链，打印实际版本并运行四目标；js 再生成独立夹具，wasm-gc 核对公共接口与格式。

当前35个命名测试块：核心路径、格式损坏/资源限制、坐标对应、不可变性、全体65,536种 binary16 位模式中的有限数往返（NaN/Inf单独判断）。独立 Python struct 生成10份双端序夹具，120次体素与30次解析几何比较；外部 mrcfile 1.5.4 / NumPy 2.3.5 已实际读取10份 MoonBit 输出。独立测试不是覆盖率测量，不声称覆盖率100%。详见 [测试说明](docs/testing.md)。

## 来源、许可与 AI 使用

原创 MoonBit 实现，依赖 MoonBit core；对照 MRC2014 格式约束与 mrcfile 的模式布局，不复制其实现或第三方样本。合成夹具由本仓库 Python 脚本生成。参见 [NOTICE](NOTICE.md)、[MIT 许可证](LICENSE)、[选题查重](docs/competition/duplicate-check.md)。开发使用 AI 辅助实现、文档与测试生成，独立字节夹具和外部读取器用于降低同源自测风险。MoonCakes 后台实际编译器未公开时仅注明未知，不等同本项目固定工具链测试失败。
