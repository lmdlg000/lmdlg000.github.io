---
title: "站点更新流水账（演示 searchHidden 搜索排除实验）"
slug: "internal-changelog"
date: 2026-12-27T18:00:00+08:00
draft: false
description: "本篇开启了 searchHidden: true：页面本身在文章列表里看得到，但不会被写进站内全文搜索的 index.json。"
tags: ["日志", "搜索测试"]
categories: ["随手记"]
ShowToc: false
searchHidden: true
---

这是一个用来演示 `searchHidden` 的小页面，顺便记录本 Demo 的搭建流水账（日期与内容均为演示记录）。

本篇正文里藏了一句独一无二的对照暗号：**KCX99-ONLY-META**。

## 10 秒自测搜索排除功能

1. 打开顶部菜单的「[搜索](/search/)」。
2. 输入 `KCX99` 或完整暗号 `KCX99-ONLY-META`：因为本篇设置了 `searchHidden: true`，搜索结果应该是 **0 条**（提示未找到相关内容）。
3. 再换一个输入 `HUGO-TEST-OK`：应该能搜到 [功能特性可用性测试](/posts/feature-tests/) 等多篇文章（因为它们的 `searchHidden` 没有开启，且正文含有这个词）。

## 原理

PaperMod 自带的 `layouts/index.json` 第 19 行有明确判断：

```go-html-template
{{- if and (not .Params.searchHidden) (ne .Layout `archives`) (ne .Layout `search`) }}
```

`searchHidden: true` 只是让本页不被写入 `/index.json` 搜索索引文件；页面本身依然正常生成 HTML、依然出现在 `/posts/` 列表、依然拥有标签与分类链接。它**不是访问权限控制**（懂技术的人直接访问 URL 或翻看列表照样能读到），千万别把它当成密码保护功能用！
