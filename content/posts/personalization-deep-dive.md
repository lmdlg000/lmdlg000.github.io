---
title: "高度个性化设置指南：主题换肤、钩子、模板覆盖与 Shortcode 开发"
slug: "personalization-deep-dive"
date: 2026-12-22T11:00:00+08:00
lastmod: 2026-12-28T21:00:00+08:00
draft: false
description: "深入演示不修改 themes/ 源码前提下，如何用 CSS 变量、参数驱动内联样式、extend 钩子、模板覆盖、自定义 Shortcode 与渲染钩子把 PaperMod 改成自己的专属站点。"
summary: "教你用三层定制法（配置开关 → CSS 变量 → 模板/Shortcode 钩子）改造 PaperMod；附带可直接替换的三套风格配方、partialCached 缓存陷阱解法、数学宏与 Shortcode 开发实战。"
tags: ["CSS变量", "模板覆盖", "魔改指南"]
categories: ["个性化魔改"]
series: ["Hugo 实战实验室"]
ShowToc: true
TocOpen: false
ShowBreadCrumbs: true
cover:
  image: "cover-personal.png"
  alt: "个性化魔改封面（粉紫暖橙节点插图）"
  caption: "所有魔改都放在项目自己的 assets/ 与 layouts/ 下，未改动 themes/PaperMod/ 任何一行代码"
---

本站的「暖纸橙」外观、文末的「汉字数与阅读时长」条、自动出现的「系列导航盒」和「相关阅读」卡片、右下角的「字号 / 字体」小工具、顶部阅读进度条，全部是通过**项目目录覆盖主题默认空钩子或追加扩展文件**实现的。

<!--more-->

## 1. 黄金法则：绝不直接修改 `themes/` 里的文件

Hugo 查找模板和资源时遵循「**项目根目录优先，主题目录兜底**」的规则：

1. 模板文件：先在项目的 `layouts/` 找同名相对路径文件（如 `layouts/404.html`），找到就用项目的；找不到才去 `themes/PaperMod/layouts/` 找。
2. CSS / JS 资源：`assets/` 下文件在主题与项目间合并，同名时项目优先；而 PaperMod 专门预留了 `assets/css/extended/*.css` 自动拼接入口，让我们**连文件名都不用冲突**就能改样式。

好处：以后你想升级 PaperMod 版本，直接替换 `themes/PaperMod/` 目录即可，你的配色、短代码、布局增强一个都不会丢。

## 2. 本项目个性化文件清单（改哪里一目了然）

| 文件路径（相对项目根目录） | 作用类型 | 它实现了什么 | 不想要时怎么处理 |
| :--- | :--- | :--- | :--- |
| `assets/css/extended/10-warm-paper-theme.css` | 新增（自动拼接） | warm-paper 浅/深色色板映射、分类色板、字体栈、链接对比度修正、代码块与引用框美化 | 删除文件即恢复主题默认蓝灰配色 |
| `assets/css/extended/20-components.css` | 新增（自动拼接） | 卡片悬停动效、标签胶囊、提示框/徽章/折叠/时间线/按键样式、系列盒/相关文章卡片、进度条/工具条/404 样式 | 删除文件（自定义 Shortcode 会失去专属样式但内容仍在） |
| `layouts/_partials/extend_head.html` | 覆盖主题空钩子 | 按需加载 KaTeX CSS、把 `[params.personal.cssVars]` 注入为内联样式、首屏恢复字体/字号偏好 | 把文件内容清空为注释即可 |
| `layouts/_partials/extend_footer.html` | 覆盖主题空钩子 | 阅读进度条、字号/字体偏好小工具、本地 Mermaid 脚本按需加载与深浅色联动重绘 | 清空文件或改 `params.personal` 下两个开关 |
| `layouts/_partials/extend_post_content.html` | 覆盖主题空钩子 | 分类/系列胶囊、汉字数与阅读时长对照、系列导航盒、相关文章卡片 | 清空文件或改 `params.personal` 开关 |
| `layouts/_partials/cover.html` | 覆盖主题封面 partial | 把封面 `src`/`srcset` 从绝对 `.Permalink` 改为相对 `.RelPermalink`（避免本地预览请求占位域名破图），并支持子目录匹配 | 删除文件回退主题原版（注意原版 src 受 baseURL 影响） |
| `layouts/_partials/social_icons.html` | 覆盖主题社交图标 partial | 图标链接改用 `absURL`（部署到 GitHub Pages 子路径时 `/index.xml` 自动带上子路径前缀）；`mailto:` 不再强制新窗口打开 | 删除文件回退主题原版 |
| `layouts/_partials/templates/opengraph.html` 与 `twitter_cards.html` | 覆盖主题分享卡片模板 | 修正 `og:image` / `twitter:image`：原版直接把 `cover.image` 拼到域名后，文件名方式会指向不存在的 URL；改用辅助 partial `custom/cover-og-url.html`（演示 `{{ return }}` 返回字符串）输出封面资源的真实地址 | 删除文件回退主题原版 |
| `layouts/404.html` | 覆盖主题页面模板 | 暖纸风自定义 404 页（含返回首页、文章列表、搜索和核心文章直达） | 删除文件即恢复主题默认 404 |
| `layouts/_shortcodes/*.html` | 新增 + 覆盖 `collapse` | `callout`、`badge`、`timeline`、`kbd`、`imgproc`，以及增强版 `collapse` | 删除对应文件（`collapse` 删除后回退主题原版，需用 `summary` 参数） |
| `layouts/_markup/render-passthrough.html` | 新增渲染钩子 | 用 Hugo 内置 `transform.ToMath` 在构建期把公式编译成 KaTeX HTML | 删除文件后公式定界符会原样显示文本 |
| `layouts/_markup/render-codeblock-mermaid.html` | 新增渲染钩子 | 把 ```` ```mermaid ```` 围栏渲染为图表容器 | 删除文件后 mermaid 代码块按普通代码块显示 |
| `layouts/_partials/custom/inline-badge.html` | 新增辅助 partial | 给 timeline 状态文字配对应颜色徽章 | 被 `timeline.html` 引用，删它需同步改 timeline |

## 3. 三层定制法（从简单到深入）

### 3.1 第一层：零代码改配置

很多「个性化」根本不需要碰样式，改 `hugo.toml` 即可：

- 换站点名：根级 `title` 与 `[params.label] text`。
- 切换首页模式：`[params.profileMode] enabled = false` 改为 `true`，立即从「文章流 + 欢迎卡」变成「个人名片首页」。
- 固定浅色主题：`defaultTheme = "light"` 且 `disableThemeToggle = true`（右上角不再显示月亮/太阳按钮）。
- 改作者名：`author = "你的名字"`（主题 `author.html` 读取它），以及我们自己的 `[params.personal] authorName`。

### 3.2 第二层：CSS 变量换肤（改色、改圆角、改宽度）

PaperMod 的颜色几乎全部走 CSS 自定义属性（`var(--theme)` 等），定义在主题的 `assets/css/core/theme-vars.css`。它把这些变量映射成了界面角色：

| PaperMod 变量 | 负责什么 | 本站浅色值 | 本站深色值 |
| :--- | :--- | :--- | :--- |
| `--theme` | 整页背景色 | `#f7f2e8`（暖米白） | `#1c1916`（暖咖黑） |
| `--entry` | 卡片、TOC、输入框底色 | `#fbf8f1`（暖纸白） | `#26221e`（深暖灰） |
| `--primary` | 标题、主按钮、强调文字 | `#2f2a25` | `#f3ece0` |
| `--content` | 正文颜色 | `#3b342d` | `#ded5c8` |
| `--secondary` | 次要文字（日期、摘要等） | `#6f6559`（从 `--muted` 加深以保证对比度） | `#b3a593` |
| `--border` / `--tertiary` | 边框、分割线、悬浮按钮底色 | `#e5dccb` / `#d5c9b6` | `#3b342b` / `#3f372d` |
| `--code-bg` | 行内代码底色 | `#f0e8da` | `#302a24` |
| `--code-block-bg` | 代码块整体背景色 | `#2c2622`（暖咖黑） | `#221e1a` |
| `--radius` | 全局圆角半径 | `14px`（被我们下面讲的 `cssVars` 覆盖，主题默认 `8px`） | 同左 |

**两个值得抄走的工程细节**：

1. **对比度修正（WCAG）**：原色板的暖橙 `#d97c3c` 很漂亮，但直接当米白底上的文字链接时对比度只有约 2.8:1，读起来费眼。我们保留 `#d97c3c` 画进度条、图标和边框，另外派生 `--orange-strong: #b2571b` 做文字链接色（对比度 > 4.8:1）；深色模式则把橙色提亮为 `#f0a266`。
2. **`prefers-color-scheme` 自动深色 + `<noscript>` 坑**：PaperMod 的深色切换依赖 JS 给 `<html>` 设置 `data-theme="dark"`。当访客**禁用 JavaScript** 且系统是深色模式时，PaperMod 会在 `<noscript>` 里注入一段冷灰色 `:root` 深色变量覆盖我们的暖色！我们在 `10-warm-paper-theme.css` 中用更高特异性的 `:root[data-theme="auto"]` 包在 `@media (prefers-color-scheme: dark)` 里写了一遍暖色变量，把禁用 JS 时的深色也守住了。

#### 不动 CSS 文件也能换肤：`[params.personal.cssVars]` 参数驱动样式

`layouts/_partials/extend_head.html` 里有这样一段模板逻辑（示意，非完整源码）：

```go-html-template
{{ with site.Params.personal.cssVars }}
  {{ $rules := slice }}
  {{ range $k, $v := . }}
    {{ $rules = $rules | append (printf "%s: %s" $k $v) }}
  {{ end }}
  <style id="user-config-css-vars">{{ printf ":root { %s; }" (delimit $rules "; ") | safeCSS }}</style>
{{ end }}
```

> **踩坑实录（`ZgotmplZ` 是什么）**：最开始我直接写 `:root { {{ $k }}: {{ $v }}; }`，结果构建出来的 CSS 变成 `:root { ZgotmplZ: ZgotmplZ; }`！原因是 Go 的 `html/template` 安全引擎在 `<style>` 标签里遇到动态的 CSS 属性名（尤其是 `--xxx` 自定义属性）和部分函数值时，无法静态证明其安全性，会统一替换成占位符 `ZgotmplZ`。解决办法是先把它们拼成完整字符串，再用 Hugo 的 `safeCSS` 声明「这是我（站点作者）在可信配置文件 `hugo.toml` 中写的样式，请放行」。同理，在 HTML 属性或 URL 里看到 `ZgotmplZ` 时，也说明模板内容被安全过滤器拦截了，切忌对不可信用户输入滥用 `safeHTML`/`safeURL`。

因为 `extend_head.html` 在 `head.html` 里位于样式表 `<link>` **之后**执行，所以这里生成的内联 CSS 变量会覆盖 `extended/*.css` 中的同名变量。

现在你就可以打开 `hugo.toml`，找到 `[params.personal.cssVars]`，把下面**任意一套配方**复制替换进去（保存后 `hugo server` 会自动刷新页面）：

**配方 A：圆润杂志风（大圆角、宽松呼吸感）**

```toml
[params.personal.cssVars]
  "--radius" = "24px"
  "--main-width" = "720px"
  "--nav-width" = "1020px"
  "--header-height" = "68px"
  "--custom-card-shadow" = "0 14px 34px -16px rgba(150, 100, 50, 0.28)"
```

**配方 B：紧凑文档风（小圆角、高密度阅读）**

```toml
[params.personal.cssVars]
  "--radius" = "6px"
  "--main-width" = "860px"
  "--nav-width" = "1100px"
  "--header-height" = "54px"
  "--custom-card-shadow" = "none"
```

**配方 C：宽幅代码/表格风（适合长代码与技术文档）**

```toml
[params.personal.cssVars]
  "--radius" = "10px"
  "--main-width" = "960px"
  "--nav-width" = "1160px"
  "--header-height" = "60px"
  "--custom-card-shadow" = "0 6px 16px -12px rgba(0, 0, 0, 0.2)"
```

#### 首页信息卡（homeInfoParams）的边距与圆角专用变量

PaperMod 原版的 `.home-info` 复用了 `.first-entry` 类，只有外边距和 `min-height: 320px`，**默认没有内边距、背景色和圆角**；如果直接给它加边框，就会变成一个直角细框、文字紧贴边框。我们在 `assets/css/extended/20-components.css` 中专门补齐了 `.home-info` 的卡片样式（背景色、圆角、内外边距、列表行距，并把卡片内容区改回正常 `display: block`），并把最常用的 5 个参数放进了 `hugo.toml` 的 `[params.personal.cssVars]` 供你直接改：

| CSS 变量名（在 `cssVars` 中修改） | 本站当前值 | 控制什么 |
| :--- | :--- | :--- |
| `--home-info-radius` | `18px` | 首页信息卡圆角（设 `0px` 恢复直角；普通文章卡片圆角仍由 `--radius` 控制） |
| `--home-info-padding-x` | `32px` | 卡片左右**内边距**（文字与卡片左右边框的距离） |
| `--home-info-padding-y` | `28px` | 卡片上下**内边距**（标题/底部图标与卡片上下边框的距离） |
| `--home-info-margin-top` | `28px` | 卡片与顶部导航栏之间的**外边距** |
| `--home-info-margin-bottom` | `36px` | 卡片与下方文章列表之间的**外边距** |

补充细节：卡片背景色改 `20-components.css` 里的 `--home-info-bg`（浅色默认 `var(--paper)`、深色默认 `var(--entry)`）；屏幕宽度 `≤ 768px` 时 CSS 会自动把内边距收紧到 `20px`、圆角略微缩小，手机上看不会浪费横向空间。另外我们为欢迎卡关掉了鼠标悬停上浮效果，阅读时卡片更稳。

#### Profile Mode 名片卡（profileMode）的边距与圆角专用变量

当你把 `profileMode.enabled` 设为 `true` 时，首页显示的不再是文章流，而是个人名片卡（`.profile_inner`）。主题原版的 `.profile_inner` 只是无边框、无背景、无内边距的居中 Flex 容器，我们同样把它包装成了一张暖纸卡片（带头像柔光环、主/副按钮配色与窄屏全宽按钮），并提供独立的 CSS 变量（在 `hugo.toml` 的 `[params.personal.cssVars]` 中修改）：

| CSS 变量名 | 本站当前值 | 控制什么 |
| :--- | :--- | :--- |
| `--profile-card-radius` | `24px` | 名片卡圆角（设 `0px` 为直角） |
| `--profile-card-padding-x` | `48px` | 名片卡左右内边距 |
| `--profile-card-padding-y` | `40px` | 名片卡上下内边距 |
| `--profile-card-margin-top` / `--profile-card-margin-bottom` | `28px` / `36px` | 名片卡与顶部导航、页脚之间的外边距 |
| `--profile-card-max-width` | `680px` | 名片卡最大宽度（超出后在屏幕正中居中） |

名片卡背景色由 CSS 中的 `--profile-card-bg` 控制；按钮文字默认排第一的是暖橙强调色主按钮（改按钮顺序即可切换哪个是主按钮），窄屏（`≤ 680px`）下按钮会自动变成纵向全宽排列。

### 3.3 第三层：模板覆盖与钩子（改 HTML 结构与交互）

当你想改变页面结构（比如在文章末尾加模块）时，有两种做法：

- **优先用主题预留的 extend 钩子**（本项目 `extend_*` 三个文件）：`themes/PaperMod/layouts/` 里这些文件本身就是只有注释的空文件，专门等你去 `layouts/_partials/` 下新建同名文件填充内容。
- **非用不可时才完整覆盖主题 partial**：例如在 `layouts/_partials/post_meta.html` 放一份你修改后的完整模板（建议先复制主题同名文件作为起点再改），或者像我们对 `collapse.html`、`404.html` 做的那样。

例如想把社交图标链接 `mailto:` 改为当前窗口打开（去掉 `target="_blank"`）：在 `layouts/_partials/` 新建 `social_icons.html`，复制主题文件后把 `target="_blank"` 改为 `{{ if hasPrefix .url "http" }}target="_blank"{{ end }}` 即可。同理，想加自定义社交 SVG 图标，可以复制 `themes/PaperMod/layouts/_partials/svg.html` 到 `layouts/_partials/svg.html`，仿照里面的 `{{- else if (eq $icon_name "github") -}}` 分支在末尾添加自己的分支，再在 `[[params.socialIcons]]` 里把 `name` 写成你的分支名。

## 4. 深度交互魔改原理拆解

### 4.1 首屏恢复阅读偏好（避免闪烁 FOUC）

右下角的小工具提供：`A-` / `A` / `A+`（三档字号）和 `黑体 / 宋体` 切换（切换正文字体栈 `--font-sans` / `--font-serif`）。

- 点击按钮时，JS 修改 `<html data-reading-font="serif" data-reading-size="large">` 并写入 `localStorage`。
- CSS 里定义 `html[data-reading-font="serif"] { --reading-font: var(--font-serif) }` 与 `html[data-reading-size="large"] { --reading-scale: 1.14 }`，作用于 `.md-content`（**只放大/换字体正文，不把导航和代码块撑变形**）。
- `extend_head.html` 中有一段极短的同步 `<script>`，在浏览器画正文之前从 `localStorage` 把这两个属性重新挂到 `<html>` 上，所以翻页或刷新时字体/字号不会先跳一下再变回去。
- 隐私模式下 `localStorage` 可能抛异常，我们用 `try { ... } catch (e) {}` 包裹，保证脚本永不报错中断。

### 4.2 阅读进度条的性能写法

`#reading-progress-bar` 宽度固定 `100%`，JS 只修改 `transform: scaleX(0~1)` 并设置 `transform-origin: 0 50%`。相比修改 `style.width`，`transform` 只触发 GPU 合成层变换，不会引起页面回流重排；同时配合 `requestAnimationFrame` 节流与 `{ passive: true }` 滚动监听，长文滚动依然顺滑。

### 4.3 踩坑实录：PaperMod 的 `partialCached "footer.html"` 陷阱

这是一个如果你不看源码很难发现的坑，讲清楚它能帮你避开大量「灵异现象」：

PaperMod 的 `themes/PaperMod/layouts/baseof.html` 第 28 行长这样：

```go-html-template
{{ partialCached "footer.html" . .Layout .Kind (.Param "hideFooter") (.Param "ShowCodeCopyButtons") -}}
```

意思是：**`footer.html`（连同它内部调用的 `extend_footer.html`）的渲染结果会按「布局 + 页面类型」缓存并跨页面复用！**

- 如果你在 `extend_footer.html` 里写 `{{ if .Page.Store.Get "hasMermaid" }}<script src="mermaid.min.js">...{{ end }}`，会发生什么？
  - 假设第 1 个渲染的普通文章页没有图表，缓存下来的 footer 就不含 Mermaid 脚本；接着第 2 个有图表的文章页直接复用第 1 个的缓存——**第 2 篇文章的 Mermaid 图表永远不会加载脚本**！
  - 反过来第 1 个有图表，后面所有普通文章页都会白白加载 3.4MB 的 Mermaid 脚本。

**我们的解法（既绕开缓存又节省流量）**：`extend_footer.html` 对每篇文章输出**完全相同**的一小段原生 JS——它在浏览器端用 `document.querySelectorAll(".mermaid")` 检查当前页面 DOM 里有没有图表容器：

- 有 `.mermaid` 元素 → 动态 `document.createElement("script")` 加载本地 `/js/vendor/mermaid.min.js` 并调用 `mermaid.run()` 渲染；点主题切换按钮时还能用新配色重新绘制 SVG（浅色用 warm-paper 米白底橙描边 `themeVariables`，深色用暖咖底亮橙描边）。
- 没有 `.mermaid` 元素 → **根本不发起这个 JS 请求**，3.4MB 流量全省了。

此外我们给 `render-codeblock-mermaid.html` 中的 `{{ .Inner }}` **故意不加 `safeHTML`**：让 Go 模板把 `<`、`>` 默认转义为 `&lt;`、`&gt;`（防 XSS），浏览器里 Mermaid 读取元素 `textContent` 时会自动还原成原始符号——安全又准确。

> 如果你想在**服务端**按页面条件注入 `<script>` 标签，请把它写在 `extend_head.html` 中（`head.html` 没有被 `partialCached` 缓存，还记得 `extend_head.html` 里那句 `{{ $noop := .Content }}` 吗？它会先强制渲染正文触发渲染钩子填充 `.Store`，然后再判断 `.Store.Get "hasMath"`，KaTeX CSS 就是这样做到只给含公式页面加载的）。

### 4.4 中文字数与阅读时长口径（为什么和主题默认不一样）

我们在 `extend_post_content.html` 里用正则去掉非汉字再统计长度：

```go-html-template
{{ $hanOnly := replaceRE "[^\\p{Han}]" "" .Plain }}
{{ $hanCount := len (split $hanOnly "") }}
{{ $minutes := int (math.Max 1 (div (add $hanCount 399) 400)) }}
```

- 为什么用 `split $hanOnly ""` 再 `len`？因为 Go 模板中直接对字符串 `len` 得到的是 **UTF-8 字节数**（一个汉字 3 字节），而 `strings.Split(s, "")` 会按字符（rune）切分，得到真正的汉字个数。
- `div (add $hanCount 399) 400` 是两个整数相除的**向上取整**写法（保证不足 400 字也有 1 分钟）。
- 下方括号里同时打印了 Hugo 内置的 `.WordCount` 与 `.ReadingTime`，方便你对比：Hugo 内置 `.ReadingTime` 按西方语言阅读速度折算，数值往往偏短；你可以按自己喜好把公式里的 `400` 改成 `300`（慢读）或 `500`（快读）。

## 5. 自定义 Shortcode 开发教程与清单

### 5.1 本站自定义 Shortcode 速查

| 短代码 | 参数（命名 / 位置） | 示例写法（网页上显示的即干净语法，可直接复制） |
| :--- | :--- | :--- |
| `callout` | `type`（info/tip/warning/danger/note）或第 1 位置参数；`title` 或第 2 位置参数 | `{{</* callout type="tip" title="注意" */>}}正文{{</* /callout */>}}` |
| `badge` | `text` 或第 1 参数；`color`（orange/blue/green/pink/purple/gray）或第 2 参数 | `{{</* badge "进行中" "orange" */>}}` |
| `collapse` | `summary` / `title` / 第 1 参数；`open`（或兼容主题的 `openByDefault`） | `{{</* collapse "展开看答案" */>}}答案内容{{</* /collapse */>}}` |
| `timeline` | `data`（`data/timelines/` 下的文件名，不带扩展名） | `{{</* timeline data="learning" */>}}` |
| `kbd` | 第 1 参数：`+` 分隔的按键字符串 | `{{</* kbd "Ctrl + Shift + S" */>}}` |
| `imgproc` | `src`（页面包或 `assets/` 图片名）、`width`（默认 640）、`format`（默认 webp）、`alt`、`caption` | `{{</* imgproc src="diagram.png" width="640" */>}}` |

> 表格里的示例在网页上呈现的就是不带 `/*` 的正常短代码文本，可以直接复制到你自己的文章里使用。比如下面两个徽章就是真正运行出来的效果：

{{< badge "可正常使用" "green" >}} {{< kbd "Ctrl + S" >}}

### 5.2 模板里用到了哪些核心 API

- `.Get 0` / `.Get "title"`：读取参数（位置参数和命名参数二选一混写时 Hugo 会报错：同一次调用里要么全用位置参数，要么全用命名参数！）。
- `.Get "open"` 而不是 `isset .Params "open"`：位置参数调用时 `.Params` 是切片、命名参数调用时是字典，直接对 `.Params` 用 `isset "字符串键"` 会报类型错误；`.Get` 会自动兼容两种形态。
- `.Inner | $.Page.RenderString (dict "display" "block")`：把短代码包裹的 Markdown 渲染成 HTML（并且保留内部嵌套的其他 Shortcode！）。注意 `$.Page` 前面的 `$` 表示根上下文变量，防止在 `range` 循环内部调用时 `.` 已经变成别的对象。
- **要不要写 `.Inner` 决定了短代码能不能单标签调用**（本次搭建真实踩坑经验）：只要模板里出现了 `.Inner`，Hugo 的解析器就认为它是「可包裹内容」的短代码，要求调用时**要么写闭合标签** `{{</* /名字 */>}}`，**要么写成 `/>` 结尾的自闭合形式** `{{</* badge "x" / */>}}`（去掉里面空格写成 `<badge ... />`）。像 `badge`、`kbd`、`timeline`、`imgproc` 这种只用 `.Get` 参数、模板里完全不提 `.Inner` 的短代码，直接写单标签 `{{</* badge "x" */>}}` 就不会干扰外层 `callout` / `collapse` 的闭合配对。
- `hugo.Data`（不是旧版的 `site.Data`）：读取 `data/` 目录文件。注意旧写法 `.Site.Data` 自 Hugo v0.156.0 起弃用并被移除，v0.173 里写它会直接报 deprecated 错误！例如 `timeline.html` 里用 `index (index hugo.Data "timelines") $key` 取出对应 YAML；你可以自己在 `data/timelines/` 下新建一个 `habits.yaml`，写上 `title` 和 `items`（含 `date`、`title`、`tag`、`type`、`description`），然后在文章里写 `{{</* timeline data="habits" */>}}` 就能生成一条全新的时间线！

### 5.3 动手练习：5 分钟自己写一个「剧透遮罩」短代码

按下面三步操作，你会亲眼看到自己的模板出现在文章里：

1. 新建文件 `layouts/_shortcodes/spoiler.html`，内容写：

   ```go-html-template
   <span class="spoiler-box" title="点击文字查看剧透" onclick="this.classList.toggle('revealed')" style="cursor:pointer;">
     <span class="spoiler-text">{{ .Inner | $.Page.RenderString }}</span>
   </span>
   ```

2. 在 `assets/css/extended/20-components.css` 末尾追加样式：

   ```css
   .spoiler-text {
     background: var(--ink);
     color: transparent;
     border-radius: 4px;
     padding: 0 6px;
     transition: color 0.2s ease, background 0.2s ease;
     user-select: none;
   }
   .spoiler-box.revealed .spoiler-text,
   .spoiler-text:hover {
     color: var(--ink);
     background: rgba(217, 124, 60, 0.18);
     user-select: auto;
   }
   ```

3. 新建一篇草稿测试（或加到已有文章末尾）：

   ```markdown
   {{</* callout type="note" title="剧透测试" */>}}
   这部电影真正的凶手是：{{</* spoiler */>}}隔壁看似老实的园丁{{</* /spoiler */>}}！（鼠标移上去或点击显示）
   {{</* /callout */>}}
   ```

> 上面 Markdown 代码框里直接复制出来的就是可正常执行的短代码（源文件里加了防执行转义符而已）。另外提醒：这是纯前端 CSS 遮罩，只防手滑，不算真正的内容加密。

## 6. 数学公式深度个性化（宏、容错与无 JS）

### 6.1 自定义 LaTeX 宏实测

`hugo.toml` 中配置了：

```toml
[params.mathMacros]
  "\\R" = "\\mathbb{R}"
  "\\bold" = "\\mathbf{#1}"
```

（注意在双引号 TOML 字符串里反斜杠写两个 `\\`，因为 TOML 会把它们解析成一个 `\` 传给 KaTeX。）

`render-passthrough.html` 把这张表作为 `macros` 选项传给 `transform.ToMath`，因此在正文里你可以直接写短宏而不用每次敲长命令：

- 实数集符号：\(\R\)，区间可写 \(\R^2\)，配合宏粗体向量 \(\bold{x} \in \R^n\)！
- 矩阵示例（用宏写单位矩阵）：\(\bold{I}_2 = \begin{bmatrix}1 & 0 \\ 0 & 1\end{bmatrix}\)

> 如果删掉某篇文章里的宏或改 `mathMacros` 导致某个宏失效，构建时也不会全盘崩溃：我们的 `render-passthrough.html` 使用了 `with try (transform.ToMath ...)` 捕获错误——用 `warnf` 在终端打印一条警告（包含具体文件与行号位置），并在网页原位渲染一个带虚线红框的 `<code class="math-fallback">` 显示原始 LaTeX，**其他正常公式和整站构建照常完成**。如果你希望严格模式（一个公式写错立刻终止构建），把 `try` 改成直接调用 `transform.ToMath .Inner $opts`（默认 `throwOnError = true` 即报错即停）。

### 6.2 调整 KaTeX 编译参数

`render-passthrough.html` 中还可以加的 `options` 键（来自 Hugo 官方 `transform.ToMath` 文档）：

- `output`：`"htmlAndMathml"`（默认，兼顾视觉与屏幕阅读器无障碍 MathML）、`"html"`（更小，仅视觉 HTML）、`"mathml"`（原生 MathML，现代浏览器已支持，连 KaTeX CSS 都不需要！）。
- `strict`：`"ignore"`（本站值，容忍 LaTeX 里一些非严格写法）、`"warn"`、`"error"`。
- `fleqn`：`true` 时块级公式靠左对齐并留 2em 缩进（偏数学教材风格）；默认 `false` 居中。
- `errorColor`：出错公式文字颜色（默认 `#cc0000`）。

## 7. 图片个性化：页面包封面与 `imgproc`

PaperMod 封面的三种摆放位置及区别：

1. **Page Bundle 内**（推荐用于图文紧密相关的文章）：例如 `content/posts/markdown-kitchen-sink/cover.png` 和它的 `index.md` 放一起，Front Matter 写 `cover.image: "cover.png"`。图片文件跟着文章目录走，移动/重命名文章目录图片也不丢。
2. **全局 `assets/` 内**（多篇文章共用封面图时推荐）：本项目的 4 张封面 PNG 放在 `assets/` 根目录下，文章里写 `cover.image: "cover-feature.png"`，就能被 `cover.html` 匹配并生成响应式 `srcset`（本项目覆盖的 `cover.html` 也支持 `assets/` 子目录下的图片）。
3. **`static/` 目录或外链**：写 `cover.image: "/images/avatar.svg"` 或直接 `https://...`，主题原样引用，不生成 `srcset`，也不做尺寸处理（SVG 矢量图本身无损缩放，放 `static/` 正合适）。

`imgproc` 短代码则是演示「把页面包大图按指定宽度缩放并转码 WebP」的利器（在 [页面包实测文章](/posts/markdown-kitchen-sink/) 里能看到真实输出对比），其核心就是 Hugo 图片资源对象的 `.Resize "640x webp"` 方法。

## 8. 常用魔改速查食谱（拿来即用）

### 8.1 关闭/开启本站各个增强模块

打开 `hugo.toml` 的 `[params.personal]`，下面四个开关独立控制对应功能：

```toml
[params.personal]
  enableProgressBar = true         # 顶部阅读进度条
  enableReadingTools = true        # 右下角字号/字体小工具
  enableRelatedPosts = true        # 文末「相关阅读」推荐卡片
  enableSeriesBox = true           # 文末「所属系列」文章目录盒
  enableCustomSummaryMeta = true   # 正文后分类/系列胶囊与汉字数统计条
```

### 8.2 修改强调色为科技蓝 / 自然绿（一键换色板灵感）

如果你想把 warm-paper 换成内置色板中的 `tech-blue`（`#2f8fd8`）或 `forest-green`（`#5d9463`），只需编辑 `assets/css/extended/10-warm-paper-theme.css` 顶部的 `:root` 里的这几个变量：

```css
:root {
  /* 以科技蓝为例：改强调色与派生文字色，同时微调底色即可 */
  --orange: #2f8fd8;
  --orange-strong: #1c6db0;   /* 深一点的蓝，保证米白底上文字对比度 */
  /* 或者自然绿：*/
  /* --orange: #5d9463; */
  /* --orange-strong: #417649; */
}
```

### 8.3 给文章列表加「分类色点」

分类色板变量 `--cat-feature`、`--cat-config`、`--cat-personal`、`--cat-markdown`、`--cat-shortcode`、`--cat-notes` 已经定义在 `:root` 里，你可以在 `20-components.css` 中按分类名给链接加色点，例如给标签「功能测试」加暖橙圆点：

```css
/* 使用属性选择器匹配标签文字或 href */
a.custom-tag-pill[href*="/tags/%E5%8A%9F%E8%83%BD%E6%B5%8B%E8%AF%95"]::before {
  content: "";
  width: 7px;
  height: 7px;
  border-radius: 50%;
  background: var(--cat-feature);
}
```

## 9. 调试工具与自检命令

当模板报错或样式不对时，这些 Hugo v0.173 自带参数能救命（均为 `--help` 实测存在的参数）：

```bash
# 构建并打印所有模板/路径/i18n 警告（检查翻译缺失或路径冲突）
hugo --printPathWarnings --printI18nWarnings --printUnusedTemplates

# 查看每个模板的渲染耗时，定位慢模板
hugo --templateMetrics --templateMetricsHints

# 查看合并后真实生效的配置值（比肉眼读 toml 靠谱）
hugo config

# 列出草稿和未来文章
hugo list drafts
hugo list future
```

浏览器端排查样式：按 `F12` 打开开发者工具 → 选中元素（如 `<html>`）→ 在右侧「Computed / 计算样式」面板搜索 `--theme` 或 `--radius`，能直接看到当前生效的是哪一个值、被哪条 CSS 规则覆盖，比重启主题猜原因快得多。

## 10. 小结：推荐的安全修改顺序

1. 先改 `hugo.toml`（标题、菜单、`params.personal.cssVars`、开关）。
2. 再改 `assets/css/extended/` 里两个 CSS 文件（颜色、圆角、字体）。
3. 需要加区块时去改对应的 `extend_*.html`（内容、文末模块、页脚脚本）。
4. 最后才复制并覆盖完整的页面模板（如 `single.html`），并且每次只覆盖一个文件，确认无误后再继续。
