---
title: "功能特性可用性测试：逐项验收 Hugo 与 PaperMod"
slug: "feature-tests"
date: 2026-12-20T09:00:00+08:00
lastmod: 2026-12-28T21:00:00+08:00
draft: false
description: "系统测试 Goldmark 排版、代码高亮、脚注、TOC、内部链接、公式、图表、Shortcode、分类标签与构建开关是否可用，并给出明确结论与已知边界。"
summary: "本文是一份可直接照着核对的 Hugo v0.173.2 + PaperMod 功能验收报告：每一项都给出「怎么写、预期看到什么、有什么边界」，所有测试用例都在本页真实运行。"
tags: ["功能测试", "Markdown", "验收清单"]
categories: ["功能测试"]
series: ["Hugo 实战实验室"]
ShowToc: true
TocOpen: false
ShowBreadCrumbs: true
aliases:
  - "/feature-check.html"
cover:
  image: "cover-feature.png"
  alt: "功能特性测试几何封面（本地生成的示例插图）"
  caption: "封面来自项目 assets/ 根目录，正式构建时自动生成多尺寸 srcset（本项目已将 src/srcset 改为相对路径以便本地预览）"
---

本文所有测试用例都在当前站点配置下**真实编译并渲染**。你可以一边读正文，一边检查右侧/上方的目录、文末的系列导航盒与相关文章推荐。全站搜索暗号测试词：**HUGO-TEST-OK**（去「搜索」页输入它，能搜到本页即说明正文索引正常）。

<!--more-->

## 1. 验收结论速览

| 测试模块 | 配置/机制 | 预期结果 | 本文结论 |
| :--- | :--- | :---: | :---: |
| 基础排版（粗斜体/列表/表格/引用） | Goldmark 默认 + GFM 扩展 | 正常渲染 | ✅ 可用 |
| 任务列表与删除线 | `tasklist` / `strikethrough` | 复选框禁用、划线正常 | ✅ 可用（复选框不可点击是预期） |
| 脚注与定义列表 | `footnote` / `definitionlist` | 跳转脚注、文末回链 ↩ | ✅ 可用 |
| 标题锚点与自定义 ID | `autoHeadingID` + `attribute.block` | 生成锚点，TOC 收录 h2–h4 | ✅ 可用 |
| 代码高亮 / 复制 / 行号 | Chroma `noClasses=false` + `ShowCodeCopyButtons` | 高亮正常，悬停显示复制，触屏常显 | ✅ 可用（已魔改触屏显示） |
| 原生 HTML 输出 | `markup.goldmark.renderer.unsafe` | 当前 `true` 放行；`false` 转义 | ✅ 可用（注意投稿安全） |
| 数学公式 | `passthrough` + `transform.ToMath` | 构建期编译为 HTML/MathML，零公式 JS | ✅ 可用（离线） |
| Mermaid 图表 | 代码块渲染钩子 + 本地脚本 | 有 `.mermaid` 才加载本地脚本绘制 SVG | ✅ 可用（构建后为纯静态页） |
| 自定义 Shortcode | `layouts/_shortcodes/` | 提示框、徽章、折叠、时间线、按键正常 | ✅ 可用 |
| 分类 / 标签 / 系列 | `tags` / `categories` / `series` | 生成聚合页，文末出现系列导航盒 | ✅ 可用 |
| 相关文章 | `site.RegularPages.Related .` | 文末按标签/分类/系列权重推荐 | ✅ 可用 |
| 草稿 / 未来文章 | `draft` / `publishDate` | 默认构建排除，`-D` / `-F` 才包含 | ✅ 可用（见第 10 节） |
| 别名跳转页 | `aliases` | 生成 `/feature-check.html` 跳转页 | ✅ 可用（已在本页头部开启） |
| 站内全文搜索 | `[outputs] home` 加 `json` | 生成 `/index.json`，纯前端检索 | ✅ 可用（需经 HTTP 访问，非 file://） |
| 分页 | `[pagination] pagerSize = 5` | 文章数超过 5 时底部出现「上一页/下一页」 | ✅ 可用（看 `/posts/` 底部） |

## 2. 文本样式、智能标点与行内元素

这是一段混排测试：包含**加粗**、*斜体*、***加粗斜体***、~~删除线~~、`行内代码 echo $HOME`、以及组合 `**加粗里的 `代码`**`。通过 `markup.goldmark.renderer.unsafe = true` 我们还放行了少量安全的行内 HTML：水分子 H<sub>2</sub>O、x 的平方 x<sup>2</sup>、以及 <kbd>Enter</kbd> 按键。

用我们的 `kbd` 短代码写组合键更整齐：{{< kbd "Ctrl + K" >}}、{{< kbd "Alt + T" >}}（PaperMod 自带的主题切换快捷键），按 {{< kbd "Alt + /" >}} 可快速聚焦搜索框。

### 2.1 智能标点（typographer）

我们开启了 `markup.goldmark.extensions.typographer.enable = true`，因此英文直引号会被自动转换为弯引号（"hello" → “hello”，'world' → ‘world’），两个连字符 `--` 会渲染成短破折号 –，三个 `---` 会渲染成长破折号 —。

> 注意：如果你写代码说明或命令行参数时希望连字符保持原样，请把它放在行内反引号 `` `--force` `` 或代码块中，反引号内不受智能标点影响。

### 2.2 链接测试（站内、锚点、裸链接、relref）

- **页内锚点跳转**：点击 [跳到第 7 节自定义锚点](#my-custom-anchor)（该锚点使用了 `{#my-custom-anchor}` 自定义标题 ID）。
- **relref 短代码站内链接**：前往 [配置方法详解]({{< relref "configuration-guide.md" >}}) 或 [个性化魔改指南]({{< relref "personalization-deep-dive.md" >}})。注意这两个链接在生成 HTML 时会被解析成真实的 `/posts/.../` 路径，页面移动位置也不易失效。
- **普通相对根路径 Markdown 链接**：[Markdown 与图片实测](/posts/markdown-kitchen-sink/)（最直接、不经过短代码占位符）。
- **裸链接自动识别（linkify）**：https://gohugo.io/ —— 没有写 `<>` 或 `[]()` 也会被自动转成超链接。注意它是**跳转外站的 `<a>` 链接**，离线状态下网页本身照常显示，点击跳转时才需要联网。

## 3. 列表、任务清单、表格与定义列表

### 3.1 嵌套列表与任务清单

1. 第一项有序列表
   - 嵌套无序列表 A
   - 嵌套无序列表 B
2. 第二项有序列表

任务清单（Goldmark 输出的是 `disabled` 属性的原生复选框）：

- [x] 完成 Hugo 站点初始化与 PaperMod 安装
- [x] 完成 warm-paper 浅/深色色板适配
- [ ] 由你替换为自己的真实站点名称与域名
- [ ] 由你审阅并替换示例文章内容

> 验收提醒：网页上的复选框**本来就是不可点击勾选的**（渲染为 `<input type="checkbox" disabled>`），这是 Hugo 静态生成的预期行为，不是 bug。如需交互勾选请自行添加 JavaScript。

### 3.2 表格与对齐方式

| 对齐方式 | 左对齐（`:---`） | 居中（`:---:`） | 右对齐（`---:`） |
| :--- | :--- | :---: | ---: |
| 配置键 | `pagerSize` | `noClasses` | `summaryLength` |
| 当前值 | 5（页） | false | 50（词） |
| 特性 | 支持 `行内代码` | 支持 **加粗** | 数字 1,280 |

### 3.3 定义列表（Definition List）

Hugo v0.173 的 Goldmark 默认开启了 `definitionlist`，语法是「术语换行后 `: 解释`」：

术语 Front Matter
: 写在 Markdown 文件最顶部的元数据区块，用来声明标题、日期、标签或页面级参数。

术语 Page Bundle
: 以一个目录组织的页面，目录内包含 `index.md`（主文档）以及若干图片等资源文件。

## 4. 引用块与脚注

> 单层引用：好的文档不仅告诉你「能用」，还告诉你「边界在哪里」。
>
> > 嵌套引用：测试多层引用时检查内边距、左侧色条与背景色是否协调（本项目把引用块改成了暖橙细条 + 淡橙底色）。

脚注测试：Hugo 的 Goldmark 支持标准脚注语法[^note1]，也可以写包含多行内容的较长脚注[^longnote]。鼠标滚到底部可以看到自动生成的脚注区和 `↩` 返回链接。

[^note1]: 这是一个单行脚注，来自 Goldmark 的 `footnote` 扩展。
[^longnote]: 这是一个多行脚注示例。  
    第二行缩进四格即可归入同一条脚注，里面还能放 `代码` 和 [链接](/about/)。

## 5. 代码高亮、行号、高亮行与复制按钮

全局配置中设置了 `noClasses = false`，由 PaperMod 的 `chroma-styles.css` 统一控制 token 配色，因此**浅色和深色模式下代码块都清晰易读**。

### 5.1 Python 代码（默认无行号）

```python
from pathlib import Path

def count_notes(folder: str) -> int:
    """统计目录下非草稿文章数量（示例代码）"""
    return sum(1 for p in Path(folder).rglob("*.md") if "draft: false" in p.read_text(encoding="utf-8"))

print(count_notes("content"))
```

### 5.2 单行开启行号 + 指定行高亮

代码块信息串里写 `{linenos=true,hl_lines=[2,3]}`（这是 Chroma 的围栏参数）：

```go {linenos=true,hl_lines=[2,3]}
package main

import "fmt"

func main() {
    msg := "HUGO-TEST-OK"
    fmt.Println(msg)
}
```

### 5.3 TOML 配置片段与无语言围栏自动识别

```toml
[markup.highlight]
  noClasses = false
  lineNos = false
  tabWidth = 4
```

下面这个围栏**故意没写语言名**，用来测试 `guessSyntax = true` 是否能猜中 JSON：

```
{
  "name": "暖纸研所",
  "features": ["toc", "search", "katex"],
  "version": 0.173
}
```

## 6. 短代码渲染测试（自定义 + 主题内置）

### 6.1 自定义提示框 callout

{{< callout type="info" title="Info · 默认提示类型" >}}
这是一个 `info` 提示框。内部完全支持 Markdown：**加粗**、`代码`、列表，还能嵌套徽章 {{< badge "离线可用" "green" >}}。
{{< /callout >}}

{{< callout type="tip" title="Tip · 小贴士" >}}
小技巧：按 {{< kbd "Alt + T" >}} 切换深色模式后，本页背景、卡片、引用框和提示框都会自动切换为暖咖色系。
{{< /callout >}}

{{< callout warning "Warning · 使用位置参数写标题" >}}
这个提示框的 `type` 和 `title` 使用的是**位置参数**（`type` 在第 1 位，`title` 在第 2 位），对应模板里的 `.Get 0` 与 `.Get 1`。
{{< /callout >}}

{{< callout type="danger" title="Danger · 高风险提醒" >}}
本 Demo 没有接入任何后端或评论系统；如果你以后开启 `unsafe = true` 并允许他人投稿，务必自行过滤恶意 HTML。
{{< /callout >}}

{{< callout type="note" title="Note · 备注" >}}
折叠块（`collapse`）的更多组合测试请看 [Shortcode 测试合集](/posts/shortcode-playground/)。
{{< /callout >}}

### 6.2 折叠面板与徽章、按键、时间线

{{< collapse summary="点击展开：里面嵌套了徽章和代码块（测试 RenderString）" >}}
这段内容在折叠面板内部，包含一枚徽章：{{< badge text="嵌套成功" color="purple" >}}

- 列表项 1
- 列表项 2

```bash
hugo server -D --navigateToChanged
```
{{< /collapse >}}

时间线短代码从 `data/timelines/roadmap.yaml` 读取数据：

{{< timeline data="roadmap" >}}

### 6.3 PaperMod 主题自带 figure 短代码

下面这张图使用的是**主题自带**的 `figure` 短代码（不是我们自己写的），图片引用 `static/images/` 下的本地 SVG 徽标：

{{< figure src="/images/avatar.svg" alt="暖纸研所徽标" title="示例徽标（本地 SVG）" caption="使用主题内置 figure 短代码渲染，caption 支持 Markdown" width="180" align="center" >}}

> 源码小提示：PaperMod 的 `figure` 模板直接把 `src` 原样写进 `<img src>`，不会像原生 Markdown 图片那样自动查页面包资源，所以 `src` 建议写 `/images/...` 这样的明确 URL。

## 7. 标题锚点与自定义块属性 {#my-custom-anchor .custom-heading-test}

上面这一节标题在 Markdown 源码里写的是：

```markdown
## 7. 标题锚点与自定义块属性 {#my-custom-anchor .custom-heading-test}
```

因为 `hugo.toml` 中设置了 `[markup.goldmark.parser.attribute] block = true`，这个标题在 HTML 中拥有了固定 id `my-custom-anchor` 和额外类名 `custom-heading-test`。它的 id 不会随你修改标题文字而变化，做跨文章永久锚点引用非常稳。你可以打开浏览器开发者工具查看本 `<h2>` 标签上的 `id` 属性确认。

默认自动生成的标题 id 则遵循 GitHub 风格（`autoIDType = "github"`），中文标题会保留中文字符，例如第 8 节的 id 为 `8-公式与图表抽检`。

## 8. 公式与图表抽检

行内公式示例：质能方程 \(E = mc^2\)，以及勾股定理 \(a^2 + b^2 = c^2\)。注意我们**没有**开启 `$...$` 定界符，所以日常价格 **$5 美元** 和变量 **$HOME** 绝对不会被误判为公式。

块级公式示例（由 Hugo 内置 KaTeX 在构建时编译，检查本页 `<head>` 中能看到按需引入的本地 `katex.min.css`）：

$$
\int_{-\infty}^{+\infty} e^{-x^2}\,dx = \sqrt{\pi}
$$

下面是一个最小的 Mermaid 抽检流程图（源码写在普通的 ```` ```mermaid ```` 围栏里，不需要手写任何短代码）：

```mermaid
flowchart LR
    A["Markdown 源码"] --> B{"包含公式或图表?"}
    B -- 是 --> C["Hugo 构建期钩子处理"]
    B -- 否 --> D["直接渲染 HTML"]
    C --> E["输出静态页面到 public/"]
    D --> E
```

公式与图表的完整测试矩阵（矩阵、多行公式、化学式、时序图、状态图等）请阅读 [数学公式与流程图专项测试](/posts/math-and-mermaid/)。

## 9. 原生 HTML 与不安全标记测试

由于本站 `markup.goldmark.renderer.unsafe = true`，下面这个原生 HTML 胶囊会直接生效（离线无脚本）：

<span style="display:inline-block;padding:4px 12px;border-radius:999px;background:#e8f1e6;color:#2f6a35;border:1px solid #b7d4b4;font-size:13px;">原生 HTML 徽章：unsafe = true 生效中</span>

如果把 `unsafe` 改为 `false`，上面这行原生 HTML 会被 Goldmark 替换成 `<!-- raw HTML omitted -->` 并在构建日志里提示 `warning-goldmark-raw-html`。**但由 `{{</* ... */>}}`（post-render 定界符）调用的短代码生成的 HTML 不受影响**，依然可以正常显示！

## 10. 草稿、未来发布、别名与权重测试

这些功能不在页面正文里，而在**构建阶段**起作用，验收方法如下：

| 测试对象 | 文件与配置 | 默认 `hugo` / `hugo server` | 加参数后的表现 |
| :--- | :--- | :--- | :--- |
| 草稿文章 | `content/posts/draft-preview.md`（`draft: true`） | 不生成页面、不进列表、不进搜索索引 | 加 `-D`（`--buildDrafts`）后正常生成 |
| 未来文章 | `content/posts/future-release-test.md`（`publishDate` 为 2027-06-01） | 不生成页面 | 加 `-F`（`--buildFuture`）后正常生成 |
| 过期字段 | Front Matter 的 `expiryDate` | 到期后自动不再发布 | 加 `-E`（`--buildExpired`）可强制包含 |
| 别名跳转 | 本篇 `aliases: ["/feature-check.html"]` | 生成 `/feature-check.html`（内容为带 canonical 的跳转页） | 始终生效，可在 `public/feature-check.html` 查看源码 |

关于 `weight` 的常见误解：Hugo 普通文章列表默认排序是**日期倒序**（`date`），Front Matter 里的 `weight` 只有在模板显式使用 `.ByWeight` 时才决定文章顺序；但**导航菜单的 `weight`** 会立即决定菜单项从左到右的顺序（见 `[[menu.main]]`）。

## 11. 已知边界与总结

1. **中文阅读时长与字数口径**：PaperMod 默认的 `.ReadingTime` / `.WordCount` 面向英文分词设计；开启 `hasCJKLanguage = true` 后 Hugo 对 CJK 字数的统计会改善，我们在文末信息条里额外提供了「正则提取汉字数 ÷ 400 字/分钟」的对照估算，两者数值不同是**正常口径差异**（详见个性化指南）。
2. **列表摘要与公式的关系**：PaperMod 卡片摘要使用 `.Summary | plainify`（剥掉 HTML 标签）。如果你在自动截断点前写了复杂公式，剥掉标签后可能残留重复的 MathML 文本。建议写摘要或把 `<!--more-->` 放在第一段纯文字之后（本篇即如此处理）。
3. **离线访问方式**：`public/` 下的页面引用资源使用 `/` 开头的绝对路径（如 `/assets/...`），所以**请不要双击 `public/index.html` 以 `file://` 协议打开**，而是在项目根目录运行 `hugo server` 或任意本地静态服务器访问 `http://localhost:1313`。
4. **静态检查边界**：本次交付已做构建、HTTP 资源与链接完整性、无外部 CDN 检查，但未代替你在真实浏览器里逐个点击验收。搜索交互、深浅色切换、Mermaid 图形排版效果建议你打开页面亲自点一点。
