---
title: "【未来文章】publishDate 定时发布测试"
slug: "future-release-test"
date: 2026-12-28T13:00:00+08:00
publishDate: 2027-06-01T09:00:00+08:00
draft: false
description: "draft 虽然是 false，但 publishDate 设在 2027-06-01，因此默认构建会把它当作「尚未到发布时间的文章」跳过。"
tags: ["构建测试"]
categories: ["随手记"]
ShowToc: false
---

本页 `draft: false`，但 `publishDate` 设为 `2027-06-01T09:00:00+08:00`（未来时间）。

- 默认运行 `hugo` 或 `hugo server`：页面不会生成，列表与搜索索引中也不可见。
- 加 `-F`（`--buildFuture`）参数，如 `hugo server -F` 或 `hugo -F`：本页会正常出现。
- 查看未来发布清单命令：`hugo list future`。
- 到了 2027-06-01 09:00 之后：无需修改文章，正常 `hugo` 构建就会自动包含它（非常适合节日定时推文）。

如果当前日期已经超过 2027-06-01 你还看到了这段说明，那说明这篇文章的演示日期也该往后调一调啦。
