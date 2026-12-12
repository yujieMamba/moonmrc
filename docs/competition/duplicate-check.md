# 有界语义查重与选题门禁

2026-12-12，账号 yujieMamba；范围为 MoonCakes moon search（每查询limit100）、GitHub仓库搜索、awesome-moonbit以及共享项目登记。搜索快照和所读源码保存在本地验收目录，不把搜索数量当生态全量。

## 三个不同问题域候选

|候选|用户任务|生态复用|实现深度|差异空间|决定|
|---|---|---:|---:|---:|---|
|关系模式规范化|教学/迁移工具输入函数依赖，求分解与无损性|4/5|4/5|1/5|放弃，LuoYunxin1/moonnormal已直接覆盖|
|湿空气热力学|楼宇控制输入温湿度压力，计算焓/露点/湿球|4/5|4/5|1/5|放弃，liying-han/moonbit-energybalance已有同义API|
|MRC科学密度图|结构生物/晶体学/档案系统交换体素与物理格点|4/5|5/5|4/5|选中，限于已查范围未发现直接MRC实现|

评分为本次工程判断，不是客观排名或新颖性证明。另排除了与 vexstride 敏感性、keytemper 调律、moon-netcalculus 网络演算、moonargue 论证、MoonComposition 成分分析重叠的方向；不把新名字当新项目。

## 真实阅读与接口比对

- moonnormal：公开 pkg.generated.mbti 与 decomposition_wbtest.mbt，函数依赖和分解已形成闭环，不能再做同义库。
- energybalance：实际读取 psychrometrics.mbt，包括 saturation_pressure、humidity_ratio、dew_point、wet_bulb 等生产函数，因此放弃湿空气计算。此前错误路径与空输出不计入阅读证据。
- 3smallpig/moonnrrd：阅读公开接口和crop_wbtest；其任意维NRRD头、raw/ascii/hex与张量操作与本项目共享部分网格计算，但未覆盖MRC1024字节头、机器戳、mode12和晶胞starts映射。MoonMRC不把通用裁剪/统计称为独创。
- MoonDiffraction：登记指纹为散射体到反射与粉末衍射；本项目输入现成标量密度图，不实现衍射计算，不挪用旧代码。
- mrcfile：实际读取 dtypes.py、test_dtypes.py 和BSD许可，用其成熟格式交换为外部基线；新库实现MoonBit生态的有界标量子集，不声称超过它全部能力。

## 检索与区别

查询 MRC、mrc2014、CCP4、cryoEM及其MoonBit组合；GitHub四组仓库搜索当时返回空，MoonCakes MRC命中moonreconcile为模糊无关结果，CCP4无结果。空结果只是时点/查询范围证据，不能证明全生态不存在。注册前核对共享登记的完整相关指纹，并原子预留MoonMRC。

能力指纹：MRC2014/CCP4 mode0/1/2/6/12双端序Bytes交换；三斜晶胞MAPC/MAPR/MAPS/starts/origin；保坐标裁剪与轴重排；有界密度分析；三个独立下游流程。非NRRD/NIfTI通用容器、非重构/精修。通用数学不以算法名称独占生态。

参考：https://www.ccpem.ac.uk/mrc-format/mrc2014/ ，https://github.com/ccpem/mrcfile ，https://github.com/3smallpig/moonnrrd ，https://github.com/LuoYunxin1/moonnormal ，https://github.com/liying-han/moonbit-energybalance 。本项目只分发原创代码与合成夹具，来源边界见NOTICE。
