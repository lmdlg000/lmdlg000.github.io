---
title: "自定义 Shortcode 交互与嵌套测试合集"
slug: "shortcode-playground"
date: 2026-12-24T15:00:00+08:00
lastmod: 2026-12-28T21:00:00+08:00
draft: false
description: "集中测试 callout、badge、collapse、timeline、kbd 五种自定义/增强短代码的各种参数形式、颜色变体与多层嵌套表现。"
summary: "把本站自定义的五种 Shortcode 放在同一页做排列组合测试：五种提示类型、六种徽章颜色、多层折叠嵌套、双数据源时间线与按键组合。"
tags: ["Shortcode", "嵌套测试", "魔改组件"]
categories: ["个性化魔改"]
ShowToc: true
TocOpen: true
ShowBreadCrumbs: true
cover:
  image: "cover-personal.png"
  alt: "短代码测试封面（本地几何插图）"
  caption: "本页用到的所有短代码模板都在项目 layouts/_shortcodes/ 目录下，可直接打开修改"
---

这页专门测试**自定义组件的各种写法与边界组合**，方便你以后直接复制这里已经跑通的调用方式去写文章。

<!--more-->

## 1. badge 徽章：6 种颜色与两种传参方式

位置参数写法（第 1 个是文字，第 2 个是颜色名）：
{{< badge "默认暖橙" "orange" >}} {{< badge "信息蓝" "blue" >}} {{< badge "成功绿" "green" >}} {{< badge "柔和粉" "pink" >}} {{< badge "柔紫" "purple" >}} {{< badge "中性灰" "gray" >}}

命名参数写法（`text` 指定文字，`color` 指定颜色，顺序可以任意调换）：
{{< badge color="green" text="命名参数也支持" >}} {{< badge text="颜色传错时兜底为橙色" color="unknown-color" >}}

在正文中行内使用示例：当前构建环境是 {{< badge "Hugo v0.173.2" "orange" >}}，主题 {{< badge "PaperMod" "blue" >}}，搜索功能 {{< badge "无需后端" "green" >}}。

## 2. callout 提示框：五种预设与嵌套能力

{{< callout type="info" title="info —— 蓝色提示" >}}
适合写补充说明、背景知识或延伸阅读链接。
{{< /callout >}}

{{< callout type="tip" title="tip —— 绿色小贴士" >}}
适合写让操作更顺手的技巧，比如按 {{< kbd "Alt + T" >}} 切换主题，按 {{< kbd "Alt + G" >}} 返回页面顶部。
{{< /callout >}}

{{< callout type="warning" title="warning —— 琥珀色注意" >}}
适合写「改了可能会踩坑」的地方，比如 `unsafe = true` 的安全性边界、`[permalinks]` 变更后旧链接失效。
{{< /callout >}}

{{< callout type="danger" title="danger —— 红色危险警告" >}}
适合写会丢数据或导致安全问题的操作，例如把 `public/` 目录下的文件当作源文件去手改（下次 `hugo` 构建会被覆盖！永远改 `content/` 里的 Markdown 源文件）。
{{< /callout >}}

{{< callout type="note" title="note —— 灰色备注" >}}
适合放旁注、补充出处或不太重要的细节说明。
{{< /callout >}}

**标题里也可以用 Markdown 与徽章**（比如下面这个标题里的徽章是在参数里渲染出来的）：

{{< callout type="tip" title="新版本已就绪 —— 支持列表与引用块" >}}
除了段落，提示框正文里也可以放完整的列表和引用：

- 第一条要点：改配置在 `hugo.toml`。
- 第二条要点：单篇覆盖在文章 Front Matter。

> 提示框内的引用块：检查左侧橙色边框与提示框边框叠加时的视觉间距。
{{< /callout >}}

## 3. collapse 折叠面板：多种参数兼容与深层嵌套

本站覆盖了主题自带的 `collapse.html`，因此它现在**同时兼容四种写法**：

{{< collapse "写法 1：位置参数直接给标题" >}}
在模板里对应 `{{ .Get 0 }}`。这是写起来最短的形式。
{{< /collapse >}}

{{< collapse summary="写法 2：主题原版 summary 参数（向后兼容）" >}}
PaperMod 原版 `collapse.html` 读的是 `summary` 参数，如果你以前的文章写了 `summary="..."`，覆盖后依然正常显示。
{{< /collapse >}}

{{< collapse title="写法 3：title 参数 + open=true 默认展开" open=true >}}
这一格因为设了 `open=true`（或 `openByDefault=true`），页面一打开就是展开状态，不需要点击。
{{< /collapse >}}

{{< collapse summary="写法 4：超大号综合嵌套测试（里面套提示框、徽章、二级折叠与代码块）" >}}

外层折叠里先放一个提示框：

{{< callout type="info" title="我在折叠面板里面" >}}
验证嵌套调用时 `$.Page.RenderString` 能正确处理内部 Markdown 和内层短代码而不转义 HTML。
{{< /callout >}}

再放一个内层折叠面板（HTML 原生 `<details>` 标签天然支持嵌套）：

{{< collapse "内层折叠：再点我展开第二层" >}}
第二层内容里还有一枚徽章：{{< badge "Layer 2" "purple" >}} 与组合键 {{< kbd "Ctrl + Alt + Del" >}}

```python
# 第二层折叠中的 Python 代码块高亮测试
def hello(name: str) -> str:
    return f"你好，{name}！"
```
{{< /collapse >}}

外层折叠结尾的正常段落：即使内部有嵌套折叠块，外层这块段落也应当自然接在下面，间距正常、不出现 `<p>` 标签残留文本。

{{< /collapse >}}

> 如果你页面上看到任何字面字符串 `<p>`、`</div>` 或 `data-shortcode` 之类的占位符残留，说明短代码闭合写法写错了（例如无内嵌内容的短代码多加了 `{{</* /xxx */>}}`）。本页刻意包含了长嵌套组合，就是为了帮你验证模板健壮性。

## 4. kbd 按键短代码与 PaperMod 内置快捷键

| 操作目标 | 快捷键（HTML `<kbd>` 元素样式来自 kbd 短代码） | 来源 |
| :--- | :--- | :--- |
| 回到首页 | {{< kbd "Alt + H" >}} | PaperMod `header.html` logo 的 `accesskey="h"` |
| 切换浅色/深色主题 | {{< kbd "Alt + T" >}} | PaperMod `header.html` `#theme-toggle` 的 `accesskey="t"` |
| 聚焦搜索框 | {{< kbd "Alt + /" >}} | PaperMod `header.html` 对 `layout` 为 `search` 的菜单项加 `accesskey="/"` |
| 返回页面顶部 | {{< kbd "Alt + G" >}} | PaperMod `footer.html` `#top-link` 的 `accesskey="g"` |
| 自定义组合键示例 | {{< kbd "Ctrl + Shift + P" >}} | 本项目 `layouts/_shortcodes/kbd.html` 用 `strings.TrimSpace` 去空格渲染 |

> 浏览器说明：`accesskey` 在不同操作系统/浏览器上的组合键可能是 `Alt + 字母`（Windows Chrome/Firefox）或 `Ctrl + Alt + 字母`（部分 Linux/Windows 浏览器），属于浏览器标准行为。

## 5. timeline 时间线：一篇文读取多个不同数据源

**数据源 A**：`data/timelines/roadmap.yaml`（不传 `data` 参数时默认读它）

{{< timeline >}}

**数据源 B**：`data/timelines/learning.yaml`（通过 `data="learning"` 指定文件名）

{{< timeline data="learning" >}}

验收点：

- 两条时间线的标题、条目数与文字内容完全不同，证明数据确实是按文件名从 `data/timelines/` 动态读取的，而不是写死在模板里。
- 每条状态标签（已完成 / 进行中 / 待规划）的颜色不同（分别对应绿、橙、灰徽章）。
- 如果你把 `data` 参数改成一个不存在的名字（比如 `data="not-exist"`），构建终端会出现 `WARN` 提示，页面上也会显示一个友好的占位框告诉你缺少哪个 YAML 文件，**不会导致整站构建失败**。
