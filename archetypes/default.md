---
# 通用兜底模板：在没有命中「同名 section 模板」且未指定 --kind 时使用
title: "{{ replace .File.ContentBaseName "-" " " }}"
date: {{ .Date.Format "2006-01-02T15:04:05-07:00" }}
lastmod: {{ .Date.Format "2006-01-02T15:04:05-07:00" }}
draft: true
description: ""
tags: []
categories: []
# series: ["我的专栏"]
# cover:
#   image: "cover.png"      # 若放在与文章同目录的 Page Bundle 中，直接写文件名即可被 Hugo 处理
#   alt: "封面图片描述"
#   caption: ""
#   hiddenInList: false
#   hiddenInSingle: false
---

在这里开始写作。

<!--more-->
