# 来源与分发边界

MoonMRC 是原创 MoonBit 实现，项目自身代码、文档及独立生成夹具按 MIT 分发，完整条款见 LICENSE。

- MRC2014/CCP4 为互操作格式参考：https://www.ccpem.ac.uk/mrc_format/mrc2014.php 。本项目实现字段布局与数学约束，不分发标准文档正文、图表或第三方数据。
- mrcfile 1.5.4：https://github.com/ccpem/mrcfile ，BSD-3-Clause；实际阅读了 dtypes.py 与 test_dtypes.py 的类型布局及测试，用作设计对照，并在仓库外作为独立读取器运行。未移植或分发其源代码、样本、文档；本项目许可证不由该外部工具推定。若未来引入其代码，须保留其版权、三项条件与免责声明。
- MoonBit core：https://github.com/moonbitlang/core ，Apache-2.0；通过官方工具链依赖，不将 core 源码复制进包。core 的许可证与声明由该依赖保留。
- Python 标准库 struct/math 生成全合成夹具，生成器与生成字节均属于本项目内容；无真实科研或个人数据。独立测试所用 NumPy 2.3.5（BSD-3-Clause）与 mrcfile 不打包进库。
- NRRD、NIfTI、MoonDiffraction 等仅用于查重边界比较，不复制代码或数据。AI 参与代码、测试和文档生成；人工代理执行格式/数学审查、工具链验证与独立读取器对照，不构成对无缺陷的保证。
