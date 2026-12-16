# Tela Studio 一键安装版（Windows）

> 说明：本仓库只是针对 tela 项目的一键启动、自动更新和自动下载模型的脚本打包，
> 不是原版软件。原版请到上游项目下载：界面 https://github.com/panxxpan/Tela-H3-Studio ，
> 引擎 https://github.com/sfumato-ai/tela 。
>
> 📖 新手先看：[新手教程（文生视频 / 图生视频 / 视频换人）](docs/新手教程.md)


拉下来双击就能用，不需要启动 ComfyUI。

## 使用方法

1. 克隆或下载本仓库，解压到任意文件夹（建议全英文路径，如 `Tela-Studio-web`）。
2. 双击 **`一键安装并启动.bat`**。
3. 第一次运行会自动完成：
   - 先自动寻找你已经下载好的 tela 引擎（如 已下载的 tela 引擎文件夹）并直接复用；找不到才按显卡驱动按上游最新版下载引擎（驱动 CUDA 13+ 用 cu134，否则 cu128）；
   - 找本机 Python，找不到就下载便携版 Python 3.12，并安装界面依赖；
   - 自动寻找 ComfyUI 的 `models` 文件夹，找不到会弹框让你选一次（选 ComfyUI 文件夹或 `ComfyUI\models` 都行）。
4. 浏览器自动打开 `http://127.0.0.1:17860/`。以后再用，双击同一个 bat 直接启动。
5. 使用期间保持黑色窗口开启；停止按 Ctrl+C 或关闭窗口。

## 国内镜像下载（准备中）

大陆用户没代理时 GitHub 可能下不动，可用 Gitee 镜像仓：
https://gitee.com/mstzle/Tela-Studio-web （代码、教程同步一份）。
安装包下载（Windows / Linux）：https://gitee.com/mstzle/Tela-Studio-web/releases/tag/v1.1.2
一键脚本更新自动多源切换（GitHub 优先、连不上自动切 Gitee），
引擎 cu134 包切 16 卷（30MiB/卷）放在 Gitee 发行版，脚本自动逐卷下载、合并并校验 SHA256；驱动太旧只能用 cu128 的回落 gh 镜像，建议更新驱动。模型下载已优先走魔搭 ModelScope
（Comfy-Org/MiniMax-H3）国内源，失败再切 HF-Mirror。

## 说明

- **不启动 ComfyUI**：模型只是从 ComfyUI 的 `models` 文件夹只读扫描，不复制、不写硬链接。
- 模型换了位置：双击 `重置模型路径.bat` 重新选择。
- 引擎下载失败时，可手动下载 `tela-windows-x86_64-cu134.zip` 或 `tela-windows-x86_64-cu128.zip`
  （https://github.com/sfumato-ai/tela/releases/tag/v0.5.19 ）放到本文件夹，再双击启动脚本，它会离线解压。
- 仓库里不含模型权重和引擎本体（体积太大）；模型请用已有的 ComfyUI 模型，或在 Tela 的「模型管家」里下载。
- 界面代码来自 panxxpan/Tela-H3-Studio v0.4.12，引擎来自 sfumato-ai/tela v0.5.19；
  本仓库新增的只是一键安装启动脚本，改动记录见 `CHANGES.md`，许可见 `LICENSE`。
- 系统要求：Windows 10/11、NVIDIA 显卡（显存 6GB 起）、驱动支持 CUDA 12.8+。
