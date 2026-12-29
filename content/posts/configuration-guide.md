---
title: "配置方法详解：hugo.toml、Front Matter 与命令行（v0.173 版）"
slug: "configuration-guide"
date: 2026-12-21T10:00:00+08:00
lastmod: 2026-12-28T21:00:00+08:00
draft: false
description: "逐项解释本站 hugo.toml、PaperMod 参数、菜单、Taxonomy、搜索、Markdown/数学配置与文章 Front Matter 的写法，并专门整理 Hugo v0.173 与旧版教程的差异。"
summary: "很多网上搜到的 Hugo 配置教程已落后于 v0.173。本文对照当前可运行的 hugo.toml 逐项讲解真实生效的键名、层级与 Front Matter 覆盖规则。"
tags: ["hugo.toml", "Front Matter", "配置教程"]
categories: ["配置方法"]
series: ["Hugo 实战实验室"]
ShowToc: true
TocOpen: true
ShowBreadCrumbs: true
cover:
  image: "cover-config.png"
  alt: "配置方法详解封面（蓝调几何卡片插图）"
  caption: "本篇 TocOpen = true，覆盖全局默认的 TocOpen = false，所以顶部目录默认展开"
---

> 一句话记住配置优先级：**Front Matter 页面参数 > `[params]` 全局参数 > 主题默认值**。
> 查看「所有配置合并后的最终结果」最简单的方法是运行 `hugo config`（或导出 JSON：`hugo config --format json`）。

<!--more-->

## 1. 项目目录结构与文件放哪

本项目使用 Hugo v0.173 官方新版模板目录约定（PaperMod 最新版要求 Hugo >= 0.158.0）：

```text
ins/                                # 本项目根目录（只管这一个 project）
├── hugo.toml                       # 主配置文件（单一文件，注释详尽，方便你直接改）
├── archetypes/                     # 新建文章时自动填充的模板
│   ├── default.md                  #   兜底模板
│   ├── posts.md                    #   content/posts/ 下新建文章时自动命中
│   └── notes.md                    #   加 --kind notes 时命中
├── assets/                         # 参与构建处理的资源（CSS 打包、全局图片处理）
│   ├── css/extended/               #   PaperMod 自动合并这里所有 *.css 到样式表末尾
│   │   ├── 10-warm-paper-theme.css #     暖纸色板与主题变量覆盖
│   │   └── 20-components.css       #     自定义组件与交互样式
│   └── cover-feature.png 等        #   全局封面图（直接放 assets/ 根目录，供 cover.html 生成响应式 srcset）
├── content/                        # 你的 Markdown 文章和页面
│   ├── _index.md                   #   首页元信息（不写文章正文，避免和欢迎卡重复）
│   ├── about.md                    #   /about/ 独立页面
│   ├── archives.md                 #   layout: "archives" 开启归档页
│   ├── search.md                   #   layout: "search" 开启搜索页
│   └── posts/                      #   文章栏目 /posts/
├── data/                           # 结构化数据（YAML/JSON），模板用 hugo.Data 读取
│   └── timelines/roadmap.yaml      #   timeline 短代码的数据源
├── layouts/                        # 项目级模板覆盖与扩展（优先级高于 themes/）
│   ├── 404.html                    #   自定义 404 页
│   ├── _markup/                    #   Markdown 渲染钩子（代码块钩子、passthrough 公式钩子）
│   ├── _partials/                  #   扩展钩子 partial（extend_head / footer / post_content）
│   └── _shortcodes/                #   自定义 Shortcode 模板
├── static/                         # 原样复制到 public/ 根目录的文件（不经过 Hugo 处理）
│   ├── css/vendor/katex.min.css    #   本地 KaTeX 样式（同目录 fonts/ 放 woff2 字体）
│   ├── images/                     #   徽标、favicon、头像
│   └── js/vendor/mermaid.min.js    #   本地 Mermaid 库（3.41MB，仅图表页按需加载）
└── themes/PaperMod/                # 主题源码（只读参考，不要直接改这里！）
```

**新旧目录对照**：网上旧教程常写 `layouts/partials/`、`layouts/shortcodes/`、`layouts/_default/_markup/`。Hugo v0.173 仍兼容其中部分旧路径，但官方新版推荐统一写 `layouts/_partials/`、`layouts/_shortcodes/`、`layouts/_markup/`（与本主题 `themes/PaperMod/layouts/` 完全一致），**同名文件保持同一层级**即可稳定覆盖。

## 2. Hugo v0.173 与旧版教程关键差异

| 事项 | 旧教程常见写法 | 当前 Hugo v0.173 推荐写法 | 说明 |
| :--- | :--- | :--- | :--- |
| 分页大小 | 顶层 `paginate = 10` | `[pagination]` 下 `pagerSize = 10` | 顶层 `paginate` 已迁移 |
| 语言/区域编码 | `languageCode = "zh-CN"` | `locale = "zh-Hans-CN"` | `languageCode` 自 v0.158.0 废弃；`zh-CN` 建议写成带 script 的 `zh-Hans-CN` |
| 图片质量 | `imaging` 下 `quality = 82` | `imaging.jpeg.quality` / `imaging.webp.quality` | 顶层 `imaging.quality` 自 v0.163.0 弃用（本 Demo 实测会出 WARN） |
| 模板目录 | `layouts/partials/` 等 | `layouts/_partials/`、`layouts/_shortcodes/` | 新下划线前缀规范 |
| 数学公式渲染 | 引入外部 CDN MathJax / KaTeX JS | `passthrough` + `render-passthrough.html` 调 `transform.ToMath` | 构建期用内置 KaTeX 编译，无需浏览器跑 JS，也无外部 CDN |
| 短代码执行时机 | 旧文说 `{{</* */>}}` 先执行、`{{%/* */%}}` 后执行 | **`{{</* */>}}` 为 post-render（后执行）；`{{%/* */%}}` 为 pre-render（先执行）** | Hugo 新版短代码语义调整，详见第 8 节！ |
| 读取 `data/` 数据 | `site.Data` / `.Site.Data` | **`hugo.Data`**（全局函数命名空间） | `.Site.Data` 自 v0.156.0 弃用并被移除，本 Demo 实测报错 |
| 短代码参数判断 | 对 `.Params` 用 `isset .Params "open"` | 用短代码方法 `.Get "open"` | 位置参数调用时 `.Params` 是切片，`isset` 传字符串键会报错 |

> 上面「`imaging.quality` 弃用」和「短代码执行时机」都是我们在搭建本 Demo 时用 Hugo v0.173.2 实跑出来的真实结果，不是照抄旧资料。

## 3. TOML 文件格式核心规则

`hugo.toml` 使用 TOML 语法。记住三条就不会踩坑：

### 3.1 表作用域陷阱（最常见静默失效原因）

在 TOML 中，一旦遇到 `[section]` 标题，**后面写的键都属于这张表，直到下一个 `[section]` 出现为止**。例如下面这段是**错误示范**：

```toml
[markup.goldmark]
  defaultMarkdownHandler = "goldmark"   # 这个键属于 goldmark 表

# 危险！因为前面已经有 [markup.goldmark]，这一行会被塞进 markup.goldmark 里，而不是根级！
summaryLength = 50
```

正确做法：像本站 `hugo.toml` 那样，把所有根级键（`baseURL`、`title`、`locale`、`summaryLength`、`copyright` 等）**集中写在第一个 `[section]` 之前**。如果你怀疑某个键没生效，运行 `hugo config --format json` 看它实际落到了哪一层。

### 3.2 普通表与数组表

- `[params]`、`[markup]`：一张普通表，下面写 `key = value`。
- `[[menu.main]]`、`[[params.socialIcons]]`：**数组表**，每写一次 `[[...]]` 就向列表里追加一个元素。所以顶部菜单每一项都要写一次 `[[menu.main]]`。
- 多行文本用三引号 `"""..."""`，适合写 `homeInfoParams.Content` 这种带换行的 Markdown。

### 3.3 注释与引号（写反斜杠定界符时最容易多打斜杠）

- `#` 后面到行尾是注释。
- 双引号字符串 `"..."` 支持反斜杠转义（如 `\\` 表示一个反斜杠），因此写 LaTeX 定界符 `\(` 必须写成 `"\\("`。
- **单引号字面量字符串 `'...'` 不做任何转义**：里面写几个反斜杠就是几个！写 `'\('` 就是一个反斜杠，写 `'\\('` 反而会变成两个反斜杠。因此推荐像本站这样用单引号写公式定界符：

下面这段直接对应本项目的真实 `hugo.toml`：

```toml
[markup.goldmark.extensions.passthrough.delimiters]
  inline = [['\(', '\)']]
  block = [['$$', '$$'], ['\[', '\]']]
```

## 4. 根级配置逐项解释

| 键名 | 本站值 | 作用与修改建议 |
| :--- | :--- | :--- |
| `baseURL` | `"https://example.org/"` | 正式部署时的域名，**末尾保留 `/`**。本地运行 `hugo server` 时会自动用 `http://localhost:1313/` 覆盖它，所以平时开发不用改。若部署在子目录如 `https://example.com/blog/`，直接填完整子路径 URL。 |
| `title` | `"暖纸研所"` | 站点名称。改它同时影响 `<title>`、左上角文字（除非设了 `params.label.text`）、页脚与 RSS 标题。 |
| `theme` | `"PaperMod"` | 对应 `themes/PaperMod` 目录名（大小写不敏感但建议完全一致）。 |
| `locale` | `"zh-Hans-CN"` | 区域格式，决定日期格式如 `2026年12月21日`。官方说明 `zh-CN` 这类不带 script 的标签建议写成 `zh-Hans-CN`。 |
| `defaultContentLanguage` | `"zh"` | 默认内容语言键。PaperMod 的界面翻译文件名是 `i18n/zh.yaml`，因此语言键用 `zh` 能自动命中简体中文包（`i18n` 里的「目录」「分钟」「上一页」等文字就是它提供的）。 |
| `copyright` | 自定义字符串 | 页脚版权文字，支持 Markdown 链接语法。 |
| `enableRobotsTXT` | `true` | 生成 `public/robots.txt`；PaperMod 自带 `layouts/robots.txt` 模板。 |
| `summaryLength` | `50` | 未指定摘要且未写 `<!--more-->` 时自动摘要的长度。对中文不如手写 `summary` 或 `<!--more-->` 精准。 |
| `hasCJKLanguage` | `true` | 告知 Hugo 页面含 CJK 字符，改善词数统计与摘要切分。 |
| `pluralizelisttitles` / `capitalizelisttitles` | `false` | 关闭英文复数 `s` 与列表标题首字母强制大写（适合中文标题）。 |
| `titleCaseStyle` | `"none"` | 不做英文标题大小写转换，避免 `Hugo API` 被改成奇怪的大小写。 |

关于 `<html lang>`：PaperMod 的 `baseof.html` 写的是 `{{ site.Language }}`（语言键 `zh`），所以输出 `lang="zh"`。`zh` 本身是合法的 BCP 47 简体中文语言标签；如果你希望它显示 `zh-Hans-CN`，可在项目 `layouts/baseof.html` 覆盖主题文件并把 `site.Language` 改成 `.Language.Locale`（参见 [个性化指南](/posts/personalization-deep-dive/) 的覆盖原则）。

## 5. 菜单、分类法、固定链接与输出格式

### 5.1 导航菜单 `[menu]`

```toml
[[menu.main]]
  name = "文章"
  url = "/posts/"
  weight = 2
```

- `[[menu.main]]` 对应模板里的 `site.Menus.main`。
- `weight` 数字越小越靠左；**它对菜单立即生效**（与文章列表默认按日期排序不同）。
- 带 `://` 的外链（如 `https://...`）会被 PaperMod 自动加上「在新窗口打开的小箭头」图标；站内链接建议以 `/` 开头并以 `/` 结尾（PaperMod 模板会自动补尾斜杠并处理当前页高亮 `.active`）。
- **边界提醒**：PaperMod 的 `header.html` 只循环渲染一层 `<li>`，不支持配置 `parent` 生成多级下拉菜单。需要二级菜单时需自行扩展 `header.html`。

### 5.2 Taxonomies 分类法

`hugo.toml` 中 `category = "categories"`、`tag = "tags"`、`series = "series"`：

- **等号左边**是逻辑标识（在 Front Matter 写 `categories:`、`tags:`、`series:`，或在模板写 `.GetTerms "tags"`）。
- **等号右边**是 URL 路径（`/tags/`、`/categories/`、`/series/`）。把 `series` 右边改成 `"topics"`，系列 URL 就会变成 `/topics/`，但 Front Matter 键仍叫 `series`。
- 不想用 `series`：删掉 `[taxonomies]` 里的 `series = "series"` 行、删掉菜单里 `/series/` 那一项，并把 `params.personal.enableSeriesBox` 设为 `false` 即可。

### 5.3 固定链接与 URL 控制

本项目配置了：

```toml
[permalinks]
  [permalinks.page]
    posts = "/posts/:slug/"
```

实测规律：**`:slug` 默认取的是页面 `Slug`，未显式指定 `slug` 时 Hugo 会把标题转成小写连字符 slug**（例如标题 `My Hugo Note` 即使文件名是 `abc.md`，URL 也会变成 `/posts/my-hugo-note/`）。

因此对 URL 有固定要求时，建议在 Front Matter 显式控制：

- `slug: "feature-tests"`：只改最后一段路径（推荐，干净可控）。本项目所有文章都显式写了 `slug`。
- `url: "/special/path/"`：**直接指定完整相对 URL**，优先级高于 `permalinks` 规则（`content/search.md` 与 `content/archives.md` 就靠它固定为 `/search/` 和 `/archives/`）。
- `aliases: ["/old-url.html"]`：为旧地址生成静态跳转页（含 `<link rel="canonical">` 和 meta 刷新），适合做改版后的旧链接兼容。本站 [功能测试文章](/posts/feature-tests/) 就生成了 `/feature-check.html`。
- **Page Bundle（目录 + `index.md`）注意**：因为文件内容基名是 `index`，建议显式写 `slug`，否则可能得到 `/posts/index/` 之类的路径。

### 5.4 输出格式 `[outputs]` 与站内搜索

```toml
[outputs]
  home = ["html", "rss", "json"]
```

PaperMod 的搜索页（`layout: "search"`）加载前端脚本 `fastsearch.js`，通过 fetch 请求首页的 JSON 输出 `/index.json` 来建立搜索索引。默认 `[outputs] home` 只有 `["html", "rss"]`，**漏加 `"json"` 会导致 `/index.json` 404、搜索框一直不可用**。这是配置 PaperMod 搜索时最常见的一步遗漏。

PaperMod 自带的 `layouts/index.json` 模板只索引 `site.RegularPages`（普通文章页），并**自动跳过**：草稿、`searchHidden: true` 的页面、`layout` 为 `archives` 或 `search` 的页面。

### 5.5 相关文章 `[related]`

**v0.173.0 新规则（重点，网上旧教程几乎都没更新）**：索引 Front Matter 参数（包括 `tags`、`categories`、`series` 等分类字段）时，`name` 必须写成 **`params.tags` 这种带 `params.` 前缀**的形式！直接写 `tags` 会索引不到内容导致相关文章为空（本 Demo 实测踩坑后修复）。

- `weight`：相对权重（例如 `tags` 写 3、`categories` 写 2，表示共享一个标签的重要性约是共享一个分类的 1.5 倍），不用写 0–100 的绝对大数。
- `threshold`：取值范围 `0` 到 `100` 的最低相关性分数，越小匹配越宽松（本站设 `50`）。
- `includeNewer`：默认是 `false`（旧文章不会推荐比它晚发布的文章）；本站设为 `true` 让新文旧文能互相推荐。
- `toLower = true`：英文标签不区分大小写。

本站在 `layouts/_partials/extend_post_content.html` 里用 **`site.RegularPages.Related .`**（页集合方法，注意不是 `.Related` 单页字段）获取最多 3 篇相关文章。另外注意一旦你在 `hugo.toml` 里写了 `[related]` 表，Hugo 就不再套用默认索引列表，所以 `indices` 里需要的项必须写全。如果某篇太冷门匹配不到相关文章，它会自动不显示该区块，不会留下空白标题。

## 6. PaperMod 主题参数 `[params]` 详解

### 6.1 开关与文章元信息

以下 `Show*` 参数写在 `hugo.toml` 的 `[params]` 里对所有文章生效，写在单篇文章 Front Matter 里**只覆盖当前文章**（注意 Front Matter 里不要放进嵌套的 `params:` 表——PaperMod 这些参数是直接读顶层 `.Param "ShowToc"` 的）：

| 参数名 | 本站全局值 | 作用 |
| :--- | :---: | :--- |
| `ShowReadingTime` | `true` | 顶部 meta 显示预计阅读时间 |
| `ShowWordCount` | `false` | 顶部 meta 显示词数（中文场景建议保持关闭，用我们的自定义汉字统计） |
| `ShowPostNavLinks` | `true` | 文末显示前一篇 / 后一篇链接（按钮文案沿用主题自带的「上一页 / 下一页」词条） |
| `ShowBreadCrumbs` | `true` | 文章页顶部显示「主页 › 栏目 › …」面包屑 |
| `ShowToc` | `false` | 是否显示文章目录（本文设 `ShowToc: true` 单独开启） |
| `TocOpen` | `false` | TOC 默认展开还是折叠（本文设 `TocOpen: true` 单独覆盖） |
| `ShowCodeCopyButtons` | `true` | 代码块复制按钮（桌面悬停显示；我们额外魔改了触屏常显） |
| `ShowShareButtons` | `false` | 分享按钮（链接到外部社交网站，注意隐私与需求再开启） |
| `ShowRssButtonInSectionTermList` | `true` | 栏目/标签页标题旁显示 RSS 图标 |
| `ShowPageNums` | `true` | 分页链接显示「上一页 / 2」页码 |
| `ShowAllPagesInArchive` | `true` | 归档页聚合全站文章 |
| `disableSpecial1stPost` | `true` | 关闭首页第一篇文章的特殊放大样式 |

### 6.2 首页模式：文章流 vs Profile 名片

PaperMod 提供两种首页模式（`themes/PaperMod/layouts/list.html` 控制）：

1. **当前默认：文章流 + 欢迎信息卡**
   - 条件：`profileMode.enabled = false`
   - 顶部欢迎卡内容来自 `[params.homeInfoParams]`（`Title` 和 `Content`），保存后卡片下方接文章列表与分页。
   - 如果 `content/_index.md` 里也写了正文，它也会显示在欢迎卡上方，所以本站 `content/_index.md` 只保留 front matter。
2. **可选：Profile 个人名片首页**
   - 把 `hugo.toml` 中 `[params.profileMode]` 的 `enabled` 改为 `true` 即可（本站已预填了 `title`、`subtitle`、`imageUrl = "images/avatar.svg"` 和两组按钮）。
   - `imageUrl` 若非 `http` 外链，主题会先去 `assets/` 用 `resources.Get` 找，找不到再按 `static/` 的 `absURL` 找。本站头像放在 `static/images/avatar.svg`，所以写 `"images/avatar.svg"` 能命中。
   - `buttons` 是数组表 `[[params.profileMode.buttons]]`：站内按钮写 `"/posts/"`，外链按钮写完整 `https://...`（模板识别到 `://` 会自动加外链图标）。

### 6.3 封面图 `cover` 参数与源码级细节

```yaml
cover:
  image: "cover-feature.png"
  alt: "封面替代文字"
  caption: "封面说明文字（支持 Markdown）"
  hiddenInList: false      # true 则在列表页卡片隐藏封面
  hiddenInSingle: false    # true 则在文章详情页隐藏封面（hidden 同时控制两者）
```

直接阅读 `themes/PaperMod/layouts/_partials/cover.html` 源码可确认三个实用事实：

- **找图顺序**：先查当前页 Page Bundle（`.Resources.ByType "image"`），再查全局 `assets/`（`resources.ByType "image"`），最后回退把 `cover.image` 当 `absURL` 字符串原样输出（适用于 `static/` 或外部 URL）。
- **无需 `relative` 参数**：主题源码注释明确写了 *We are not using the .Param.cover.relative to decide the location of image*，所以网上旧教程让你加的 `relative: true` 在新版里其实不影响查找逻辑。
- **本项目已覆盖 `cover.html` 修复两个本地预览小毛病**（见 `layouts/_partials/cover.html`）：
  1. 主题原版把图片 `src` 和 `srcset` 写成 `.Permalink`（绝对 URL），当 `baseURL` 还是 `https://example.org/` 时，本地预览文章封面会去请求 `example.org` 导致图片破图；我们改成了 `.RelPermalink`（相对根路径 `/...`），本地与正式部署都能正常显示。
  2. 原版匹配模式 `*文件名*` 中的单个 `*` 不跨 `/` 目录分隔符，导致把封面放在 `assets/` 的子文件夹时写纯文件名匹配不到。我们把匹配改成了 `**文件名` 支持跨目录，因此直接放在 `assets/` 根目录或子目录都能命中。
- **`srcset` 只在「生产模式且栅格图」生成**：源码判断条件是 `in $processableFormats ... and (eq $prod true)`，其中 `$prod` 是 `hugo.IsProduction` 或 `params.env == "production"`。因此在 `hugo server`（默认 development）下看源码发现没有 `srcset` 是**性能优化而非错误**，运行 `hugo --minify` 输出 `public/` 后再查看即可看到多尺寸 `srcset`。SVG 格式不可光栅缩放，会直接原图输出 `<img>`。

### 6.4 搜索参数 `[params.search]` 与社交图标

- `fields`：索引字段列表，如 `["title", "tags", "summary", "description", "content"]`。`title`、`tags`、`summary` 在脚本中权重更高，`content` 匹配正文中部/后部权重为 1。
- `limit`：最大结果数（本站 20）；`contentLength`：每篇索引的最大字符数（本站 20000）。
- `fuzzy` / `casesensitive`：模糊纠错与大小写开关。**中文主要靠子串匹配**（输入连续汉字即可命中），英文单词拼写容错主要靠 `fuzzy`。
- 社交图标 `[[params.socialIcons]]`：`name` 对应 `themes/PaperMod/layouts/_partials/svg.html` 中的分支名（如 `github`、`rss`、`email`、`x`、`bilibili` 是否存在可先在该文件搜索确认），`url` 填链接。注意主题默认给所有社交链接加了 `target="_blank"`，连 `mailto:` 也是——如需改行为请覆盖 `social_icons.html`（教程见个性化指南）。

## 7. Markdown、代码高亮、TOC 与数学配置

### 7.1 `[markup]` 核心配置

- **`markup.goldmark.renderer.unsafe`**：控制是否放行正文里的原生 HTML。
  - `false`（Hugo 默认）：原生 HTML 被忽略并提示 `Raw HTML omitted`，最安全。
  - `true`（本站当前值）：放行 `<sub>`、`<kbd>`、`<img>` 等原生标签。个人可信笔记推荐；开放投稿站点建议改回 `false`，改用 Shortcode 扩展。
- **`markup.goldmark.parser.attribute`**：本站开了 `title = true` 和 `block = true`，所以支持标题后写 `{#custom-id .class}`。
- **`markup.highlight`**：`noClasses = false` 配合 PaperMod 的 CSS 类配色（此时 `style` 参数不再决定颜色）；单块加行号写 ```` ```python {linenos=true} ````。
- **`markup.tableOfContents`**：`startLevel = 2`、`endLevel = 4` 表示 h2–h4 进目录；`ordered = false` 表示目录不带数字序号。PaperMod 内置 `anchored_headings.html` 会自动给正文 h2/h3 标题加上悬停可见的 `#` 锚点链接（想关掉可在 Front Matter 设 `disableAnchoredHeadings: true`）。

### 7.2 为什么公式用 `\(...\)` 和 `$$...$$`，而默认不用 `$...$`

本站 `passthrough` 配置为：

```toml
[markup.goldmark.extensions.passthrough.delimiters]
  inline = [['\(', '\)']]
  block = [['$$', '$$'], ['\[', '\]']]
```

如果你不写公式，只写一句日常技术说明：「每月服务器费 $5，第二个实例 $20，环境变量在 $HOME/.config 里」，一旦开启 `['$', '$']` 定界符，`5，第二个实例 ` 与 `20...` 之间的文本会被当成 LaTeX 数学公式编译！即使写 `\$` 转义在部分 Markdown 位置也容易混淆。因此技术博客默认推荐 `\(...\)` 写行内公式，零歧义。

如果你确定自己几乎不写美元金额，想开启 `$...$`，只需在上面 `inline` 里追加一项 `['$', '$']`：

```toml
  inline = [['\(', '\)'], ['$', '$']]
```

因为 `render-passthrough.html` 使用的是 passthrough 钩子，改定界符后**不需要改模板**就能生效（这点比纯客户端 KaTeX auto-render 方案省心）。

## 8. Shortcode 两种定界符与「展示短代码源码」写法（v0.173 必看）

本节非常重要，因为旧版博客文章对 `{{</* */>}}` 和 `{{%/* */%}}` 的解释在新版已经变了，而且短代码在代码块里也会被 Hugo 解析！

### 8.1 两种定界符的真实行为（v0.173.2 实测）

| 写法 | 官方新名称 | 执行时机 | `.Inner` 是否被 Markdown 渲染 | 输出 HTML 是否受 `unsafe=false` 限制 |
| :--- | :--- | :--- | :--- | :--- |
| `{{</* callout */>}}...{{</* /callout */>}}` | Post-render（后渲染） | 先生成占位符渲染整页 Markdown，最后再执行短代码替换占位符 | 需模板里自行调用 `RenderString` 或 `markdownify`（我们的自定义短代码都已加好） | **不受限制**，短代码 HTML 正常显示 ✅ |
| `{{%/* callout */%}}...{{%/* /callout */%}}` | Pre-render（先渲染） | 先执行短代码把输出拼回 Markdown，再交给 Goldmark 渲染 | 会被 Goldmark 一并渲染 | 若 `unsafe=false` 且短代码直接输出 HTML 到 Markdown 流中，可能被 Goldmark 当作原生 HTML 省略！ |

**结论**：对于返回 HTML 的自定义组件（提示框、徽章、折叠块），请始终使用 `{{</* ... */>}}` 定界符调用（闭合标签对应 `{{</* /名字 */>}}`），这也是 Hugo 官方文档对返回 HTML 的短代码的建议用法。

### 8.2 怎么在文章里「只展示代码、不执行短代码」

在反引号或代码围栏里直接写 `{{</* ... */>}}` 这种不带转义的短代码 **会被 Hugo 当成真短代码执行**（`<div>` 会被塞进 `<code>` 标签里）！

解决办法是使用 Hugo 的**短代码注释转义语法**：在起始定界符的小于号 `<` 后面紧接写 `/*`，在结束定界符的尖括号 `>` 前面紧接写 `*/`。Hugo 看到这种结构就不会执行短代码，而是把中间的内容当纯文本交给 Markdown 渲染（百分号起始的定界符同理处理）。

下面两个代码框并排对照：第一个展示你在 `.md` 源文件里**真正要写的转义源码**，第二个展示它**在网页上呈现出的干净短代码文本**（可安全复制使用）：

`.md` 源文件里这样写（注意里面有 `/*` 和 `*/`）：

```markdown
{{</*/* callout type="tip" title="这是一条示例标题" */*/>}}
这里写正文，支持 **Markdown**。
{{</*/* /callout */*/>}}
```

网页代码块里最终显示成这样（干净的短代码语法）：

```text
{{</* callout type="tip" title="这是一条示例标题" */>}}
这里写正文，支持 **Markdown**。
{{</* /callout */>}}
```

行内代码同理：比如现在显示的 `{{</* badge "推荐" "green" */>}}` 这行代码，在源文件里就是用转义语法包起来的（你可以查看本页 `.md` 源文件对应位置核对）。养成这个习惯后，写任何 Hugo 教程都不会被「代码块里的短代码乱跑」困扰。

## 9. 文章 Front Matter 完整参考

本站文章默认用 **YAML 格式（`---` 包围）**，也支持 **TOML（`+++` 包围）** 和 JSON（`{}`）。一个文件只用一种格式，不同文件之间可以随意混用（参见 [TOML 前置参数演示文](/posts/toml-front-matter-demo/)）。

### 9.1 通用与元信息字段

| 字段 | 类型/示例 | 作用与注意事项 |
| :--- | :--- | :--- |
| `title` | `"配置方法详解"` | 页面主标题（h1）。未写 `slug` 时会影响默认 URL。 |
| `date` | `2026-12-21T10:00:00+08:00` | 发布时间。带时区最稳妥；文章列表默认按 `date` **倒序**排列。 |
| `lastmod` | 日期时间 | 最后修改时间。本站 `[frontmatter] lastmod` 配置为 `":fileModTime"` 优先（文件保存时间）。 |
| `publishDate` | 未来时间 | 到达该时间才发布；未到时间时需加 `-F`（`--buildFuture`）才可见。 |
| `expiryDate` | 日期时间 | 过期时间，到期后默认构建不再输出；`-E` 可强制构建。 |
| `draft` | `true` / `false` | `true` 为草稿，仅在 `-D` 模式下输出。注意 `archetypes` 默认写的是 `draft: true`。 |
| `description` | 字符串 | 显示在**文章详情页标题下方**的副标题，以及 `<meta name="description">`。 |
| `summary` | 字符串 | 显式指定**列表卡片摘要**（优先级最高）。 |
| `<!--more-->` | 正文中的注释标记 | 插在它前面的内容作为 `.Summary`（优先级次于显式 `summary`）。放在第一段纯文字后即可避免摘要截断公式或代码块。 |
| `hideSummary` | `true` / `false` | 设为 `true` 时列表卡片不显示摘要段（`list.html` 检查它，而不是 `description`）。 |

> **易混点**：PaperMod 列表卡片显示的是 **`.Summary`**（`summary` 字段 > `<!--more-->` 前内容 > 自动摘要），而详情页标题下方那行灰字显示的是 **`.Description`**！所以改 `description` 不会改变列表卡片摘要，这是很多人第一次用 PaperMod 会困惑的地方。

### 9.2 外观、分类与行为覆盖字段

| 字段 | 示例 | 作用 |
| :--- | :--- | :--- |
| `tags` | `["Hugo", "配置"]` | 标签列表，链接到 `/tags/...` |
| `categories` | `["配置方法"]` | 分类列表，链接到 `/categories/...` |
| `series` | `["Hugo 实战实验室"]` | 自定义系列分类，配合我们的系列盒自动生成分章阅读目录 |
| `ShowToc` / `TocOpen` | `true` / `false` | 覆盖全局 TOC 开关与展开状态（直接写在 YAML 顶层！） |
| `hideMeta` | `true` / `false` | 隐藏详情页标题下方的 meta 行（日期、时长、作者） |
| `ShowBreadCrumbs` | `true` / `false` | 单篇是否显示面包屑 |
| `ShowReadingTime` / `ShowPostNavLinks` | 布尔值 | 单篇覆盖阅读时间 / 上下篇导航 |
| `disableShare` | `true` | 即使全局开了分享按钮，本篇也不显示 |
| `disableAnchoredHeadings` | `true` | 去掉标题旁的 `#` 悬停锚点链接 |
| `searchHidden` | `true` | 不让本篇出现在搜索索引里（页面本身仍可访问） |
| `robotsNoIndex` | `true` | 让页面输出 `<meta name="robots" content="noindex, nofollow">` |
| `cover` | 字典块 | 子键见 6.3 节 |
| `math` | `true` / `false` | 自定义辅助参数：设 `true` 时无论钩子检测结果如何，`extend_head` 都会加载 KaTeX CSS |
| `url` / `slug` / `aliases` | 字符串 / 列表 | URL 控制（见 5.3 节） |
| `layout` | `"archives"` 或 `"search"` | 指定特殊布局。归档页和搜索页**必须**分别靠这两个 layout 激活对应模板 |

### 9.3 单文件 Front Matter 参数嵌套提醒

注意区分「Hugo 内置识别的键」与「主题自定义 `params` 字典键」：本站用到的 PaperMod 开关（`ShowToc`、`ShowReadingTime`、`cover`、`hideMeta` 等）模板都是直接读 `.Param "ShowToc"` / `.Params.cover`（即页面顶层或 Hugo 参数映射），所以在 Front Matter 顶层平铺写 `ShowToc: true` 即可，不要多包一层 `params:`。

## 10. Archetypes（新文章模板）与 `hugo new` 实测

Hugo 按以下优先级挑选新建文章的骨架模板（已在 v0.173.2 实测）：

1. 命令行显式指定的 `--kind`（或 `-k`）：如 `hugo new content posts/a.md --kind notes` 用 `archetypes/notes.md`。
2. 与目标子目录同名的模板：`hugo new content posts/b.md` 自动命中 **`archetypes/posts.md`**（优先级高于 `default.md`）。
3. `archetypes/default.md` 兜底。

创建命令（在终端运行，路径相对于 `content/`）：

```bash
# 新建普通专栏文章（自动套用 archetypes/posts.md，默认 draft: true）
hugo new content posts/my-first-note.md

# 新建轻量随手记（套用 archetypes/notes.md）
hugo new content posts/quick-tip.md --kind notes

# 预览草稿：-D 参数不可少！新建出来的 draft: true 不加 -D 是看不到的
hugo server -D
```

创建后编辑 `title`、正文，把 `draft: true` 改为 `draft: false`（或删掉该行），正式 `hugo` 构建就会包含它。

## 11. 常用 CLI 命令速查

| 命令 | 用途 |
| :--- | :--- |
| `hugo server` | 启动开发服务器（默认 `http://localhost:1313`），保存文件自动热重载 |
| `hugo server -D --navigateToChanged` | 包含草稿预览，且新建/切换页面时浏览器自动跳转到对应文章 |
| `hugo server -D -F` | 同时预览草稿（D）和未来 `publishDate` 文章（F） |
| `hugo --gc --minify` | 正式生产构建：清理未使用缓存（`--gc`），压缩 HTML/CSS/JS（`--minify`），输出到 `public/` |
| `hugo -d <目录>` | 指定输出目录（测试时不想覆盖 `public/` 时很方便） |
| `hugo config` / `hugo config --format json` | 打印最终合并配置，用来排查「为什么某个键没生效」 |
| `hugo list drafts` / `hugo list future` | 列出当前所有草稿 / 未来发布的文章路径 |
| `hugo env` | 查看 Hugo 版本、是否 extended、内置 KaTeX/WebP 等组件版本 |

> 关于压缩 `--minify`：Hugo v0.173 的 `minify` 在配置里是一个表 `[minify]`（配置 `minifier = "tdewolff"` 等细节），**不要**在 `hugo.toml` 顶层写 `minify = true` 去覆盖这个表结构；直接在命令行加 `--minify` 或在环境变量/命令脚本里加参数最干净。

## 12. 多环境配置拆分（进阶可选）

当你准备把 demo 发布到不同环境（例如本地预览 vs 正式域名）时，可以把单文件拆成目录配置：

```text
config/
├── _default/
│   ├── hugo.toml          # 放所有通用配置
│   ├── params.toml        # 只写 [params] 内容
│   ├── menus.toml         # 只写 [[menu.main]] 内容
│   └── markup.toml        # 只写 [markup] 内容
├── development/
│   └── hugo.toml          # 放开发环境覆盖（如 baseURL = "http://localhost:1313/"）
└── production/
    └── hugo.toml          # 放生产覆盖（如 baseURL = "https://你的真实域名/"）
```

迁移时注意：**使用 `config/` 目录后，要把根目录的旧 `hugo.toml` 删掉或移走**，避免两份配置来源混淆；拆分文件里只写该表内部键（比如 `params.toml` 里直接写 `description = "..."`，不要重复套一层 `[params]`）。本 Demo 为了让你一眼看全所有配置，特意保留在单个 `hugo.toml` 中。

## 13. 配置改了不生效？按这张清单排查

1. **TOML 表位置写错**：是不是把根级键写在了某个 `[table]` 后面？用 `hugo config` 查真实落点。
2. **草稿没开 `-D` / 未来文章没开 `-F`**：新文章 `draft: true` 最常见！文章列表、搜索、标签页里全都看不到它。
3. **`baseURL` 与绝对资源路径**：`public/` 下页面引用的是 `/css/...` 这类根绝对路径，双击 HTML 用 `file://` 打开会丢样式，请用 `hugo server` 或本地 HTTP 服务打开。
4. **`partialCached` 缓存**：如果你修改了被 `partialCached` 包裹的 partial（如 `header.html`、`footer.html`）里依赖页面差异的逻辑，偶尔会出现页面间表现串台；先重启 `hugo server`，并参考 [个性化指南](/posts/personalization-deep-dive/) 里讲到的缓存规避原则。
5. **浏览器缓存**：改 CSS 后按 `Ctrl + F5` 强制刷新（生产构建带指纹哈希的 CSS 不受影响，自定义未指纹内联样式可能受缓存影响）。
