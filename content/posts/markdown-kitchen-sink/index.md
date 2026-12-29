---
title: "Markdown 语法与图片处理实测（页面包 Page Bundle 版）"
slug: "markdown-kitchen-sink"
date: 2026-12-23T09:30:00+08:00
lastmod: 2026-12-28T21:00:00+08:00
draft: false
description: "演示 Hugo 叶面包（Page Bundle）如何组织文章与本地图片、自动生成响应式封面 srcset、图片宽高防抖动属性，以及 Hugo 图片处理管线（缩放 + 转码 WebP）。"
summary: "以目录为单位组织文章（index.md + 本地图片）是 Hugo 最推荐的图片管理方式。本文展示封面响应式 srcset、原生图片自动宽高属性、内置 figure 短代码与自定义 imgproc 图片转码。"
tags: ["Markdown", "页面包", "图片处理"]
categories: ["功能测试"]
ShowToc: true
TocOpen: true
ShowBreadCrumbs: true
cover:
  image: "cover.png"
  alt: "页面包封面图（与 index.md 同目录的 PNG）"
  caption: "本封面与 index.md 在同一文件夹（Page Bundle）。正式 hugo 构建后右键检查图片可看到多宽度 srcset"
---

> 这不是一个单独命名的 `xxx.md` 文件，而是一个目录 `content/posts/markdown-kitchen-sink/`，里面放着主文档 `index.md` 和资源文件。Hugo 把这种结构称为 **Leaf Bundle（叶面包 / 页面包）**。

```text
content/posts/markdown-kitchen-sink/
├── index.md      # 本文正文与 Front Matter
├── cover.png     # 封面图（1200×630，供 cover.image 匹配）
└── diagram.png   # 正文插图（1400×630，供原生图片与 imgproc 使用）
```

<!--more-->

## 1. 封面图的自动响应式 srcset

本文 `cover.image` 只写了文件名 `"cover.png"`，没有写任何路径前缀。PaperMod 的 `cover.html` 模板会先在当前页的资源集合 `.Resources` 里按 `*cover.png*` 匹配，找到这张 PNG。

- **在正式构建（`hugo` 或 `hugo --minify`）下**：主题把这张 1200px 宽的 PNG 自动缩放生成 360w、480w、720w、1080w 多个副本，并在 `<img>` 标签里输出 `srcset` 与 `sizes`。浏览器会根据屏幕宽度自动挑选最合适的尺寸下载（手机只下载小图，省流量且清晰）。
- **在 `hugo server`（开发模式）下**：主题默认跳过尺寸处理直接输出原图以加快实时预览（源码条件 `$prod = (hugo.IsProduction | or (eq site.Params.env "production"))`）。因此**想看 srcset 效果，请运行一次 `hugo --minify` 后查看 `public/` 或部署预览**。

## 2. 原生 Markdown 图片（自动宽高与懒加载）

直接在正文写普通的 Markdown 图片语法，括号里只写**同目录的文件名**：

```markdown
![流程节点结构示意图](diagram.png "鼠标悬停在这里会看到这行 title 提示")
```

实际渲染效果如下：

![流程节点结构示意图](diagram.png "鼠标悬停在这里会看到这行 title 提示")

PaperMod 自带的 `layouts/_markup/render-image.html` 渲染钩子帮我们做了两件很省心的事：

1. 检测到 `diagram.png` 是当前页的资源（`.PageInner.Resources.Get`）且属于可处理位图格式，就自动把真实像素 `width` 和 `height` 写进 `<img>` 标签。浏览器在图片下载完成前就能预留正确比例的位置，**避免页面排版突然跳动（改善 CLS 核心网页指标）**。
2. 自动加上 `decoding="async"` 和 `loading="lazy"`（懒加载：滚到屏幕附近才加载图片）。

> 提示：如果 `hugo.toml` 中 `unsafe = false`，上面这种纯 Markdown 图片照样正常显示（Markdown 语法生成的 HTML 不受 `unsafe` 影响，只有手写的原生 HTML 标签才受它控制）。

## 3. 自定义 imgproc 短代码：Hugo 图片处理管线

上面那张 `diagram.png` 原始宽度是 1400px。如果我们想让它以更小体积展示，或者统一转换为现代格式 WebP，可以用本项目自定义的 `imgproc` 短代码：

调用示例（下面这行是真实执行的短代码，后面是生成结果）：

{{< imgproc src="diagram.png" width="640" format="webp" alt="缩放并转换为 WebP 的示意图" caption="使用 imgproc 缩放为 640px 宽并转码为 WebP（由 Hugo 在构建时处理）" >}}

再来一个 420px 宽的小图版本，和原图并排感受尺寸控制：

{{< imgproc src="diagram.png" width="420" format="webp" alt="小尺寸 WebP 示意图" caption="宽度设为 420px 的另一张缩略图，高度由 Hugo 按原始宽高比自动计算" >}}

验收方法：查看构建目录 `public/posts/markdown-kitchen-sink/`，你会看到类似 `diagram_hu_xxxxxxxxxxxxxxxx_640x0_resize_q82_bgfff_box_r2_...webp` 的处理后文件；图片下方 `<figcaption>` 里也打印了原图宽度与输出宽高的对比。

## 4. 内置 figure 短代码与自绘图片

如果图片不在页面包里，而是放在 `static/images/` 下，用主题内置的 `figure` 短代码更直接（`src` 写明确 URL）：

{{< figure src="/images/avatar.svg" alt="暖纸研所徽标" caption="这张 SVG 来自 static/images/avatar.svg（矢量格式，任意放大不失真）" width="150" align="center" >}}

## 5. 高密度 Markdown 排版压力测试

本节用来测试列表、表格、引用、代码、折叠块混排时的间距与对齐，同时也是很好的**全文搜索测试素材**。

### 5.1 混排清单

1. **加粗短句**：负责提炼每一点的结论。
   - 补充细节 A：解释为什么（背景信息、适用范围）。
   - 补充细节 B：给出怎么做（关键命令或配置键名）。
2. **代码命令**：使用行内代码格式，例如 `hugo new content posts/demo.md`。
   - 在窄屏手机上检查超长英文路径字符串是否会撑破卡片容器。
3. **混合中英文排版**：Hugo 的 CJK 扩展 `eastAsianLineBreaksStyle = "simple"` 能减少中文换行处多出来的空格（例如中文句子里换行紧跟着英文 Hugo 或 API 时）。

### 5.2 宽表格横向滚动测试

故意放一张列数较多的表格，测试在手机窄屏上的可读性：

| 字段名 | 所属层 | 数据类型 | 默认值 | 是否必填 | 示例值 | 备注 |
| :--- | :--- | :--- | :--- | :---: | :--- | :--- |
| `title` | Front Matter | string | 文件名 slug | 建议填写 | `"示例标题"` | 显示在文章顶部 h1 |
| `date` | Front Matter | datetime | 当前时间 | 建议填写 | `2026-12-23T09:30:00+08:00` | 影响默认排序 |
| `draft` | Front Matter | bool | `true`（模板） | 否 | `false` | 草稿不进入正式构建 |
| `ShowToc` | Front Matter / params | bool | `false` | 否 | `true` | 覆盖全局目录开关 |
| `contentLength` | params.search | int | 0（不限） | 否 | `20000` | 限制搜索索引正文字符数 |

### 5.3 代码与引用交替

```bash
# 查看当前所有草稿文章（不会修改任何文件）
hugo list drafts

# 查看未来才到 publishDate 的文章
hugo list future

# 一次性测试「草稿 + 未来文章」在开发服务器中是否可见
hugo server -D -F
```

> **排版验收要点**：检查上方代码块的左右内边距、引用块的暖橙竖条、列表项间距、以及文末标签胶囊是否与上面内容保持舒适的留白。如果你想调大正文最大宽度，去 `hugo.toml` 的 `[params.personal.cssVars]` 把 `"--main-width"` 改成 `"880px"` 即可。

## 6. 全文搜索自测提示

打开顶部「搜索」菜单，试着输入以下关键词，看看能不能搜到本文：

- `imgproc`（代码与标题词）
- `响应式`（正文中文词）
- `diagram.png`（带标点的文件名，会按字符串匹配）
- `srcset`（英文技术词）
