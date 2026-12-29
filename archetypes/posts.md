---
# 专栏文章模板：对 content/posts/ 下通过 hugo new content posts/xxx.md 新建的自动生效
# 优先级高于 archetypes/default.md（已在本项目 Hugo v0.173.2 实测验证）
title: "{{ replace .File.ContentBaseName "-" " " }}"
date: {{ .Date.Format "2006-01-02T15:04:05-07:00" }}
lastmod: {{ .Date.Format "2006-01-02T15:04:05-07:00" }}
draft: true
summary: ""
description: ""
author: "林小纸（示例署名）"
tags: ["Hugo"]
categories: ["技术笔记"]
# series: ["Hugo 从零到一"]
ShowToc: true
TocOpen: false
ShowReadingTime: true
ShowBreadCrumbs: true
# cover:
#   image: "cover.png"
#   alt: "封面图"
---

{{< callout type="info" title="写作提示（发布前可删除）" >}}
本骨架来自 `archetypes/posts.md`。`draft: true` 表示默认是草稿，运行 `hugo server -D` 可预览，正式发布前请改为 `false` 或删除该行。
{{< /callout >}}

## 背景与问题

## 方案与步骤

## 验证结果

<!--more-->
