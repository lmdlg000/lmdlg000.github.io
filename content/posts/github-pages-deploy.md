---
title: "GitHub Pages 部署配置示例（本地示例，未执行部署）"
slug: "github-pages-deploy"
date: 2026-12-29T20:00:00+08:00
lastmod: 2026-12-29T20:00:00+08:00
draft: false
description: "讲解本项目中 .github/workflows/hugo.yml 与 .nojekyll 的配置写法、GitHub 仓库 Pages 设置步骤、子路径站点 URL 注意事项及常见报错排查（仅本地配置示例，未执行真实部署）。"
summary: "已在本项目生成可直接使用的 GitHub Pages 官方 Actions 工作流示例（.github/workflows/hugo.yml）与 .nojekyll 文件，但全程未执行任何 git 推送或线上部署。本文解释每一行配置以及你将来上线时的操作步骤。"
tags: ["GitHub Pages", "部署", "GitHub Actions"]
categories: ["配置方法"]
ShowToc: true
TocOpen: true
ShowBreadCrumbs: true
---

{{< callout type="warning" title="边界声明：只写了本地配置，没有真的部署" >}}
本页和 `.github/workflows/hugo.yml` 只是放在项目里的**配置示例**。到目前为止，本项目**没有**执行 `git init`、没有创建 GitHub 远程仓库、没有执行 `git push`、没有上传任何文件，也没有调用任何部署服务。只有你以后自己把代码推到 GitHub 仓库并完成仓库设置后，它才会在云端运行。
{{< /callout >}}

<!--more-->

## 1. 本次新增了哪些部署相关文件

| 文件路径 | 作用 | 是否影响本地运行 |
| :--- | :--- | :--- |
| `.github/workflows/hugo.yml` | GitHub Actions 工作流：当代码推送到 GitHub 的 `main` 分支时，自动在 GitHub 的云端服务器安装 Hugo、构建 `public/` 并发布到 Pages | **不影响**。本地 `hugo` / `hugo server` 完全不读取它 |
| `static/.nojekyll` | 空文件，告诉 GitHub Pages 跳过自带的 Jekyll 处理，原样分发静态文件 | 会被复制到 `public/.nojekyll`，无副作用 |
| `.gitignore`（之前已建） | 忽略 `/public/`、`/resources/_gen/`、`.hugo_build.lock` 等构建产物与缓存，只把源文件推上 GitHub | 不影响构建 |

为什么推荐这种方式：你不需要在本地每次手动运行 `hugo` 再把 `public/` 提交到分支里，仓库里只保存干净的 Markdown、配置、模板与本地静态资源（`assets/`、`static/`、`layouts/`、`themes/`），编译工作交给 GitHub Actions 在云端完成。

## 2. 完整的 GitHub Actions 配置（已写入 `.github/workflows/hugo.yml`）

```yaml
name: Deploy Hugo site to Pages

on:
  push:
    branches:
      - main
  workflow_dispatch:

permissions:
  contents: read
  pages: write
  id-token: write

concurrency:
  group: "pages"
  cancel-in-progress: false

defaults:
  run:
    shell: bash

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout repository
        uses: actions/checkout@v4
        with:
          fetch-depth: 0
          # 如果以后主题改为 git submodule，取消下一行注释：
          # submodules: recursive

      - name: Setup GitHub Pages (get base_url)
        id: pages
        uses: actions/configure-pages@v5

      - name: Install Hugo CLI
        uses: peaceiris/actions-hugo@v3
        with:
          hugo-version: '0.173.2'
          extended: false

      - name: Build with Hugo
        env:
          HUGO_ENVIRONMENT: production
          HUGO_ENV: production
        run: |
          hugo \
            --gc \
            --minify \
            --baseURL "${{ steps.pages.outputs.base_url }}/" \
            --destination ./public

      - name: Upload Pages artifact
        uses: actions/upload-pages-artifact@v3
        with:
          path: ./public

  deploy:
    environment:
      name: github-pages
      url: ${{ steps.deployment.outputs.page_url }}
    runs-on: ubuntu-latest
    needs: build
    steps:
      - name: Deploy to GitHub Pages
        id: deployment
        uses: actions/deploy-pages@v4
```

> 上述 `actions/*` 与 `peaceiris/actions-hugo` 版本标签是 Hugo 官方文档 GitHub Pages 指南使用的经典搭配版本；随着时间推移官方可能推出更高大版本号（如 `@v5`/`@v4`），真正上线时可顺手在对应 Action 的 GitHub 仓库 README 核对最新稳定版本标签。

## 3. 关键配置点解释

### 3.1 为什么不用手动改 `baseURL`？

GitHub Pages 有两种常见网址形态：

- **个人/组织主站**（仓库名恰好是 `<用户名>.github.io`）：网址是 `https://<用户名>.github.io/`（根路径）。
- **项目站**（普通仓库名，如 `hugo-demo`）：网址是 `https://<用户名>.github.io/hugo-demo/`（带子路径 `/hugo-demo/`）。

如果 `hugo.toml` 里写死 `baseURL = "https://example.org/"`，推上去后生成的链接和静态资源路径就会指向错误的域名。而配置里这一步：

```bash
hugo --gc --minify --baseURL "${{ steps.pages.outputs.base_url }}/" --destination ./public
```

`actions/configure-pages` 会自动探测你这个仓库实际的 Pages 网址（包括自定义域名），通过 `--baseURL` 在构建命令行里**临时覆盖** `hugo.toml` 中的占位值，并保证末尾有 `/`。所以本地 `hugo.toml` 里保留什么占位 `baseURL` 都不怕，命令行参数优先级更高。

### 3.2 子路径部署下，哪些链接会自动适配、哪些要当心？

项目里已经做过适配的地方（即使部署到 `/hugo-demo/` 子路径也能正常打开）：

- **顶部导航菜单**（`[[menu.main]]` 里的 `/posts/`、`/tags/` 等）：PaperMod 模板用 `absLangURL` 生成链接，会自动带上子路径前缀 `/hugo-demo/`。
- **KaTeX CSS、Mermaid JS 与社交图标链接**：模板里分别用了 `relURL` / `absURL`（包括我们覆盖的 `social_icons.html`），会自动带上 `/hugo-demo/` 前缀。
- **封面图 `src` / `srcset`**：前面魔改 `cover.html` 时已改用 `.RelPermalink`，同样自动带前缀。
- **首页欢迎卡链接与 Profile 按钮链接**：本次把 `homeInfoParams.Content` 和 `profileMode.buttons` 里的链接改成了**不带前导斜杠**的相对写法（如 `posts/feature-tests/`），已用模拟子路径 `https://demo-user.github.io/hugo-demo/` 做过本地构建实测：首页欢迎卡链接生成的 `href` 为 `/hugo-demo/posts/feature-tests/`，在子路径下不会丢前缀。

需要你自己留意的地方：**以后在 Markdown 正文里手写的站内链接**。

- 不推荐（子路径站点会丢 `/hugo-demo/` 前缀跳到根域名 404）：`[看文章](/posts/feature-tests/)`
- 推荐写法一（用 `relref` 自动解析当前文章真实 URL，始终带正确前缀）：

  ```markdown
  [看文章]({{</* relref "feature-tests.md" */>}})
  ```

  （上面代码框显示的就是可直接复制的干净短代码；它指向 `content/` 下对应的 `.md` 文件名。）
- 推荐写法二（普通相对路径）：如果两篇文章在同一个 `content/posts/` 目录下，直接写 `[看文章](feature-tests.md)` 或 `[看文章](../posts/feature-tests/)`——Goldmark 会自动把 `.md` 目标解析为对应页面 URL（Hugo 对内容文件链接的支持）并处理子路径。

### 3.3 为什么 `extended: false` 和指定 `hugo-version`？

- 本项目 PaperMod 使用纯 CSS 变量和 `assets/css/extended/*.css` 拼接，**没有 SCSS 编译**，所以不需要 Hugo Extended（也不必在 Actions 里装 Dart Sass）。
- 固定 `hugo-version: '0.173.2'` 与本地测试版本一致，避免 GitHub Ubuntu Runner 默认仓库里的旧版 Hugo 低于 PaperMod 要求的 `0.158.0` 而报错（例如不支持 `_partials` 目录或新版 `transform.ToMath`）。

### 3.4 `permissions` 与 `concurrency` 是干什么的？

- `permissions` 中声明 `pages: write` 和 `id-token: write`：让 `actions/deploy-pages` 能通过 GitHub 官方的 OIDC 可信部署协议直接发布产物，**不需要你去生成 Personal Access Token 密码**。
- `concurrency`：如果你一分钟内连续推了 3 次代码，`group: "pages"` 让它们排队处理，避免两个部署同时覆盖同一个 Pages 环境。

## 4. 将来真正上线时的完整操作步骤（仅说明，请自行执行）

当你确定要发布时，按下面顺序操作即可。

### 第一步：在本地初始化 Git 并推送到 GitHub

先在 GitHub 网页上新建一个**空仓库**（例如名叫 `hugo-demo`，先不要勾选自动创建 README）。然后在项目根目录打开终端执行（以下命令仅为示例，本次搭建未执行）：

```bash
git init
git add .
git commit -m "Initial Hugo site with PaperMod"
git branch -M main
git remote add origin https://github.com/<你的用户名>/hugo-demo.git
git push -u origin main
```

### 第二步：在 GitHub 网页开启 Pages（关键一步）

1. 打开你刚推送的 GitHub 仓库页面，点击顶部的 **Settings**。
2. 在左侧菜单中找到 **Pages**（在 "Code and automation" 分组下）。
3. 找到 **Build and deployment** 区域里的 **Source** 下拉框，选择 **`GitHub Actions`**（**不要**选 `Deploy from a branch`）。
4. 保存设置（选 GitHub Actions 后一般自动生效）。

### 第三步：检查 Actions 运行与访问网址

1. 切到仓库顶部的 **Actions** 标签页，找到工作流 **`Deploy Hugo site to Pages`**。
2. 如果推送时 Pages 还没设置好导致第一次失败，点进工作流右侧的 **`Re-run jobs`** / **`Run workflow`** 重新跑一次即可。
3. 两个 Job（先 `build` 后 `deploy`）都变绿勾后，点击 `deploy` 完成页上的网址，或访问 `https://<你的用户名>.github.io/hugo-demo/`，就能看到和本地 `http://localhost:1313` 一样的站点了。

### （可选）绑定自定义域名

如果你有自己的域名（例如 `blog.example.com`）：

1. 新建文件 `static/CNAME`（无扩展名，纯文本），第一行只写你的域名 `blog.example.com`（保存后 Hugo 会自动复制为 `public/CNAME`）。
2. 在你的域名 DNS 服务商处添加一条 `CNAME` 记录：主机记录 `blog`（或按你子域名前缀），记录值填 `<你的用户名>.github.io`。
3. 等 GitHub Pages 设置页识别到自定义域名后，勾选 **Enforce HTTPS** 开启免费 HTTPS 证书。

## 5. 常见问题与报错排查

| 现象 / 报错信息 | 原因 | 解决办法 |
| :--- | :--- | :--- |
| Actions `deploy` 步骤报 `403` 或 `Failed to create deployment` | Pages Source 没选 `GitHub Actions`；或仓库为私有而当前 GitHub 账户套餐不支持私有仓库 Pages（以 GitHub 官方套餐规则为准） | 确认 Settings → Pages → Source 选了 GitHub Actions；免费账户可将仓库设为 Public |
| 网页能打开但全裸奔没样式、图片全裂 | 子路径 `baseURL` 配错（少了结尾 `/` 或写死了别的域名） | 确认使用 workflow 里的 `--baseURL "${{ steps.pages.outputs.base_url }}/"`，重新触发 Actions |
| 构建报找不到主题或 `themes/PaperMod` 为空目录 | 你后来把主题改成了 `git submodule`，但 Actions 检出代码时默认不拉子模块 | 在 `hugo.yml` 的 `actions/checkout` 下加 `submodules: recursive`（见第 2 节注释） |
| 构建报 Hugo 版本过低或模板函数不存在 | 用了系统自带旧版 Hugo（PaperMod 要求 >= 0.158.0） | 确认 `peaceiris/actions-hugo` 步骤里 `hugo-version` 为 `'0.173.2'` |
| 文章链接点过去 404，但首页菜单正常 | Markdown 正文手写了 `/posts/...` 这种以 `/` 开头的绝对路径链接，子路径 `/hugo-demo/` 被丢掉 | 改用 `{{</* relref "文件名.md" */>}}` 或相对路径链接（见 3.2 节） |
| 数学公式没样式 / Mermaid 图没渲染 | 极少见，通常是 `baseURL` 子路径拼接问题（`relURL` 对多斜杠敏感） | 检查 `--baseURL` 末尾是否恰好一个 `/`；检查 `static/` 下本地脚本和 CSS 是否都被 git 跟踪推了上去 |

## 6. 不上 GitHub Pages 的本地预览方式

如果你只是想在家里另一台设备（如手机、平板）看同一个局域网里的效果，也可以不用任何 Pages：

```bash
hugo server -D --bind 0.0.0.0 --port 1313
```

然后在同一 Wi-Fi 下的其他设备访问 `http://<你电脑的局域网IP>:1313`（Windows 防火墙第一次提示时需允许访问）。这种方式只在你电脑开机且终端运行时有效，不会把网站公开到互联网上。
