# Manim 学术解说动画模板（DID 展示版）

> 用 Manim（3Blue1Brown 数学动画引擎）做学术/论文讲解动画的**9 场景结构模板**。
> 这套场景划分可直接套用到任何"计量方法 / 实证结果"讲解动画。

---

## 9 场景结构

| # | 场景 | 任务 | 画面要点 |
|---|---|---|---|
| 1 | TitleScene | 标题 | 论文名 / 作者 / 主题 |
| 2 | BackgroundScene | 背景 | 研究问题、政策背景 |
| 3 | DIDIntro | 方法原理 | 双重差分思想可视化（处理组/对照组、政策前后） |
| 4 | RegressionScene | 回归设定 | 模型方程、变量含义 |
| 5 | EventStudyScene | 事件研究 | 各期系数 + 置信区间图（平行趋势） |
| 6 | ResultTable | 结果表 | 基准回归系数表 |
| 7 | MechanismScene | 机制分析 | 因果链（通水 → 地下水 → 经济） |
| 8 | RobustnessScene | 稳健性 | 替换样本/安慰剂 |
| 9 | ConclusionScene | 结论 | 结论 + 政策含义 |

## 技术要点

- **字体**：中文标注用 Noto Sans SC（Manim 需指定中文字体，否则方块）
- **配色**：深色背景（如 `#0d1117`）+ 高对比前景
- **渲染**：`manim -pqh manim_animation.py SceneName`（-p 预览 / -q h 高清）
- **拼接**：imageio_ffmpeg 内置 ffmpeg 合并各场景

## 复刻这套模板

1. `pip install manim manimlib imageio-ffmpeg`
2. 把每个 Scene 类替换为你自己的内容（场景 1–9 结构不变）
3. 中文文本记得设置 Noto Sans SC 字体
4. 依次渲染各场景 → 用 ffmpeg 拼接成完整视频

## 适用场景

- 计量/实证方法的课堂展示
- 论文复刻的讲解视频
- 任何"方法 → 结果 → 结论"型科普动画
