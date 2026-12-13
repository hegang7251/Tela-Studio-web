# 关于本安装包 / Attribution

> 说明：本仓库只是针对 tela 项目的一键启动、自动更新和自动下载模型的脚本打包，
> 不是原版软件。原版请到上游项目下载：界面 https://github.com/panxxpan/Tela-H3-Studio ，
> 引擎 https://github.com/sfumato-ai/tela 。


本仓库是为上游开源项目制作的**非官方社区一键安装包**，目的是让用户双击即可安装启动，本身不主张上游项目的任何权利。

This repository is an **unofficial community one-click packaging** created for the upstream open-source projects below. It claims no rights over the upstream projects.

## 上游项目 / Upstream projects

- **Tela-H3-Studio**（界面 UI）：https://github.com/panxxpan/Tela-H3-Studio
- **tela**（推理引擎 engine）：https://github.com/sfumato-ai/tela

## 说明 / Notes

- 本包不包含 tela 引擎二进制和模型文件；首次运行时脚本会从上游 GitHub Releases 自动下载最新版引擎，模型由用户自行下载或复用本地 ComfyUI 模型目录。
- This package contains no tela engine binary and no model files. On first run the launcher downloads the latest engine from the upstream GitHub Releases; models are downloaded by the user or reused from a local ComfyUI models folder.
- 上游项目的许可证与使用条款以其仓库为准（tela 为 BUSL-1.1，商用请查阅上游 LICENSE）。
- Upstream licenses and terms apply as published in their repositories (tela is BUSL-1.1; check the upstream LICENSE for commercial use).
- 本包的改动（模型全目录扫描、按项目过滤与硬件推荐、舞台模型栏、自动更新、编码兼容修复等）记录在 CHANGES.md。
- Packaging changes are listed in CHANGES.md.
