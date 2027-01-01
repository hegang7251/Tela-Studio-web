## UI 2027-01-01.43
- 文档工坊原型：MinerU 可选组件入口、本地已有优先/自动/手动、只 basic CPU。

## UI 2026-12-31.42
- 目录只建 Tela 自己 models（含 llm），不写 ComfyUI；本地已有选项优先于下载。

## UI 2026-12-31.41
- 启动无 llama.cpp 引擎弹窗下载；大白话写词前检查 GGUF 按硬件推荐（启动弹窗含推荐）。

## UI 2026-12-31.40
- 启动检测 models/llm 无 GGUF 时弹窗选拉取大模型（自动/手动国内源）或跳过。

## UI 2026-12-31.39
- 启动自动补齐模型子文件夹（含 llm），已有配置也建。

## UI 2026-12-31.38
- 模型管家显示查找目录顺序与下载来源（魔搭/HF/HF-Mirror）。

## UI 2026-12-31.37
- 无 ComfyUI 自动建 models 子文件夹补 llm。

## UI 2026-12-31.36
- 浅色弹窗白框修复（主题变量+淡入）；本地 GGUF 大模型 models/llm 检查与按显存推荐、HF/ModelScope 官方来源。

## UI 2026-12-30.35
- 定妆照新增手动拼接：上传 8 张角度图拼两行四列定妆表，失败报错不保存。

## UI 2026-12-30.34
- 默认新手模式（下拉新手在前、无记录时默认新手）。
- 新手模式每模块新增正向提示词、反向提示词、生成要求三框，拼进提示词提交。

- 2026-12-29.33 三项：启动界面清爽（结果区/最近作品清空，文件不删）；图片放大锐化增强开关（默认开，超分后自动锐化）；超分面板一键下载补全模型（含 SeedVR2 VAE，手动/自动弹窗）；全界面凡提示缺少模型/VAE/配套处自动附一键下载补全按钮。
- 2026-12-29.32 输出目录直达：打开输出目录按任务直达子文件夹（图片 images/视频 videos/换人 swaps/超分 upscales/定妆照 characters），打开时提示已自动保存路径；结果区下载按钮改「另存一份」，生成文件本已自动保存不再默认落 C 盘。
- 2026-12-29.31 图片工坊复查修复：专业视图超分面板补三子页签（此前切到图片放大/视频超分后无入口切回定妆照）；拖拽文件也按图片放大/视频超分分别拦截错类型；三子页签统一全宽布局+面板同宽同最小高度+滚动条预留，切换不再跳动变大小。
- 2026-12-29.30 图片工坊：参考库/定妆照/高清超分三页签合并为「图片工坊」（定妆照/图片放大/视频超分三子页签，参考库本地图保留不删）；液态玻璃顶栏+弹簧过渡动效；表头「打赏支持」支付宝自愿打赏弹窗（功能全免费）；RelayVSR 超分四文件魔搭源 mstzle/Tela-RelayVSR-x2 国内优先下载。
- 2026-12-28.29 修复大模型 API 配置保存后消失：设置保存空表单不再清空已保存的接口地址/模型名（后端+前端双重保护），添加/切换模型后同步界面状态防旧数据覆盖；启动脚本配置无变化不再整文件重写；配置损坏时保留原件为 .corrupt-时间戳 不再静默覆盖；状态接口不再下发明文 Key。
# Changes / 改动记录

- 2026-12-27 删除仍失效修复（UI 2026-12-27.28）：.mask 需 .open 类才显示，此前只移除 hidden 弹窗仍不可见；改 add/remove open。

- 2026-12-27 删除失效修复（UI 2026-12-27.27）：自定义弹窗误用 .modal 卡片类当遮罩层、落在页面底部看不见点不到；改 .mask 遮罩+内层 .modal，按钮可点。

- 2026-12-27 删除弹窗统一（UI 2026-12-27.26）：最近生图/作品库删除改自定义两选弹窗（确定删文件+UI / 只删除 UI 显示），不再原生 confirm；只删 UI 本次会话隐藏不刷回。

- 2026-12-27 删除弹窗改（UI 2026-12-27.25）：按钮「确定（删文件+UI）」/「只删除 UI 显示（文件保留）」，两选都移除界面；修复轮询重渲染把已删图刷回。

- 2026-12-27 重置警告：重置模型路径执行前红色警告+输入 RESET 确认才执行，回车取消不改任何配置，模型文件不删。

- 2026-12-27 图标/启动整改：桌面「Tela Studio」文件夹内各快捷方式对应真实功能（一键安装并启动=更新菜单+启动；一键启动/启动创作中台=/noupdate 直接启动不更新；重置模型路径=只重置），清理桌面散落快捷方式。

- 2026-12-27 图标整改：桌面只保留一个光鸟快捷方式「Tela Studio」指向一键安装并启动，自动清理各 bat 多余快捷方式，程序目录不堆。

- 2026-12-27 参考库真机空白修复（UI 2026-12-27.24）：根因新手布局左栏仅 380-460px、右侧舞台空白，预览被挤出；参考库/定妆照改全宽并隐藏舞台，左列表右预览正常显示。

- 2026-12-27 参考库布局整改（UI 2026-12-27.23）：左侧分类列表+右侧三件套组合大图预览（姿势/服装/发型并排、未选虚线占位、组合文案），分类胶囊切换，空白利用起来。

- 2026-12-27 Mac 风格层（UI 2026-12-27.22）：SF/PingFang 字体感排版、顶栏毛玻璃、弹窗红黄绿窗口圆点、大圆角柔和阴影、胶囊控件，叠加深色暖金主题全界面。

- 2026-12-27 全界面深色优化（UI 2026-12-27.21）：弹窗/设置/帮助/模型管家/更新/任务抽屉统一深色毛玻璃金边，按钮胶囊金色 hover，徽标暖金，滚动条金色，覆盖文生/图生/换人/编辑/生图/超分/定妆照/参考库。

- 2026-12-27 深色高级感主题（UI 2026-12-27.20，借鉴专业创作台布局美感不抄素材）：深色底+暖金点缀、毛玻璃卡片、任务导航胶囊金色选中、输入框深色金边聚焦、底部批次结果横滑卡片；参考库同步深色。

- 2026-12-27 参考库界面重做（UI 2026-12-27.19）：macOS 风格三入口（姿势/服装/发型毛玻璃大卡），点击进分类列表，圆角大留白柔和渐变 hover 动效；卡片换自生成真人感照片（36 张内嵌随包离线可显），不再程序绘制人偶。

- 2026-12-27 参考卡整改（UI 2026-12-27.18）：火柴人方块换唯美人偶示意卡（渐变背景、圆润人偶、服装款式、发型轮廓），本地接口生成离线可显；每个 .bat 生成带光鸟图标的桌面+目录快捷方式（BAT 本体不能换图标）。

- 2026-12-27 参考卡破图修复（UI 2026-12-27.17）：根因旧 reference-library 索引残留种子指向 Gitee 直链，合并逻辑只补缺失不更新已有种子。现加载时自动迁移坏种子到本地生成接口，前端图片加载失败自动回落本地接口。

- 2026-12-27 图标/参考图显示修复（UI 2026-12-27.16）：根因二进制文件只在 Gitee、GitHub git pull 拉不到。表头图标改内嵌图片；启动脚本缺 ico 时自动从 Gitee 下载再建桌面快捷方式；参考卡改本地接口生成缩略图离线可显示。生成图自动存输出目录，结果删除弹窗选是否同时删文件；重开界面结果区清空不铺历史。

- 2026-12-27 光鸟图标定稿：多尺寸 tela-icon.ico（16–256）入仓库，一键启动自动生成桌面快捷方式「Tela Studio」并应用图标（BAT 本身不能换图标），表头同步光鸟图标。

- 2026-12-27 更新菜单顺序调整：1 只更新 UI（默认推荐，直接回车即选）2 全部更新 3 只更新引擎（标注实测）4 都不更新；30 秒超时/非交互默认只更新 UI。界面检查更新弹窗顺序同步。

- 2026-12-27 参考库补资料（UI 2026-12-27.15）：姿势/服装/发型各 12 张共 36 张自生成参考卡（程序绘制人偶/服装/发型示意，无版权问题），带标签与提示词，缩略图走 Gitee 直链；已有参考库自动补齐缺失种子。未抓 ai-pose-gallery 版权图。

- 2026-12-27 参考库 1+3（UI 2026-12-27.14）：新增「参考库」页签，姿势/服装/发型三类本地库（reference-library/ 存图+标签索引），种子文字参考，拖拽导入打标签，点选高亮；角色联动三件套（定妆锁脸+姿势作图生首帧+服装发型拼提示词）新手不写词。数据来源审核：ai-pose-gallery 图源为日本作者ギア、服装含たきAI CharaDB，MIT 只覆盖代码、图片版权归原作者不可打包商用，人像 CC0 可用；与付费软件墨见无公开证据同数据包，疑似同为「参考图库+合成」套路。参考库不批量抓站内图，只用 CC0/自生成/用户自有图。

- 2026-12-27 发动机调教+生图多张（UI 2026-12-27.13）：生图可选 1/2/4/8 张一次排队批量出（种子逐张递增可复现），结果网格展示逐张保存/选作参考图；快速出图/均衡/高质量三档一键预设（12GB 高质量自动降档防爆），12GB 首次默认快速小档；模型常驻状态显示与释放按钮（批量/定妆逐格共用同一队列不重复冷启动，引擎为单次进程、真常驻需引擎服务模式，界面如实标注）；生成前显存腾挪提示卸载本地大模型。

- 2026-12-27 模型下载三项修复（UI 2026-12-27.12）：手动清单复制改干净格式一行一文件（文件名+存放目录+地址，制表符分隔，无说明），复制全部与逐行复制分开；每文件并排魔搭/HF-Mirror/HF 官方三地址复制按钮（标国内优先），无魔搭源明确标无源不给假地址；下载与生成并行——下载走独立通道不占系统任务锁、不阻塞渲染队列，生成视频/图片时模型管家照样下载，表头显示后台下载进度小条；下载经临时目录校验后落盘，不覆盖正在使用的模型文件。

- 2026-12-27 定妆照改逐角度生成（UI 2026-12-27.11）：单图八格模型会照抄原图自拍俯角、六格同角度；现同一参考图逐格生成 8 个角度单图（正面/左45°/右45°/左侧面/右侧面/微笑/严肃/全身站姿，头部水平平视、统一纯色上衣、白底均匀光，负面词 same angle/duplicate pose/selfie angle/looking down），界面显示第几格/共8格，后台拼两行四列表格图保存；保存角色与选角色带入不变。生成比单图慢，角度可控。

- 2026-12-27 修复定妆照无上传入口（UI 2026-12-27.10）：定妆照面板只在新手视图，用户保存的是专业视图时整页看不到上传区；现点定妆照页签强制显示面板，切回其他模块恢复原视图。上传区改顶部醒目虚线框：点击选择或拖拽照片（JPG/PNG/WebP 等），上传后框内预览，再点生成定妆照。

- 2026-12-27 帮助中心（UI 2026-12-27.9）：表头「帮助」打开参考手册（简体中文图文，含工具条/定妆照/模型管家界面截图），写清新手/专家每模块、画布工具条、AI 大白话写词、定妆照四步与选角色、ComfyUI 导入登记/拉取、补齐与所有下载手动/自动弹窗、未下完横幅、分辨率时长建议、一键启动目录判断、更新四选一与配置备份、表头署名版本；含「检查更新」按钮触发更新弹窗。新手模板对照：文生/图生/换人/生图各一填好示例，一键填入照着改，覆盖已有内容前先确认。

- 2026-12-27 更新四选一+配置备份（UI 2026-12-27.8）：启动询问 1 全部更新（UI+引擎）/2 只更新 UI（默认推荐）/3 只更新引擎（标注已实测版）/4 都不更新，30 秒超时默认只更新 UI，新安装没引擎自动下最新；表头加「检查更新」按钮打开更新弹窗四选一保存下次启动方式。更新前自动备份配置到 backup/日期/（studio_config.json、启动器配置、角色库索引），更新后自检丢失/损坏自动恢复并提示；UI 更新不碰 bin/配置/输出/角色库/模型目录，引擎备份失败恢复保留。取消原版更新覆盖定制的警告弹窗与慎用文案；一键启动其余流程不变。

- 2026-12-27 一键安装并启动判断 ComfyUI 模型目录：未配置/旧绝对路径失效（拷贝目录）时先自动探测常见 ComfyUI 位置，探测到提示确认 Y 使用/N 组建自己的 models/粘贴其他路径；没探测到提示粘贴 ComfyUI models 路径或选否；选否/不输入/30 秒超时/非交互默认在 Tela 程序目录组建自己的 models（含 diffusion_models/text_encoders/vae/loras/upscale_models/refmods），不卡启动。输入路径校验并补子目录后写配置，之后不再问，模型管家顶部可改；引擎 Y/N 更新规则不变。

- 2026-12-27 表头署名行（UI 2026-12-27.7）：作者：假正经 × 假小二 · UI 版本 · 引擎本地实际版本（未装显示未安装）· Gitee 项目链接（新窗口）；保留上游署名小字「基于 panxxpan/Tela-H3-Studio 定制」附链接。

- 2026-12-27 新增「定妆照」模块（极简新手版，UI 2026-12-27.6）：上传人物照片→点生成定妆照→八角度白底定妆表→起名保存角色，全程不显示提示词（内置锁脸模板后台拼：不美颜不年轻化不换脸、多角度一致、白底均匀光；高级折叠区可看/改模板）。走现有生图管线与模型选择，分辨率按硬件建议。角色库保存名字+定妆图+原图+种子（characters/ 目录），可重命名/删除；文生/图生/换人/生图在画布工具条「选角色」自动带入定妆图作参考并锁定种子。界面提醒只用本人/已授权照片或原创虚拟人物；模型未齐时引导模型管家弹窗手动/自动下载。

- 2026-12-27 所有模型下载入口统一弹窗选手动/自动（UI 2026-12-27.5）：一键下载所选组合、单独下载、补齐配套、继续下载未完成，点击先弹窗——自动（魔搭→HF-Mirror→HuggingFace，断点续传、进度报错可见）/手动（逐文件 HF 官方默认+魔搭/HF-Mirror 国内优先地址、完整存放目录可复制、文件名不能改、一键复制全部清单方便代下）；记住上次选择高亮但每次弹窗确认；已在下载任务不受影响。新增 /api/download/plan 清单接口。

- 2026-12-27 三项补齐（UI 2026-12-27.4）：①新手/专家下拉+大白话输入+模型下拉+AI 写词移到画布（舞台）上方工具条，左当前模块名，提示词区只留输入框，主界面全局新手/专业按钮隐藏，每模块独立记忆/框随任务/看图只列视觉模型不变；②未下载完成提醒：打开/进模型管家检测 _studio_dl_tmp 残留，顶部横幅「有 N 个模型未下载完成（已下约 X/Y GB）」继续下载（断点续传，换源重下提示）/忽略，不自动下载；③界面版本号显示在顶栏（UI 2026-12-27.4），ComfyUI 扫描结果带诊断行（版本/时间/主模型数/缺失数），方便判定是否更新到最新版或浏览器缓存旧页。

- 2026-12-27 补齐配套明确二选一：缺失配套区并排「自动下载（魔搭→HF-Mirror→HuggingFace，显示进度）」与「手动下载（给地址和存放目录）」；手动展开逐文件清单——HuggingFace 官方（默认）+魔搭/HF-Mirror 镜像（国内优先）地址、应存放的完整目录路径（Tela 模型目录+类别子目录，可一键复制）、文件名不能改，放好后重新扫描确认。

- 2026-12-27 修复模型管家「自动下载缺失配套」点击像不动：此前只弹 toast、没启动任务进度监听，下载其实在后台跑但看不到进度/日志。现点击立即显示启动状态与目标目录、把任务条移进模型管家并启动进度监听，失败原因写进扫描结果区；未设置 Tela 模型目录时明确提示先在模型管家顶部填目录并聚焦输入框。补齐配套默认下到 Tela 模型目录（模型管家顶部所填，按类别进 text_encoders/vae），不下进 ComfyUI 目录（登记引用也不改动原目录）；/api/download-models 支持传 path 并返回 models_dir。

- 2026-12-27 四项 UI 改造（在 6c6da58 基础上）：①新手/专家改每模块独立（文生视频六框/图生视频动作镜头声音优先/换人人物描述+保留+改什么/编辑改+保留/生图画面风格光线构图，各模块分别记选择、默认专家，互转不丢）；②每模块提示词区大白话输入+模型下拉+AI 写词三件套（看图类只列视觉模型、纯文本列文本模型，全局记上次选择，结果按模块框拆填）；③ComfyUI 导入从设置搬进模型管家「从 ComfyUI 导入」，两动作分清登记引用/拉取复制，每主模型显示未导入/已登记·ComfyUI 引用/已复制状态，源失效提示可改复制或移除登记（新增 /api/comfy/unregister）；④生成按钮上方分辨率/时长快捷排（视频含时长下拉，按模块记上次选择，首次按显存建议 12GB 竖屏 736×1312 约720×1280+5秒，超档黄色提醒不拦截）。

- 2026-12-27 三项 UI 功能：① 提示词新手/专家模式切换（视频/图片专业页，默认专家，按钮文案互显；新手六框：画面/镜头/动作表情/对白/声音/字幕与时长，自动拼【画面】…模板，专家↔新手互转不丢内容，模式记本地）；② 设置→模型与显存新增「从 ComfyUI 拉取模型」（选 models 目录扫描只列主模型 diffusion_models/unet/checkpoints，勾选拉取，配套 clip/VAE 一并处理，缺失必需配套按槽位判定并给自动下载（魔搭→HF-Mirror→HuggingFace，复用模型管家下载进度）/手动下载清单（官方+镜像地址、目标目录、文件名不可改）两条路，引用登记或复制到模型库可选，已存在跳过）；③ 提示词区「AI 写词」专门按钮+模型下拉（来源设置→大模型 API 已保存模型，按文本/视觉过滤，记住上次选择，生成结果按当前模式填单框或拆六框）。


- Based on panxxpan/Tela-H3-Studio **v0.4.14** (custom build originally forked at v0.4.12, upstream v0.4.13+v0.4.14 merged 2026-12-15) (interface layer only).
- Added `Install-And-Start.ps1`, `一键安装并启动.bat`, `一键启动Tela.bat`,
  `重置模型路径.bat`, and `README-一键安装.md`: first run downloads the
  sfumato-ai/tela **v0.5.19** Windows engine (cu134/cu128 auto-selected from
  the NVIDIA driver), prepares Python + UI dependencies, points Tela at an
  existing ComfyUI `models` folder (read-only; ComfyUI is never started),
  then launches Tela Studio.
- Extended `.gitignore` for downloaded engine/Python/runtime files.
- Upstream code, license, and documentation are otherwise unchanged.
- Installer now reuses an already-downloaded tela engine found in common
  locations (e.g. 已下载的 tela 引擎文件夹) instead of re-downloading.
- Model scanning now covers the full ComfyUI models tree: alias folders
  (`unet`, `checkpoints`, `diffusers` as diffusion models; `clip` as text
  encoders; `vae_approx` as VAE), nested subfolders, files in the models
  root, and external libraries declared in `extra_model_paths.yaml`.
- Creation projects now only list the models each project needs (video:
  FL2VA/Ref2VA; swap: Ref2VA/Viggle; image: H3-Image), with a hardware
  detection hint and ★ recommendation by GPU/VRAM (Blackwell NVFP4,
  >=20GB INT8, smaller cards INT4). Settings and Model Manager directory
  fields are labelled as the same shared TELA_MODELS directory.
- Right stage now has a model bar above the stage (main model / text
  encoder / video-audio or image VAE) that switches and filters per current
  project (text-to-video, person-swap, text-to-image), stays in sync with
  the left panel, shows the hardware recommendation, and is honored in
  beginner mode too. Text encoders also get ★ hardware recommendations.
- One-click launcher now auto-updates UI files from hegang7251/Tela-Studio-web
  before starting (git pull; ZIP-extracted copies are converted in place,
  engine/config/outputs untouched). In-UI upstream update is disabled for
  this custom build so panxxpan releases cannot overwrite customizations.
- Launcher repairs an empty/missing bin/ by downloading the official tela
  engine (direct + mirror fallbacks). Update dialog now offers both
  custom-build update (via launcher, recommended) and an explicit upstream
  (panxxpan) update option with a warning that it overwrites customizations.
- Fix GBK console crash: switch Windows console to UTF-8 (65001) in app
  startup and launcher so tela.exe Unicode loading bar no longer throws
  "No mapping for the Unicode character exists in the target multi-byte
  code page" during renders.
- Also wrap tela.exe renders in a hidden UTF-8 (chcp 65001) cmd console,
  since CREATE_NO_WINDOW children may not inherit the parent code page.
- Launcher auto-update now reads the Windows system proxy from the registry
  (git ignores it by default) and falls back to GitHub mirrors, so updates
  work behind proxy software where direct github.com access fails.
- Auto-update now fetches and resets to origin/main instead of merging, so
  locally overwritten tracked files no longer block updates.
- Silence harmless Windows ConnectionResetError (WinError 10054) tracebacks
  when the browser drops a connection.
- Write bin/tela.exe.manifest declaring activeCodePage UTF-8 so the engine
  process ANSI code page is UTF-8 instead of GBK, fixing the Unicode
  loading-bar crash at its root.
- If a tela render dies with the GBK Unicode-mapping error, automatically
  retry once with --preview off (live HUD lost, render proceeds).
- Bump tela engine to v0.5.20 (latest upstream); launcher detects an older
  bin/tela.exe and upgrades it automatically.
- Engine of unknown version is re-downloaded once and stamped with
  bin/.tela-version so the installed engine version is always known.
- Public-release prep: scrubbed personal hardware/directory info; launcher
  auto-checks upstream latest engine version (no hardcoded version);
  default models dir is the package-local models/ folder; added
  install-and-start.sh (Linux/macOS), ATTRIBUTION.md, and a GitHub Actions
  release workflow building cross-platform packages.
- Added Dockerfile + docker-compose.yml (NVIDIA Container Toolkit, models
  volume defaults to package-local models/); per-platform release packages
  for Windows/Linux/macOS x86_64/macOS arm64/Docker.
- Fresh installs without ComfyUI now auto-create the standard model layout
  (diffusion_models/text_encoders/vae/loras/upscale_models/refmods) in the
  package-local models folder, matching model-manager download categories.
- README/ATTRIBUTION clarify this is only a one-click start/update/model-
  download script for tela; originals are at the upstream projects.
- Beginner video/image prompt boxes now explicitly guide plain-language
  input; AI button relabelled "大白话 → 专业提示词" (plain talk in,
  professional prompt out, then generate).
- Added docs/新手教程.md beginner tutorial (text-to-video, image-to-video,
  person swap, button-by-button guide, AI prompt setup) with flow diagrams.
- README homepages now lead with a beginner-tutorial banner linking
  docs/新手教程.md, upstream attribution, and Releases downloads.
- Tutorial expanded with all module modes (swap x3, video x5 + storyboard
  variants, image x2, upscale x3) and a beginner mode-selection guide.
- Merged upstream panxxpan/Tela-H3-Studio **v0.4.13 + v0.4.14** into this
  custom build (all customizations above preserved): tela v0.5.20 engine
  adaptation (RelayVSR x4, Fun ControlNet-Union, --dial, --ref modifiers,
  Turing sm_75), independent SelfLift latent-upscaler layer with two-stage
  relay, fix for 5s reference video truncated to 4s (exact 124-frame
  preview + tail-pad/trim), and true-random seeds everywhere (removed
  hardcoded swap seed 1489). STUDIO_VERSION is now 0.4.14.
- Settings → AI tab now has an explicit "添加本地大模型" (add local LLM)
  preset row: one click fills the LM Studio (http://127.0.0.1:1234/v1) or
  Ollama (http://127.0.0.1:11434/v1) base URL, clears the API key field,
  and immediately fetches the local model list to pick from, with inline
  guidance (model name must match the locally loaded model, media analysis
  needs a vision model, ~12GB VRAM: analyze/write first, unload the local
  model, then render). The underlying OpenAI-compatible llm_api_base /
  llm_api_key / llm_model config, model-list fetch, connectivity test, and
  AI writing/analysis call chain were verified intact after the v0.4.14
  merge — only the entry point was unclear.
- Settings → AI tab preset row also has a "自定义 OpenAI 兼容接口"
  (custom OpenAI-compatible API) entry next to the LM Studio / Ollama
  local presets: free-form Base URL + API Key (blank allowed for local
  services) + model name for any cloud or local OpenAI-compatible
  endpoint, with the same model-list fetch and connectivity test, saved
  to studio_config.json via the existing settings save.
- Update visibility fixes: 启动Tela创作中台.bat now routes through
  Install-And-Start.ps1 like the other launchers (it previously started
  the upstream bootstrap directly and silently skipped auto-update, so
  the UI stayed old). Launcher update failures (no git, GitHub/mirror
  unreachable, reset failure) now show a red banner with the current
  commit and ask before starting the old version instead of a one-line
  yellow warning; successful updates print the short commit hash.
  index.html is served with Cache-Control: no-cache, i18n assets are
  version-stamped, and locale JSON is fetched with cache revalidation,
  so a plain reload after updating shows the new UI.
- Launcher stale-UI root cause fixed: the "already running" check used to
  run BEFORE the auto-update and exit immediately (window flashed, old
  instance kept serving the old UI, update never ran). It now runs after
  updating: if an old instance holds port 17860 it warns and offers to
  close it and start the new version (Enter), or open the old UI (N).
  Launcher output is also appended to launcher.log (gitignored) so
  update results survive the window closing.
- Launcher downloads are now truly incremental: interface update fetches
  only changed blobs (git), skips entirely when already up to date, and
  prints how many files changed; upstream engine-version check is cached
  for 24h (.engine-check.json); an existing engine with a version marker
  is used as-is (marker read before probing, probe result stamped back),
  and an unprobeable engine no longer triggers a several-hundred-MB
  re-download; pip installs only missing deps (no -U full upgrade).
- AI analysis fixes + saved model profiles: connectivity test used the
  unsaved form values while analysis used the saved config, so changing
  the model and testing OK still analyzed with the old model. Settings
  now warns about this after a successful test, and a new saved-models
  list (add/delete/switch, persisted in studio_config.json as
  llm_profiles + llm_active_profile, synced to llm_api_base/key/model)
  saves and activates immediately so analysis/writing use the new config
  at once. LocModel (127.0.0.1:8686) preset added. Analysis response
  handling is more compatible with local servers (explicit stream:false,
  larger max_tokens for reasoning models, reasoning_content/output_text/
  legacy text extraction) and errors now name the model and include the
  server's raw reply instead of a generic failure.
- Settings: LLM API access moved to its own "大模型 API" tab (FFmpeg keeps
  its own tab). Built-in provider dropdown (LocModel/LM Studio/Ollama
  local, OpenAI, DeepSeek, Qwen, Zhipu, Kimi, SiliconFlow, OpenRouter,
  custom provider, custom local API) pre-fills the OpenAI-compatible
  Base URL and recommended models; user only adds the API key and picks
  a model. Saved models carry provider + type tags (text/vision/image/
  video) with type-filter chips for both recommendations and the saved
  list; existing single config and saved profiles migrate unchanged,
  keys stay in local studio_config.json only. Image/video tags are for
  classification/filtering; AI writing/analysis calls text/vision models.
- Multi-source download prep for a Gitee mirror: launcher update and
  engine download now read source URLs from top variables
  ($GitHubRepoUrl / $GiteeRepoUrl / $GiteeEngineBase, Gitee empty until
  the mirror repo exists); update fetch falls back GitHub -> Gitee ->
  gh mirrors, ZIP first-run fetch also falls back to Gitee, engine zip
  tries the Gitee release asset first when configured. Model downloads
  already prefer ModelScope (Comfy-Org/MiniMax-H3) with HF-Mirror
  fallback. README-一键安装.md gained a domestic-mirror section
  (placeholder until the Gitee account/repo is ready).
- Gitee mirror address filled in: gitee.com/mstzle/Tela-Studio-web for
  update fallback, engine zip from its fixed "engine" release tag.
  Repo creation and first sync pending the owner's authorization method.
- Engine download chain for mainland users: official GitHub release
  first, then Gitee split volumes (cu134 v0.5.20 zip, 476MB, split
  into 6x90MiB parts under the 100MB attachment limit, resume via
  curl.exe, merged and SHA256-verified, abort on mismatch), then gh
  mirrors. cu128 (old drivers) falls back to mirrors; tutorial advises
  updating the GPU driver. Split parts are the upstream sfumato-ai
  official binary, unofficially redistributed with a manifest.
- Gitee release v1.1.2: Windows + Linux one-click packages (64 files,
  ~1MB each) with SHA256SUMS, linked from README/tutorial. No macOS or
  Docker package on Gitee per owner decision. Attachment quota: engine
  split volumes ~476MB + packages ~2MB, well under the 1GB repo cap.
- Engine split volumes resized to 30MiB x16: 90MiB attachment uploads
  to Gitee were repeatedly cut mid-transfer (SSL EOF), 30MiB parts go
  through. Script part count/sizes updated to match.
- Engine split volumes back to 90MiB x6: API attachment uploads of
  large parts kept getting cut, but web-UI upload works (~1-2 min per
  part), so parts are uploaded through the Gitee release edit page.
- Launcher engine update is now user-chosen: with an existing engine,
  startup shows current vs latest version and asks (Y updates with
  old-engine backup + auto-restore on failure + post-update version
  check; N / 30s timeout / non-interactive keeps the current engine).
  Fresh installs with no engine still auto-download the latest via the
  existing domestic chain. UI incremental auto-update unchanged.
- Fix forced engine upgrade: Confirm-EngineUpdate now flushes buffered
  keystrokes before asking, ignores every key except Y/N (stray Enter
  no longer decides), and warns when the target is newer than the
  tested engine version (v0.5.22). The "bin empty/missing" auto-repair
  message no longer prints during a user-chosen upgrade.
