---
title: "Front Matter 速查卡：摘要、目录与封面的组合实验"
slug: "front-matter-cheatsheet"
date: 2026-12-26T09:00:00+08:00
draft: false
summary: "这是一段在 Front Matter 中用 summary 字段显式指定的摘要。它优先于正文前 50 词自动截取，你应该能在首页和 /posts/ 列表卡片上直接看到这段文字。"
description: "本篇专门演示 summary 覆盖自动摘要、cover.hiddenInList 让封面只在详情页出现、ShowToc 关闭目录三件事。"
tags: ["Front Matter", "速查"]
categories: ["配置方法"]
ShowToc: false
ShowBreadCrumbs: true
cover:
  image: "cover-config.png"
  alt: "Front Matter 速查封面"
  hiddenInList: true
---

欢迎来到 Front Matter 微实验页。本篇故意设置了三个与全局默认或常用习惯不同的参数，你可以对照检查它们是否真的生效。

<!--more-->

## 实验 1：列表卡片封面隐藏，详情页封面显示

本页 Front Matter 写了：

```yaml
cover:
  image: "cover-config.png"
  hiddenInList: true
```

现在去 [文章列表页](/posts/) 找到本卡片，它的卡片上**不应该出现封面大图**；而你现在在详情页，上方**应该能看到封面图**。把 `hiddenInList` 改为 `false`（或删除该行）后保存，`hugo server` 会立即在列表卡片里补出封面图。

## 实验 2：summary 字段胜过一切自动摘要

本页显式写了 `summary`，而且我在正文开头这里故意写了一段很长的文字，用来验证列表卡片**不会**把这一段文字截断显示出来：

> 注意看上面详情页顶部的 `description`（副标题灰字）与列表卡片摘要的差别：列表卡片显示的是 `summary` 里那句「这是一段在 Front Matter 中用 summary 字段显式指定的摘要……」，而不是这里这段正文。

## 实验 3：ShowToc 关闭与目录收起

因为本页 `ShowToc: false`，页面上不会出现 TOC 目录框；而 `ShowToc: true` 的文章（如《配置方法详解》）会出现目录框。

## 一句话速记

| 你想达到的效果 | 只需改哪个键 |
| :--- | :--- |
| 列表卡片摘要自己写 | `summary: "..."` 或正文插 `<!--more-->` |
| 详情页标题下多一行说明 | `description: "..."` |
| 单篇开目录且默认展开 | `ShowToc: true` 加 `TocOpen: true` |
| 隐藏顶部日期/阅读时间等元信息 | `hideMeta: true` |
| 不想让这篇被搜到 | `searchHidden: true`（示例见[更新流水账](/posts/internal-changelog/)） |
