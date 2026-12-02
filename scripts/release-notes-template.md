<!--
发布说明模板：复制本文件内容，填写后通过 -Note 传给 scripts/release.ps1。
示例：
  .\scripts\release.ps1 -Version 1.0.1 -SkipBuild -Note (Get-Content scripts\release-notes-template.md -Raw)
发布说明会写入 git tag 信息和 GitHub/Gitee Release 正文。
-->

## 亮点

- 一句话概括本次最重要的变化

## 新增

-

## 修复

-

## 优化

-

## 升级说明

- 解压后覆盖旧版本目录即可，无需额外配置。
- 最低系统要求：Windows 10 及以上。

## 校验信息

- 安装包：`wallpaper_tools-windows-<version>.zip`
- SHA256：`<发布脚本输出的 sha256>`