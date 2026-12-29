---
title: "数学公式与流程图渲染专项测试（KaTeX + 本地 Mermaid）"
slug: "math-and-mermaid"
date: 2026-12-25T14:00:00+08:00
lastmod: 2026-12-28T21:00:00+08:00
draft: false
description: "专项验证 Hugo v0.173 构建期 transform.ToMath 公式编译（行内/块级/矩阵/多行对齐/化学方程式/自定义宏/美元符号不误判）与本地 Mermaid 流程图、时序图、状态图渲染。"
summary: "公式在构建时直接编译成 HTML + MathML，浏览器 0 公式 JS；流程图用本地 3.4MB Mermaid 库仅在含图页面按需加载。本文对两者做专项测试。"
tags: ["KaTeX", "数学公式", "Mermaid", "图表"]
categories: ["功能测试"]
ShowToc: true
TocOpen: false
ShowBreadCrumbs: true
math: true
cover:
  image: "cover-math.png"
  alt: "数学与图表封面（自然绿卡片插图）"
  caption: "Front Matter 中设置了 math = true，可作为显式强制加载 KaTeX CSS 的备用开关"
---

本篇专门验证数学公式与 Mermaid 图表两大「最容易配置翻车」的功能。它们的共同点：**构建后生成的静态页面不请求任何外部 CDN**，断网状态下也能完整显示。

<!--more-->

## 1. 公式渲染原理回顾（构建期 KaTeX）

流程是这样的：

1. `hugo.toml` 开启 Goldmark `passthrough` 扩展，并声明定界符：行内 `\(...\)`、块级 `$$...$$` 与 `\[...\]`。
2. Goldmark 遇到定界符内容时**不改动其中任何字符**（反斜杠、下划线原样保留），交给 Hugo 的 passthrough 渲染钩子。
3. 本项目的 `layouts/_markup/render-passthrough.html` 调用 `transform.ToMath .Inner $opts`：Hugo 内嵌 KaTeX 0.18.4 在构建瞬间把 LaTeX 编译成 `<span class="katex">...</span>`（内含可访问性 MathML + 视觉排版 HTML）。
4. 编译成功的页面在 `.Page.Store` 中记录 `hasMath = true`；`extend_head.html` 据此**只为这些页面**插入本地 `/css/vendor/katex.min.css` 链接（字体是同目录下 `fonts/` 中的 20 个 woff2 文件）。
5. 页面不含公式时：`<head>` 里没有 KaTeX CSS，正文里也没有公式 DOM（例如你打开 [Shortcode 测试合集](/posts/shortcode-playground/) 查看网页源代码 `<head>` 部分，对比本篇即可验证按需加载！）。

## 2. 行内公式测试

| 场景 | 写法预览（代码展示） | 实际渲染效果 |
| :--- | :--- | :--- |
| 基础下标上标 | `E = mc^2` | \(E = mc^2\) |
| 分数与根号 | `\frac{-b \pm \sqrt{b^2-4ac}}{2a}` | \(\frac{-b \pm \sqrt{b^2-4ac}}{2a}\) |
| 希腊字母与微分 | `\frac{\partial f}{\partial x}` | \(\frac{\partial f}{\partial x}\) |
| 公式中写中文 | `f(x) = \text{学习率} \times \nabla L(x)` | \(f(x) = \text{学习率} \times \nabla L(x)\) |
| 自定义宏 `\R`（来自 hugo.toml） | `\forall x \in \R, x^2 \ge 0` | \(\forall x \in \R, x^2 \ge 0\) |
| 自定义宏 `\bold`（来自 hugo.toml） | `\bold{u} \cdot \bold{v}` | \(\bold{u} \cdot \bold{v}\) |

在段落中自然嵌入公式也完全没问题：例如当 \(\alpha \in \R\) 时，连续函数在区间 \([a, b]\) 上的定积分 \(\int_a^b f(x)\,dx\) 描述了曲线下方的有向面积。

## 3. 块级公式测试（居中、多行对齐、矩阵、分段函数）

高斯积分（同时支持 `$$...$$` 与 `\[...\]` 两种定界符）：

$$
\Gamma\left(\frac{1}{2}\right) = \int_0^{+\infty} t^{-1/2} e^{-t}\,dt = \sqrt{\pi}
$$

多行对齐环境 `aligned`（对 `&` 对齐符和 `\\` 换行符做压力测试）：

\[
\begin{aligned}
KL(\hat{y} \,\|\, y) &= \sum_{c=1}^{M} \hat{y}_c \log\frac{\hat{y}_c}{y_c} \\
&= \sum_{c=1}^{M} \left( \hat{y}_c \log \hat{y}_c - \hat{y}_c \log y_c \right)
\end{aligned}
\]

矩阵与行列式：

$$
\det(\mathbf{A} - \lambda \mathbf{I}) = \begin{vmatrix} a - \lambda & b \\ c & d - \lambda \end{vmatrix} = (a-\lambda)(d-\lambda) - bc = 0
$$

分段函数 `cases` 与极限符号：

$$
\operatorname{sgn}(x) = \begin{cases} 1, & x > 0 \\ 0, & x = 0 \\ -1, & x < 0 \end{cases}, \qquad \lim_{n \to \infty} \left(1 + \frac{1}{n}\right)^n = e
$$

> 窄屏阅读检查：在手机上横向滑动上面较长的公式行，应该可以顺畅左右滚动（我们在 CSS 中给 `.katex-display` 加了 `overflow-x: auto`），而不会撑出整个网页的横向滚动条。

## 4. 化学方程式测试（内置 mhchem 支持）

Hugo 的 `transform.ToMath` 内置了 KaTeX 的 `mhchem` 扩展，因此化学式也可以用同一套公式钩子渲染：

- 水分子的生成反应：\(\ce{2H2 + O2 -> 2H2O}\)
- 可逆反应（碳酸平衡）：\(\ce{CO2 + H2O <=> H2CO3}\)
- 带电离子与沉淀标注：\(\ce{Ag^+ + Cl^- -> AgCl v}\)，\(\ce{SO4^2-}\)

## 5. 「美元符号与变量安全」测试（最重要的一条边界验证）

我们的定界符刻意**没有启用 `$...$`**，因此下面这句话里的美元符号和 Shell 变量应当原样显示，绝不会变成数学斜体：

> 本月两台云服务器的开销分别是 $5 和 $15，加起来不到 $20。配置文件放在 `$HOME/.config/hugo` 下（行内代码里的 `$HOME`），不放在反引号里时直接写变量名 $PATH 与 $USER 也不会串行。

如果你在自己的博客里确实想写 `$E=mc^2$` 这种带美元符号的公式，只需按 [配置方法详解](/posts/configuration-guide/) 第 7.2 节说明在 `passthrough.delimiters.inline` 里加上 `['$', '$']` 即可，模板无需改动。

## 6. 公式写错时会发生什么？（容错策略说明）

为了不让一篇测试文章带着 `WARN` 构建日志交付，这里没有故意写坏公式，但你以后自己写公式时行为如下：

- 本项目 `render-passthrough.html` 使用了 `try` 捕获错误 + `warnf` 警告：终端会打印 `WARN KaTeX 公式编译失败（已用原文兜底，不中断构建）：... 位置：...`，而网页上该公式位置会显示带红虚线框的原始 LaTeX 文本（带 `title` 提示），**其余所有正常公式不受影响，站点照常构建成功**。
- 如果你想改成「任何公式写错就立刻终止构建、绝不发布错误页面」，编辑 `layouts/_markup/render-passthrough.html` 把 `throwOnError` 保持 `true` 并去掉外层 `try` 包装即可（文件里注释已写明）。

## 7. Mermaid 图表测试（本地脚本，按需加载）

### 7.1 图表 1：流程图（flowchart LR）

展示一篇文章从 Markdown 到浏览器呈现的完整数据流：

```mermaid
flowchart LR
    subgraph SRC["内容源 content/"]
      M1["普通 Markdown"]
      M2["passthrough 公式定界符"]
      M3["mermaid 代码围栏"]
      M4["自定义 Shortcode"]
    end

    subgraph BUILD["Hugo 构建管线"]
      G1["Goldmark 引擎"]
      H1["render-passthrough 钩子"]
      H2["render-codeblock-mermaid 钩子"]
      S1["_shortcodes 模板"]
      K1["内置 KaTeX 编译 HTML/MathML"]
    end

    subgraph OUT["静态产物 public/"]
      P1["纯 HTML + CSS（无需公式 JS）"]
      P2["HTML + div.mermaid 容器"]
    end

    M1 --> G1
    M2 --> H1 --> K1 --> P1
    M3 --> H2 --> P2
    M4 --> S1 --> P1
    G1 --> P1
```

### 7.2 图表 2：时序图（sequenceDiagram）

展示本地预览时浏览器、开发服务器、前端搜索脚本之间的交互顺序：

```mermaid
sequenceDiagram
    autonumber
    actor U as 访客（你）
    participant B as 浏览器
    participant S as hugo server 本地服务
    participant J as fastsearch.js 前端搜索脚本

    U->>B: 打开 http://localhost:1313/
    B->>S: 请求首页 HTML 与合并后的 stylesheet.css
    S-->>B: 返回静态资源（零外部 CDN）
    U->>B: 点击顶部「搜索」或按 Alt + /
    B->>S: 请求 /search/ 与 /index.json
    S-->>B: 返回页面与文章 JSON 索引
    B->>J: 在输入框键入关键词
    J-->>B: 本地匹配并渲染结果列表（不请求后端数据库）
```

### 7.3 图表 3：状态图（stateDiagram-v2）

用一张状态图总结文章生命周期（对应 Hugo 的 `draft` 和 `publishDate` 规则）：

```mermaid
stateDiagram-v2
    [*] --> Draft: hugo new content posts/a.md
    Draft --> PreviewDraft: draft: true 且运行 hugo server -D
    PreviewDraft --> Draft: 关闭 -D 即隐藏
    Draft --> Ready: 修改 draft: false
    Ready --> Scheduled: publishDate 在未来
    Scheduled --> Published: 到达发布时间 或 构建加 -F
    Ready --> Published: 正常 hugo 构建输出到 public/
    Published --> Archived: 加入归档页 / 过期 expiryDate
    Archived --> [*]
```

## 8. Mermaid 的离线与性能说明

- **脚本位置**：`static/js/vendor/mermaid.min.js`（Mermaid v11 自包含完整包，约 **3.41 MB**，内部不含任何外部 CDN 地址，也不发起动态 `import()` 请求）。
- **按需加载**：只有当前页面 HTML 里存在 `class="mermaid"` 元素时，页脚的加载器才会创建 `<script>` 标签请求它；普通文章（比如纯配置说明文）完全不会下载这 3.4MB。
- **主题联动**：默认浅色模式使用定制的暖纸色 `themeVariables`（米白底、暖橙描边）；点右上角月亮按钮切到深色后，图表会自动清除旧渲染结果并改用暖咖深色配色重绘。
- **安全性**：初始化时设置了 `securityLevel: "strict"`，防止图表文本中嵌入可执行脚本；`suppressErrors: true` 避免个别图表语法错误抛出未捕获异常影响其它脚本。如果你在本地页面绘制复杂图表觉得首屏有短暂停顿，可以考虑在 mermaid 初始化参数里开启按需图型，或换用更小的 `mermaid.core` 分包方案（需处理多个 chunk 文件）。
