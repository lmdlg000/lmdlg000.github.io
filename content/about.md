---
title: "关于这个实验站"
slug: "about"
date: 2026-12-28T09:00:00+08:00
draft: false
description: "本站的定位、内容声明、目录导览与如何把它改造成你自己的网站。"
ShowToc: true
TocOpen: false
ShowBreadCrumbs: true
---

这是一个基于 **Hugo v0.173.2 + PaperMod** 搭建的可编辑静态网站 Demo（主题为应用主题，色板为内置 `warm-paper` 暖纸橙）。它唯一服务的对象就是当前这一个项目目录，你可以放心地在它基础上随意修改。

{{< callout type="note" title="占位数据与内容声明" >}}
本站所有文章、作者署名（如「林小纸」）、邮箱（`demo@example.com`）、外部链接（如示例 GitHub 地址）、时间线与路线图，均为**演示占位内容**，不代表任何真实机构、公司或个人。`baseURL` 当前为占位域名 `https://example.org/`，正式发布前请替换为你自己的域名。本项目未接入任何统计追踪代码、外部字体、外部图床或第三方评论服务。
{{< /callout >}}

## 推荐阅读顺序

1. **先验功能**：[功能特性可用性测试](/posts/feature-tests/) —— 快速确认 Markdown、高亮、公式、图表、短代码、搜索都能正常工作。
2. **再查配置**：[配置方法详解](/posts/configuration-guide/) —— 搞懂 `hugo.toml` 与 Front Matter 每一项为什么这样写，特别是 Hugo v0.173 新旧配置差异。
3. **动手魔改**：[高度个性化设置指南](/posts/personalization-deep-dive/) —— 照抄三套 CSS 变量配方、写自己的 Shortcode、理解 extend 钩子与模板覆盖。

## 最常改的五个地方

| 你想改什么 | 打开哪个文件 |
| :--- | :--- |
| 网站名字、顶部菜单、页脚文字 | 根目录 `hugo.toml`（`title`、`[[menu.main]]`、`[params.footer]`） |
| 首页欢迎卡或名片首页 | `hugo.toml` 中 `[params.homeInfoParams]` 与 `[params.profileMode]` |
| 主色、卡片圆角、正文最大宽度 | `hugo.toml` 中 `[params.personal.cssVars]` 或 `assets/css/extended/10-warm-paper-theme.css` |
| 添加一篇新文章 | 运行 `hugo new content posts/my-post.md`（默认是草稿，记得改 `draft: false`） |
| 自定义提示框/徽章样式 | `assets/css/extended/20-components.css` 与 `layouts/_shortcodes/` |

## 本地预览与构建

在项目根目录（有 `hugo.toml` 的这一层）打开终端运行：

```bash
# 开发预览（包含草稿，保存自动刷新浏览器）
hugo server -D

# 正式构建到 public/ 目录（压缩 HTML/CSS/JS，不含草稿与未来文章）
hugo --gc --minify
```

然后用浏览器访问终端里显示的地址（默认 `http://localhost:1313`）。注意：**不要直接双击 `public/index.html`**（`file://` 协议下 `/assets/...` 绝对路径会失效，PaperMod 的搜索脚本也不能在 `file://` 下正常 fetch JSON 索引）。

## 页面跳转或布局有问题时

- 找不到 `/archives/` 或 `/search/`？检查对应 Markdown 文件里的 `layout` 字段是否还在（`archives.md` 对应 `layout: "archives"`，`search.md` 对应 `layout: "search"`）。
- 想看 404 长什么样？随便访问一个不存在的地址如 `http://localhost:1313/not-exist-test/`（`hugo server` 会显示我们自定义的 `layouts/404.html`）。
