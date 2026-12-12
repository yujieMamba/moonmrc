# 可复现验证

固定 moonc 0.10.22+124d61d05，moon/moonrun 0.1.20261119。执行 README 中四目标的 check/build/test 与三个工作流；本机没有 C 编译器时 native 构建不能记作通过，必须以真实 Linux CI 为证。

35个命名测试块包含：五种模式两字节序、截断/尺寸/模式/机器戳/标签/尾随/非有限负例，数组不可变性，三斜坐标、裁剪重排坐标对应、采样/重采样、分析操作和资源约束。binary16 测试枚举65,536种位模式，有限值往返，非有限分支单独检查；并测试最近偶数的临界值。

python tools/oracle.py 独立使用 struct 生成10份夹具与解析晶胞公式，生成 oracle_fixtures_wbtest.mbt、docs/oracle-metrics.json，moon fmt 后 git diff 应为空。不是调用被测写入器产生预期值。

cmd/interop 输出 MoonBit 编码的五模式×两端序字节，用独立 mrcfile1.5.4读取，核对120体素、形状、模式、轴映射、starts与均值。外部验证环境 NumPy2.3.5；不作为运行时依赖。此证据仅支持已测子集，不推断全部第三方软件兼容性。

发布后还须使用全新无token、无旧缓存 MOON_HOME 安装精确0.1.0版本，原样执行 README 示例，并比对公开包与测试提交的源码。平台后台工具链无公开字段则记未知，不阻塞本项目兼容性结论。
