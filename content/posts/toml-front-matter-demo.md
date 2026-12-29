+++
title = "TOML 前置参数写法演示（同站混用 YAML 与 TOML）"
slug = "toml-front-matter-demo"
date = "2026-12-26T16:30:00+08:00"
draft = false
description = "演示用 TOML 三加号 +++ 写 Front Matter 的文章，以及 hideMeta = true 隐藏顶部元信息的效果。"
tags = ["TOML", "Front Matter"]
categories = ["随手记"]
ShowToc = false
hideMeta = true

[params_custom_note]
memo = "子表里的自定义键可以按 params_custom_note.memo 读取，但常用 Hugo/主题开关建议平铺写在顶层"
+++

本篇用的是 **TOML 格式前置参数**（以 `+++` 包围），而其他大多数文章用的是 YAML（以 `---` 包围）。Hugo 完全允许它们在同一个 `content/` 目录里并存，甚至同一栏目下并存。

## 两个观察点

1. **看文章标题下方**：因为本页设置了 `hideMeta = true`，标题下面**没有**日期、作者、阅读时长那一行 meta 信息。往下滚动到正文末尾，我们在 `extend_post_content.html` 里注入的分类/系列与汉字数信息条仍然照常显示（说明 `hideMeta` 只管主题自带的顶部 `.post-meta` 区块）。
2. **看列表卡片摘要**：本页既没有写 `summary`，也没有写 `<!--more-->`，所以列表卡片会使用 Hugo 按 `summaryLength = 50` 和 `hasCJKLanguage = true` 生成的自动摘要。

## YAML 与 TOML 怎么选？

- 喜欢写英文双引号少、数组直观、注释随便加 → 用 **YAML `---`**（本站默认模板用的就是 YAML）。
- 想要严格语法（杜绝 YAML 把 `yes`/`no`/`on`/`off` 或日期误判成布尔值/日期对象的老问题） → 用 **TOML `+++`**。

比如 YAML 里写 `title: NO` 有时会被解析器当成布尔值 `false` 的坑，在 TOML 里 `title = "NO"` 就明明白白是字符串。这也是很多人偏爱 TOML 写 Front Matter 的原因。
