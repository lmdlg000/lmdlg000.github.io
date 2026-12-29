---
title: "【草稿】构建开关 -D 测试专用文章"
slug: "draft-preview"
date: 2026-12-28T12:00:00+08:00
draft: true
description: "draft = true 的测试草稿：普通 hugo 构建不包含它，加 -D 或 hugo server -D 才能看到。"
tags: ["构建测试"]
categories: ["随手记"]
ShowToc: false
---

你现在能看到这篇文章，说明你启动预览时加了 `-D`（`--buildDrafts`）参数，或者用 `hugo -D` 构建了草稿。

## 怎么验证它在正式构建中不存在？

在项目根目录依次运行：

```bash
# 1. 正式生产构建（不加 -D），输出到默认 public/
hugo --gc --minify

# 2. 列出当前站点所有的草稿（不构建）
hugo list drafts
```

- 第 1 步生成的 `public/posts/` 目录里**不会有** `draft-preview/` 文件夹，`public/index.json` 搜索索引里也不会有本标题。
- 第 2 步 `hugo list drafts` 会把本文件路径列出来，方便你在发布前检查有没有忘记把草稿 `draft` 改成 `false`。
- 在预览状态下查看本页标题：PaperMod 会在文章大标题右侧多画一枚**草稿小图标**（`single.html` 中检查 `.Draft` 显示 SVG 铅笔图标）。
