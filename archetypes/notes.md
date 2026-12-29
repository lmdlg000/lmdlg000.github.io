---
# 轻量随手记模板：使用命令 hugo new content posts/my-note.md --kind notes 调用
title: "{{ replace .File.ContentBaseName "-" " " }}"
date: {{ .Date.Format "2006-01-02T15:04:05-07:00" }}
draft: true
summary: ""
tags: ["随手记"]
categories: ["片段"]
ShowToc: false
TocOpen: false
ShowBreadCrumbs: false
hideMeta: false
---

> 记录灵感：三五行写清楚一个问题、一个结论或一段配置。

{{< collapse summary="点击展开备注 / 参考链接" >}}
- 备注 1
{{< /collapse >}}
