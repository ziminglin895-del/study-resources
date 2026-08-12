# 南水北调中线工程 DID 论文复刻

谢泽宇等 (2023)《数量经济技术经济研究》第 9 期——**南水北调中线工程通水对受水县经济发展的影响** 的完整复刻项目（课堂展示用）。

- **方法**：DID（双重差分），双向固定效应
- **数据**：2009–2020 年京津冀豫县级面板，来自论文官网附件（本仓库 `data/`）
- **代码**：Stata，见 `south_north_water_did.do`

## 目录结构

```
did-replication/
├── south_north_water_did.do   # 主 do-file（分段标注展示流程）
├── data/                       # 4 个面板数据集
│   ├── baseline.dta            # 基准回归 + 平行趋势 + 稳健性
│   ├── underwater.dta          # 机制1：水资源约束缓解
│   ├── underwater_econ.dta     # 机制2：水资源缓解对经济
│   └── firm.dta                # 机制3：企业进入效应
└── README.md
```

## 运行

```stata
// 1. 安装依赖（首次）
ssc install reghdfe ftools sdid parmest coefplot estout logout

// 2. 修改 do-file 开头的 data_dir 指向本目录的 data/
// 3. 全选运行
```

## 复刻经验（Stata 兼容性实战）

跑通过程中修过的问题，对复刻同类 DID 论文有直接价值：

| 问题 | 修复 |
|---|---|
| `reg2docx` 命令不识别 | 全部替换为 `esttab ... using xxx.rtf` |
| `putdocx clear` 不支持 | 删除，改用 esttab 输出 |
| `fillmissing`（Stata 16+）不兼容 | 替换为 `egen max()` + `replace` 兼容写法 |
| 变量重复生成 | 数据中已存在该变量，删除生成代码 |
| 中文路径/变量名 | 数据复制到纯英文路径；do-file 内 `ustrregexm` 处理中文 |

## 展示流程（约 8 分钟）

1. 论文简介（~1min）
2. DID 模型设定（~1.5min，展示代码）
3. 基准回归（~1.5min，跑表 1 讲结果）
4. 平行趋势检验（~1min，事件研究图）
5. 稳健性检验（~1min，表 2–3）
6. 机制分析（~1min，表 4–6 因果链）
7. 总结（~0.5min）

## 相关：Manim 讲解动画模板

曾为同一展示制作 3Blue1Brown 风格 Manim 动画（9 场景：背景 → DID 原理 → 回归 → 事件研究 → 结果表 → 机制 → 稳健性 → 结论），可作学术解说动画的通用结构模板。见 [manim-did-explainer-template.md](../manim-did-explainer-template.md)。
