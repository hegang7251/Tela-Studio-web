# Tela Studio one-click install & start (Windows)
# First run: downloads the tela engine, prepares Python, asks for the ComfyUI
# models folder once, then starts Tela Studio. ComfyUI itself is never started;
# its models folder is only read.
$ErrorActionPreference = "Continue"
[Console]::InputEncoding = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
try { & cmd.exe /c "chcp 65001 >nul" } catch {}
$OutputEncoding = [System.Text.Encoding]::UTF8
$env:PYTHONUTF8 = "1"
$env:PYTHONIOENCODING = "utf-8"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$RootDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$LauncherConfigFile = Join-Path $RootDir "tela_launcher_config.json"
$ResetPaths = $args -contains "/reset" -or $args -contains "-reset"
$NoUpdate = $args -contains "/noupdate" -or $args -contains "-noupdate"
if ($ResetPaths) {
    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Red
    Write-Host "  警告：即将重置模型路径！" -ForegroundColor Red
    Write-Host "  当前保存的模型目录配置会被清除，下次启动需重新选择。" -ForegroundColor Yellow
    Write-Host "  模型文件本身不会被删除。" -ForegroundColor Yellow
    Write-Host "==================================================" -ForegroundColor Red
    $confirm = Read-Host "确认重置请输入 RESET（直接回车取消，不改任何配置）"
    if ($confirm -ne "RESET") {
        Write-Host "已取消重置，未修改任何配置。" -ForegroundColor Green
        exit 0
    }
    Write-Host "已确认，继续重置..." -ForegroundColor Yellow
}
# Keep a launcher log so update/startup output survives the window closing.
try { Start-Transcript -Path (Join-Path $RootDir "launcher.log") -Append | Out-Null } catch {}
# Engine version is resolved at runtime from the upstream latest release;
# this is only an offline fallback.
$EngineVersion = "v0.5.20"
$TestedEngineVersion = "v0.5.22"  # newest engine version verified with this UI
# Download sources (multi-source fallback). GitHub first; when the Gitee
# mirror exists, fill in its URLs here and updates/engine downloads will
# automatically fall back to it for users without a proxy.
$GitHubRepoUrl = "https://github.com/hegang7251/Tela-Studio-web.git"
$GiteeRepoUrl = "https://gitee.com/mstzle/Tela-Studio-web.git"
$GiteeEngineBase = "https://gitee.com/mstzle/Tela-Studio-web/releases/download/engine"  # fixed "engine" release tag
# Gitee attachment limit is 100MB/file, so the cu134 engine zip is split
# into 90MiB volumes there. Update these when the engine version bumps.
$GiteeEngineSplitVersion = "v0.5.20"
$GiteeEngineSplitParts = 6
$GiteeEngineSplitSha256 = "51f6dfc75a0fed0338b61370accd031f584ac8974571079fe7e7d9a59490e8fc"
function Resolve-LatestEngineVersion {
    # Cache the upstream check for 24h: no network, no surprise engine
    # re-download decision on every launch.
    $cacheFile = Join-Path $RootDir ".engine-check.json"
    try {
        if (Test-Path -LiteralPath $cacheFile) {
            $cache = Get-Content -LiteralPath $cacheFile -Raw -Encoding UTF8 | ConvertFrom-Json
            $checked = [datetime]::Parse([string]$cache.checked_at)
            if (((Get-Date) - $checked).TotalHours -lt 24 -and ([string]$cache.version) -match "^v\d+\.\d+\.\d+") {
                return [string]$cache.version
            }
        }
    } catch {}
    try {
        $rel = Invoke-RestMethod -UseBasicParsing -TimeoutSec 15 `
            -Uri "https://api.github.com/repos/sfumato-ai/tela/releases/latest" `
            -Headers @{ "User-Agent" = "Tela-Studio-one-click" }
        if ($rel.tag_name -match "^v\d+\.\d+\.\d+") {
            Write-Host "上游 tela 引擎最新版：$($rel.tag_name)" -ForegroundColor Cyan
            try {
                [ordered]@{ version = [string]$rel.tag_name; checked_at = (Get-Date).ToString("o") } |
                    ConvertTo-Json | Set-Content -LiteralPath $cacheFile -Encoding UTF8
            } catch {}
            return $rel.tag_name
        }
    } catch {
        Write-Host "无法查询上游最新版（网络问题），使用内置版本 $EngineVersion。" -ForegroundColor Yellow
    }
    return $EngineVersion
}

function Write-Step([string]$Text) {
    Write-Host ""
    Write-Host $Text -ForegroundColor Cyan
}

function Pause-Exit([int]$Code) {
    Write-Host ""
    Read-Host "按回车键关闭窗口"
    exit $Code
}

function Confirm-StartWithOldVersion([string]$Reason) {
    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Red
    Write-Host "警告：界面没有更新成功，当前仍是旧版本！" -ForegroundColor Red
    Write-Host $Reason -ForegroundColor Yellow
    $head = ""
    try { $head = (git rev-parse --short HEAD 2>$null) } catch {}
    if ($head) { Write-Host "当前界面版本提交：$head" -ForegroundColor Yellow }
    Write-Host "==================================================" -ForegroundColor Red
    $ans = Read-Host "输入 Y 用旧版本继续启动，直接按回车退出（推荐先开代理再重新双击脚本）"
    if ($ans -notmatch "^[Yy]$") { exit 1 }
}

function Update-FromGitHub {
    # Auto-update Studio UI files from the owner's repo before starting.
    # Engine (bin/), config and outputs are gitignored and never touched.
    $repoUrl = $GitHubRepoUrl
    if (-not (Get-Command "git.exe" -ErrorAction SilentlyContinue)) {
        Confirm-StartWithOldVersion "没找到 git，无法自动更新。请安装 Git for Windows 后重新双击脚本。"
        return
    }
    # git does not use the Windows system proxy by default; read it from
    # the registry so auto-update works behind proxy software in CN.
    $gitProxyArgs = @()
    try {
        $inet = Get-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings" -ErrorAction Stop
        if ($inet.ProxyEnable -eq 1 -and $inet.ProxyServer) {
            $proxy = [string]$inet.ProxyServer
            if ($proxy -match "https?=([^;]+)") { $proxy = $Matches[1] }
            if ($proxy -notmatch "^https?://") { $proxy = "http://$proxy" }
            $gitProxyArgs = @("-c", "http.proxy=$proxy", "-c", "https.proxy=$proxy")
            Write-Host "检测到系统代理 $proxy，自动更新将通过代理拉取。" -ForegroundColor Cyan
        }
    } catch {}
    Push-Location $RootDir
    try {
        $hasHead = $false
        if (Test-Path -LiteralPath (Join-Path $RootDir ".git")) {
            git rev-parse --verify HEAD *> $null
            $hasHead = ($LASTEXITCODE -eq 0)
        }
        if ($hasHead) {
            Write-Step "正在检查界面更新（git pull）..."
            # Local edits to tracked files (e.g. manually overwritten from a
            # ZIP) must not block updating: customizations live in the repo,
            # config/engine/outputs are gitignored and untouched by reset.
            git @gitProxyArgs fetch --no-tags origin main
            if ($LASTEXITCODE -eq 0) {
                $localHead = (git rev-parse HEAD 2>$null)
                $remoteHead = (git rev-parse origin/main 2>$null)
                if ($localHead -and $localHead -eq $remoteHead) {
                    $head = (git rev-parse --short HEAD 2>$null)
                    Write-Host "界面已是最新版（提交 $head），无需下载。" -ForegroundColor Green
                    return
                }
                $changed = @(git diff --name-only HEAD origin/main 2>$null)
                Write-Host "本次界面更新：$($changed.Count) 个文件（只下载变更部分）。" -ForegroundColor Cyan
                git reset --hard origin/main
                if ($LASTEXITCODE -eq 0) {
                    $head = (git rev-parse --short HEAD 2>$null)
                    Write-Host "界面已更新到最新版（提交 $head，更新 $($changed.Count) 个文件）。" -ForegroundColor Green
                    return
                }
            }
            $mirrors = @()
            if ($GiteeRepoUrl) { $mirrors += $GiteeRepoUrl }
            $mirrors += @("https://ghfast.top/$repoUrl", "https://gh-proxy.com/$repoUrl")
            foreach ($mirror in $mirrors) {
                Write-Host "直连失败，换镜像重试：$mirror" -ForegroundColor Yellow
                git @gitProxyArgs fetch --no-tags $mirror main
                if ($LASTEXITCODE -eq 0) {
                    $changed = @(git diff --name-only HEAD FETCH_HEAD 2>$null)
                    if ($changed.Count -eq 0) {
                        Write-Host "界面已是最新版，无需下载。" -ForegroundColor Green
                        return
                    }
                    Write-Host "本次界面更新：$($changed.Count) 个文件（只下载变更部分）。" -ForegroundColor Cyan
                    git reset --hard FETCH_HEAD
                    if ($LASTEXITCODE -eq 0) {
                        $head = (git rev-parse --short HEAD 2>$null)
                        Write-Host "已通过镜像更新到最新版（提交 $head，更新 $($changed.Count) 个文件）。" -ForegroundColor Green
                        return
                    }
                }
            }
            Confirm-StartWithOldVersion "连不上 GitHub（直连和镜像都失败）。请确认代理软件已开启并设为系统代理后重新双击脚本。"
            return
        }
        # ZIP-extracted copy: convert in place to a git checkout of the repo.
        Write-Step "首次自动更新：把当前文件夹接入你的 GitHub 仓库..."
        if (-not (Test-Path -LiteralPath (Join-Path $RootDir ".git"))) { git init -q }
        $remotes = git remote
        if ($remotes -notcontains "origin") { git remote add origin $repoUrl }
        git @gitProxyArgs fetch origin main
        if ($LASTEXITCODE -ne 0 -and $GiteeRepoUrl) {
            Write-Host "GitHub 拉取失败，换 Gitee 镜像重试：$GiteeRepoUrl" -ForegroundColor Yellow
            git @gitProxyArgs fetch $GiteeRepoUrl main
            if ($LASTEXITCODE -eq 0) {
                git update-ref refs/remotes/origin/main FETCH_HEAD
            }
        }
        if ($LASTEXITCODE -ne 0) {
            Confirm-StartWithOldVersion "拉取仓库失败：请检查网络/代理后重试，或手动下载 ZIP 覆盖文件。"
            return
        }
        $cfgFile = Join-Path $RootDir "studio_config.json"
        if (Test-Path -LiteralPath $cfgFile) {
            Copy-Item -LiteralPath $cfgFile -Destination "$cfgFile.bak-before-update" -Force
        }
        git reset --hard origin/main
        git branch -M main 2>$null
        git branch --set-upstream-to=origin/main main 2>$null
        if ($LASTEXITCODE -eq 0) {
            $head = (git rev-parse --short HEAD 2>$null)
            Write-Host "已更新到仓库最新版（提交 $head），以后双击本脚本会自动更新。" -ForegroundColor Green
        } else {
            Confirm-StartWithOldVersion "更新未完成（git reset 失败）。"
        }
    } finally {
        Pop-Location
    }
}

function Resolve-ModelsDir([string]$Path) {
    if ([string]::IsNullOrWhiteSpace($Path)) { return "" }
    $p = $Path.Trim().Trim('"').TrimEnd('\')
    if ((Test-Path -LiteralPath (Join-Path $p "diffusion_models") -PathType Container) -or `
        (Test-Path -LiteralPath (Join-Path $p "vae") -PathType Container) -or `
        ((Split-Path -Leaf $p).ToLower() -eq "models")) {
        return $p
    }
    if (Test-Path -LiteralPath (Join-Path $p "models") -PathType Container) {
        return (Join-Path $p "models")
    }
    if (Test-Path -LiteralPath (Join-Path $p "ComfyUI\models") -PathType Container) {
        return (Join-Path $p "ComfyUI\models")
    }
    return $p
}

function Get-H3ModelScore([string]$ModelsDir) {
    if (-not $ModelsDir -or -not (Test-Path -LiteralPath $ModelsDir -PathType Container)) { return -1 }
    $score = 0
    foreach ($sub in @("diffusion_models", "unet", "checkpoints", "diffusers", "text_encoders", "clip", "vae", "vae_approx", "loras", "upscale_models")) {
        $dir = Join-Path $ModelsDir $sub
        if (Test-Path -LiteralPath $dir -PathType Container) {
            $score += 1
            foreach ($f in (Get-ChildItem -LiteralPath $dir -File -Filter "*.safetensors" -ErrorAction SilentlyContinue)) {
                if ($f.Name -match "(?i)minimax|h3|singularity|viggle|pika") { $score += 10 }
            }
        }
    }
    return $score
}

function Pick-Folder([string]$Description, [string]$InitialPath) {
    Add-Type -AssemblyName System.Windows.Forms
    $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $dialog.Description = $Description
    $dialog.ShowNewFolderButton = $false
    if ($InitialPath -and (Test-Path -LiteralPath $InitialPath -PathType Container)) {
        $dialog.SelectedPath = $InitialPath
    }
    $owner = New-Object System.Windows.Forms.Form
    $owner.TopMost = $true
    $owner.ShowInTaskbar = $false
    $owner.WindowState = [System.Windows.Forms.FormWindowState]::Minimized
    try {
        if ($dialog.ShowDialog($owner) -eq [System.Windows.Forms.DialogResult]::OK) {
            return $dialog.SelectedPath
        }
        return ""
    } finally {
        $owner.Dispose()
        $dialog.Dispose()
    }
}

function Find-ComfyModels {
    $candidates = New-Object System.Collections.Generic.List[string]
    $parent = Split-Path -Parent $RootDir
    if ($parent -and (Test-Path -LiteralPath $parent -PathType Container)) {
        foreach ($d in (Get-ChildItem -LiteralPath $parent -Directory -ErrorAction SilentlyContinue)) {
            if ($d.Name -match "(?i)comfy") { $candidates.Add((Resolve-ModelsDir $d.FullName)) }
        }
    }
    foreach ($drive in @("C", "D", "E", "F", "G")) {
        foreach ($rel in @(
            "ComfyUI\models",
            "ComfyUI_windows_portable\ComfyUI\models",
            "AIGC\ComfyUI\models",
            "AIGC\ComfyUI_windows_portable\ComfyUI\models",
            "AI\ComfyUI\models",
            "AI\ComfyUI_windows_portable\ComfyUI\models"
        )) { $candidates.Add("${drive}:\$rel") }
    }
    $best = ""
    $bestScore = 0
    $seen = @{}
    foreach ($cand in $candidates) {
        if (-not $cand) { continue }
        $key = $cand.ToLower()
        if ($seen.ContainsKey($key)) { continue }
        $seen[$key] = $true
        $score = Get-H3ModelScore $cand
        if ($score -gt $bestScore) { $bestScore = $score; $best = $cand }
    }
    return $best
}


function Read-LineWithTimeout([string]$Prompt, [int]$TimeoutSec = 30) {
    # Returns $null on timeout / non-interactive console.
    try {
        if ([Console]::IsInputRedirected) { return $null }
    } catch { return $null }
    Write-Host $Prompt -NoNewline
    $buf = ""
    $deadline = (Get-Date).AddSeconds($TimeoutSec)
    while ((Get-Date) -lt $deadline) {
        if ([Console]::KeyAvailable) {
            $key = [Console]::ReadKey($true)
            if ($key.Key -eq "Enter") { Write-Host ""; return $buf }
            if ($key.Key -eq "Backspace") {
                if ($buf.Length -gt 0) { $buf = $buf.Substring(0, $buf.Length - 1); Write-Host "`b `b" -NoNewline }
                continue
            }
            if ($key.KeyChar -and -not [char]::IsControl($key.KeyChar)) {
                $buf += $key.KeyChar
                Write-Host $key.KeyChar -NoNewline
            }
        } else {
            Start-Sleep -Milliseconds 100
        }
    }
    Write-Host ""
    Write-Host "（$TimeoutSec 秒未输入，按默认处理）" -ForegroundColor Yellow
    return $null
}

function New-OwnModelsDir {
    $dir = Join-Path $RootDir "models"
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    foreach ($sub in @("diffusion_models","text_encoders","vae","loras","upscale_models","refmods","llm")) {
        New-Item -ItemType Directory -Force -Path (Join-Path $dir $sub) | Out-Null
    }
    Write-Host "使用 Tela 自己的模型目录：$dir（之后可在模型管家顶部改）" -ForegroundColor Yellow
    return $dir
}

function Test-ModelsDirInput([string]$Path) {
    # Validate user-entered ComfyUI models path; create subdirs when empty/new.
    if ([string]::IsNullOrWhiteSpace($Path)) { return "" }
    $resolved = Resolve-ModelsDir $Path
    if (-not (Test-Path -LiteralPath $resolved -PathType Container)) {
        try { New-Item -ItemType Directory -Force -Path $resolved | Out-Null } catch { return "" }
    }
    foreach ($sub in @("diffusion_models","text_encoders","vae","loras")) {
        $subDir = Join-Path $resolved $sub
        if (-not (Test-Path -LiteralPath $subDir -PathType Container)) {
            try { New-Item -ItemType Directory -Force -Path $subDir | Out-Null } catch {}
        }
    }
    return $resolved
}

function Resolve-ModelsDirInteractive {
    # First run / copied folder with stale path: detect ComfyUI, ask user.
    $detected = Find-ComfyModels
    if ($detected) {
        Write-Host "检测到 ComfyUI 模型目录：$detected" -ForegroundColor Cyan
        $answer = Read-LineWithTimeout "使用这个 ComfyUI models 路径吗？输入 Y 使用，N 组建 Tela 自己的 models，或直接粘贴其他路径后回车 [Y/N/路径]：" 30
        if ($null -eq $answer) { return (New-OwnModelsDir) }
        $a = $answer.Trim()
        if ($a -match "^(?i)y|yes$") { return $detected }
        if ($a -match "^(?i)n|no$") { return (New-OwnModelsDir) }
        if ($a) {
            $valid = Test-ModelsDirInput $a
            if ($valid) { return $valid }
            Write-Host "输入的路径不可用：$a，改用 Tela 自己的 models。" -ForegroundColor Yellow
            return (New-OwnModelsDir)
        }
        return (New-OwnModelsDir)
    }
    Write-Host "未检测到 ComfyUI。" -ForegroundColor Cyan
    $answer = Read-LineWithTimeout "如有 ComfyUI，请粘贴它的 models 路径后回车；没有就输入 N 或直接回车，组建 Tela 自己的 models [路径/N]：" 30
    if ($null -eq $answer) { return (New-OwnModelsDir) }
    $a = $answer.Trim()
    if (-not $a -or $a -match "^(?i)n|no$") { return (New-OwnModelsDir) }
    $valid = Test-ModelsDirInput $a
    if ($valid) { return $valid }
    Write-Host "输入的路径不可用：$a，改用 Tela 自己的 models。" -ForegroundColor Yellow
    return (New-OwnModelsDir)
}

function Get-CudaBuild {
    # cu134 needs driver CUDA 13.0+ (R580+); cu128 needs CUDA 12.8+ (R570+).
    try {
        $out = & nvidia-smi 2>$null | Out-String
        if ($out -match "CUDA Version:\s*(\d+)\.(\d+)") {
            $major = [int]$Matches[1]
            if ($major -ge 13) { return "cu134" }
            return "cu128"
        }
    } catch {}
    return "cu128"
}


function Copy-EngineFrom([string]$EngineRoot) {
    # Reuse an already-downloaded tela engine: copy bin/assets/presets etc.
    # into this folder so no download is needed. Never overwrites Studio files.
    if (-not $EngineRoot) { return $false }
    if (-not (Test-Path -LiteralPath (Join-Path $EngineRoot "bin\tela.exe") -PathType Leaf)) { return $false }
    $protected = @("studio", "run_tela.py", "Install-And-Start.ps1", "tela_launcher_config.json", "studio_config.json")
    foreach ($item in (Get-ChildItem -LiteralPath $EngineRoot -Force)) {
        if ($protected -contains $item.Name) { continue }
        Copy-Item -LiteralPath $item.FullName -Destination $RootDir -Recurse -Force
    }
    return (Test-Path -LiteralPath (Join-Path $RootDir "bin\tela.exe") -PathType Leaf)
}

function Find-ExistingEngine {
    # Look for a tela engine the user already downloaded, e.g.
    # <some folder>\tela-windows-x86_64\bin\tela.exe, before downloading.
    $candidates = New-Object System.Collections.Generic.List[string]
    $parent = Split-Path -Parent $RootDir
    if ($parent -and (Test-Path -LiteralPath $parent -PathType Container)) {
        foreach ($d in (Get-ChildItem -LiteralPath $parent -Directory -ErrorAction SilentlyContinue)) {
            if ($d.Name -match "(?i)tela") { $candidates.Add($d.FullName) }
        }
    }
    foreach ($drive in @("C", "D", "E", "F", "G")) {
        foreach ($rel in @(
            "AI\tela-windows-x86_64",
            "AIGC\tela-windows-x86_64",
            "tela-windows-x86_64",
            "AI\tela",
            "tela"
        )) { $candidates.Add("${drive}:\$rel") }
    }
    $seen = @{}
    foreach ($cand in $candidates) {
        if (-not $cand) { continue }
        $key = $cand.ToLower()
        if ($seen.ContainsKey($key)) { continue }
        $seen[$key] = $true
        if ((Resolve-Path -LiteralPath $cand -ErrorAction SilentlyContinue) -and
            ($cand.ToLower() -ne $RootDir.ToLower()) -and
            (Test-Path -LiteralPath (Join-Path $cand "bin\tela.exe") -PathType Leaf)) {
            return $cand
        }
    }
    return ""
}

function Get-EngineVersion([string]$Exe) {
    foreach ($arg in @("--version", "version", "doctor")) {
        try {
            $out = & $Exe $arg 2>&1 | Out-String
            if ($out -match "v?(0\.5\.\d+)") { return [version]$Matches[1] }
        } catch {}
    }
    return $null
}

function Get-EngineFromGiteeSplit([string]$ZipPath) {
    # Download 90MiB volumes from the Gitee mirror release, resume partial
    # volumes with curl.exe when available, merge, verify whole-zip SHA256.
    $partDir = Join-Path $env:TEMP "tela-engine-parts"
    New-Item -ItemType Directory -Force -Path $partDir | Out-Null
    $partPaths = @()
    for ($i = 1; $i -le $GiteeEngineSplitParts; $i++) {
        $partName = "tela-engine-$GiteeEngineSplitVersion-cu134.part{0:D2}" -f $i
        $partPath = Join-Path $partDir $partName
        $partPaths += $partPath
        $expected = if ($i -lt $GiteeEngineSplitParts) { 94371840 } else { 4365451 }
        if ((Test-Path -LiteralPath $partPath) -and ((Get-Item -LiteralPath $partPath).Length -eq $expected)) {
            Write-Host "分卷 $i/$GiteeEngineSplitParts 已下好，跳过。"
            continue
        }
        $partUrl = "$GiteeEngineBase/$partName"
        Write-Host "下载分卷 $i/$GiteeEngineSplitParts（Gitee 国内源）：$partName"
        $ok = $false
        if (Get-Command "curl.exe" -ErrorAction SilentlyContinue) {
            & curl.exe -L --fail -C - -o $partPath $partUrl
            $ok = ($LASTEXITCODE -eq 0)
        }
        if (-not $ok) {
            try {
                Invoke-WebRequest -UseBasicParsing -Uri $partUrl -OutFile $partPath -TimeoutSec 1800
                $ok = $true
            } catch { $ok = $false }
        }
        if (-not $ok -or -not (Test-Path -LiteralPath $partPath) -or ((Get-Item -LiteralPath $partPath).Length -ne $expected)) {
            Write-Host "分卷 $i 下载失败，换下一个源（已下分卷保留，下次续下）。" -ForegroundColor Yellow
            return $false
        }
    }
    Write-Host "合并分卷并校验 SHA256..."
    $out = [System.IO.File]::Create($ZipPath)
    try {
        foreach ($partPath in $partPaths) {
            $bytes = [System.IO.File]::ReadAllBytes($partPath)
            $out.Write($bytes, 0, $bytes.Length)
        }
    } finally { $out.Close() }
    $hash = (Get-FileHash -LiteralPath $ZipPath -Algorithm SHA256).Hash.ToLower()
    if ($hash -ne $GiteeEngineSplitSha256) {
        Write-Host "引擎包 SHA256 校验失败，已停住不解压。请删除 $partDir 后重新双击脚本。" -ForegroundColor Red
        Remove-Item -LiteralPath $ZipPath -Force -ErrorAction SilentlyContinue
        return $false
    }
    Write-Host "SHA256 校验通过。" -ForegroundColor Green
    return $true
}


function Backup-Config {
    # Snapshot config before any update; Restore-ConfigIfLost runs after.
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $dest = Join-Path $RootDir ("backup\" + $stamp)
    try {
        New-Item -ItemType Directory -Force -Path $dest | Out-Null
        foreach ($name in @("studio_config.json", "tela_launcher_config.json")) {
            $src = Join-Path $RootDir $name
            if (Test-Path -LiteralPath $src -PathType Leaf) {
                Copy-Item -LiteralPath $src -Destination (Join-Path $dest $name) -Force
            }
        }
        $charIndex = Join-Path $RootDir "characters\characters.json"
        if (Test-Path -LiteralPath $charIndex -PathType Leaf) {
            New-Item -ItemType Directory -Force -Path (Join-Path $dest "characters") | Out-Null
            Copy-Item -LiteralPath $charIndex -Destination (Join-Path $dest "characters\characters.json") -Force
        }
        $script:ConfigBackupDir = $dest
        Write-Host "配置已备份到 backup\$stamp（更新不碰 bin/配置/输出/角色库/模型目录）。" -ForegroundColor DarkGray
    } catch {
        Write-Host "配置备份失败：$($_.Exception.Message)，继续启动。" -ForegroundColor Yellow
    }
}

function Restore-ConfigIfLost {
    if (-not $script:ConfigBackupDir) { return }
    foreach ($rel in @("studio_config.json", "tela_launcher_config.json", "characters\characters.json")) {
        $live = Join-Path $RootDir $rel
        $bak = Join-Path $script:ConfigBackupDir $rel
        $lost = $false
        if (-not (Test-Path -LiteralPath $live -PathType Leaf)) { $lost = $true }
        elseif ($rel -like "*.json") {
            try { Get-Content -LiteralPath $live -Raw -Encoding UTF8 | ConvertFrom-Json | Out-Null }
            catch { $lost = $true }
        }
        # Field-level guard: update/settings must never wipe saved LLM API.
        if (-not $lost -and $rel -eq "studio_config.json" -and (Test-Path -LiteralPath $bak -PathType Leaf)) {
            try {
                $liveCfg = Get-Content -LiteralPath $live -Raw -Encoding UTF8 | ConvertFrom-Json
                $bakCfg = Get-Content -LiteralPath $bak -Raw -Encoding UTF8 | ConvertFrom-Json
                $merged = $false
                foreach ($field in @("llm_api_base", "llm_api_key", "llm_model", "llm_active_profile")) {
                    $liveVal = [string]$liveCfg.$field
                    $bakVal = [string]$bakCfg.$field
                    if (-not $liveVal -and $bakVal) {
                        $liveCfg | Add-Member -NotePropertyName $field -NotePropertyValue $bakVal -Force
                        $merged = $true
                    }
                }
                $liveProfiles = @($liveCfg.llm_profiles)
                $bakProfiles = @($bakCfg.llm_profiles)
                if (($liveProfiles.Count -eq 0 -or $null -eq $liveCfg.llm_profiles) -and $bakProfiles.Count -gt 0 -and $null -ne $bakCfg.llm_profiles) {
                    $liveCfg | Add-Member -NotePropertyName "llm_profiles" -NotePropertyValue $bakCfg.llm_profiles -Force
                    $merged = $true
                }
                if ($merged) {
                    $liveCfg | ConvertTo-Json -Depth 20 | Set-Content -LiteralPath $live -Encoding UTF8
                    Write-Host "检测到大模型 API 配置被清空，已从更新前备份自动恢复。" -ForegroundColor Yellow
                }
            } catch {}
        }
        if ($lost -and (Test-Path -LiteralPath $bak -PathType Leaf)) {
            $parent = Split-Path -Parent $live
            New-Item -ItemType Directory -Force -Path $parent | Out-Null
            Copy-Item -LiteralPath $bak -Destination $live -Force
            Write-Host "检测到 $rel 更新后丢失/损坏，已从备份自动恢复。" -ForegroundColor Yellow
        }
    }
}

function Ask-UpdateChoice {
    # Four-way choice; 1 = UI only (default, Enter / 30s timeout / non-interactive).
    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Cyan
    Write-Host "  更新方式（直接回车或 30 秒不选 = 1 只更新 UI）：" -ForegroundColor Cyan
    Write-Host "  1 只更新 UI（默认推荐，引擎保持现有）" -ForegroundColor Cyan
    Write-Host "  2 全部更新（UI + 引擎）" -ForegroundColor Cyan
    $tested = $TestedEngineVersion
    Write-Host "  3 只更新引擎（UI 不动；已实测版 $tested，高于此为未经实测）" -ForegroundColor Cyan
    Write-Host "  4 都不更新，直接启动" -ForegroundColor Cyan
    Write-Host "==================================================" -ForegroundColor Cyan
    try {
        while ([Console]::KeyAvailable) { [void][Console]::ReadKey($true) }
        Start-Sleep -Milliseconds 500
        while ([Console]::KeyAvailable) { [void][Console]::ReadKey($true) }
        $deadline = (Get-Date).AddSeconds(30)
        while ((Get-Date) -lt $deadline) {
            if ([Console]::KeyAvailable) {
                $key = [Console]::ReadKey($true).KeyChar
                if ($key -eq "`r" -or $key -eq "`n") {
                    Write-Host "已选择：1（只更新 UI）"
                    return 1
                }
                if ($key -match "^[1-4]$") {
                    Write-Host "已选择：$key"
                    return [int][string]$key
                }
            }
            Start-Sleep -Milliseconds 200
        }
        Write-Host "30 秒无选择，默认只更新 UI。"
    } catch {
        Write-Host "非交互环境，默认只更新 UI。"
    }
    return 1
}

function Confirm-EngineUpdate([string]$Current, [string]$Latest) {
    if ($script:UpdateChoice -in @(2, 3)) {
        if ([version]($Latest.TrimStart("v")) -gt [version]($TestedEngineVersion.TrimStart("v"))) {
            Write-Host "引擎 $Latest 高于已实测版 $TestedEngineVersion，未经实测，按你的选择更新。" -ForegroundColor Yellow
        }
        return $true
    }
    if ($script:UpdateChoice -in @(1, 4)) { return $false }
    # Existing engine: user decides. Flush any buffered keystrokes first
    # (double-click / earlier prompts), ignore every key except Y/N,
    # 30s timeout or non-interactive = keep current engine.
    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Yellow
    Write-Host "  tela 引擎有新版：当前 v$Current，可更新到 $Latest" -ForegroundColor Yellow
    if ([version]($Latest.TrimStart("v")) -gt [version]($TestedEngineVersion.TrimStart("v"))) {
        Write-Host "  注意：$Latest 高于已实测版 $TestedEngineVersion，未经实测。" -ForegroundColor Yellow
    }
    Write-Host "  按 Y 更新（约 476MB，先备份旧引擎，失败自动恢复）" -ForegroundColor Yellow
    Write-Host "  按 N 或等待 30 秒：不更新，用现有引擎直接启动" -ForegroundColor Yellow
    Write-Host "==================================================" -ForegroundColor Yellow
    try {
        while ([Console]::KeyAvailable) { [void][Console]::ReadKey($true) }
        Start-Sleep -Milliseconds 500
        while ([Console]::KeyAvailable) { [void][Console]::ReadKey($true) }
        $deadline = (Get-Date).AddSeconds(30)
        while ((Get-Date) -lt $deadline) {
            if ([Console]::KeyAvailable) {
                $key = [Console]::ReadKey($true).KeyChar
                if ($key -match "^[Yy]$") { Write-Host "已选择：更新引擎。"; return $true }
                if ($key -match "^[Nn]$") { Write-Host "已选择：不更新，用现有引擎启动。"; return $false }
                # any other key (Enter, space, stray input): ignore, keep waiting
            }
            Start-Sleep -Milliseconds 200
        }
        Write-Host "30 秒无选择，默认不更新，用现有引擎启动。"
    } catch {
        Write-Host "非交互环境，默认不更新，用现有引擎启动。"
    }
    return $false
}

function Restore-EngineBackup {
    if ($script:EngineBackupDir -and (Test-Path -LiteralPath $script:EngineBackupDir)) {
        Write-Host "正在恢复旧引擎备份..." -ForegroundColor Yellow
        $binDir = Join-Path $RootDir "bin"
        if (Test-Path -LiteralPath $binDir) { Remove-Item -LiteralPath $binDir -Recurse -Force -ErrorAction SilentlyContinue }
        Move-Item -LiteralPath $script:EngineBackupDir -Destination $binDir -Force
        $script:EngineBackupDir = ""
        return (Test-Path -LiteralPath (Join-Path $binDir "tela.exe") -PathType Leaf)
    }
    return $false
}

function Install-Engine {
    $exe = Join-Path $RootDir "bin\tela.exe"
    if (Test-Path -LiteralPath $exe -PathType Leaf) {
        $want = [version]($EngineVersion.TrimStart("v"))
        $marker = Join-Path $RootDir "bin\.tela-version"
        $cur = $null
        if (Test-Path -LiteralPath $marker) {
            try { $cur = [version]((Get-Content -LiteralPath $marker -Raw).Trim().TrimStart("v")) } catch {}
        }
        if (-not $cur) {
            $cur = Get-EngineVersion $exe
            if ($cur) {
                try { Set-Content -LiteralPath $marker -Value "v$cur" -Encoding ASCII } catch {}
            }
        }
        if (-not $cur) {
            # Probe failed and no marker: keep the existing engine instead of
            # re-downloading several hundred MB on a guess. Stamp the marker
            # with the target version so this does not repeat every launch.
            Write-Host "tela 引擎已存在（版本探测无结果），直接使用，不重新下载。" -ForegroundColor Yellow
            try { Set-Content -LiteralPath $marker -Value $EngineVersion -Encoding ASCII } catch {}
            return $true
        } elseif ($cur -ge $want) {
            Write-Host "tela 引擎版本 v$cur，已是最新。" -ForegroundColor Green
            return $true
        } else {
            if (-not (Confirm-EngineUpdate "$cur" $EngineVersion)) {
                Write-Host "tela 引擎保持 v$cur，直接启动。" -ForegroundColor Green
                return $true
            }
            Write-Host "tela 引擎当前 v$cur，正在升级到 $EngineVersion..." -ForegroundColor Yellow
            $script:EngineBackupDir = Join-Path $RootDir "bin.bak-$cur"
            if (Test-Path -LiteralPath $script:EngineBackupDir) {
                Remove-Item -LiteralPath $script:EngineBackupDir -Recurse -Force -ErrorAction SilentlyContinue
            }
            Copy-Item -LiteralPath (Join-Path $RootDir "bin") -Destination $script:EngineBackupDir -Recurse -Force
            Write-Host "旧引擎已备份到 bin.bak-$cur，更新失败会自动恢复。"
        }
        # fall through to download; existing-engine reuse is skipped below
        $script:SkipEngineReuse = $true
    }
    if (-not $script:SkipEngineReuse -and -not (Test-Path -LiteralPath $exe -PathType Leaf) -and
        (Test-Path -LiteralPath (Join-Path $RootDir "bin") -PathType Container)) {
        Write-Host "检测到 bin 文件夹为空/引擎缺失，正在自动修复（下载官方 tela 引擎）..." -ForegroundColor Yellow
    }

    $existing = ""
    if (-not $script:SkipEngineReuse) { $existing = Find-ExistingEngine }
    if ($existing) {
        Write-Step "找到你已经下载好的 tela 引擎：$existing"
        Write-Host "直接复用，不再重新下载。"
        if (Copy-EngineFrom $existing) { return $true }
        Write-Host "复用失败，改走下载。" -ForegroundColor Yellow
    }

    $cuda = Get-CudaBuild
    $zipName = "tela-windows-x86_64-$cuda.zip"
    Write-Step "没找到现成的 tela 引擎，正在下载 $EngineVersion（$cuda）..."

    $zipPath = Join-Path $RootDir $zipName
    if (-not (Test-Path -LiteralPath $zipPath -PathType Leaf)) {
        $zipPath = Join-Path $env:TEMP $zipName
        $url = "https://github.com/sfumato-ai/tela/releases/download/$EngineVersion/$zipName"
        $downloaded = $false
        # 1) official GitHub release
        try {
            Write-Host "下载（官方源）：$url"
            Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $zipPath -TimeoutSec 1800
            if ((Test-Path -LiteralPath $zipPath) -and ((Get-Item -LiteralPath $zipPath).Length -gt 1MB)) {
                $downloaded = $true
            }
        } catch {
            Write-Host "官方源失败，换国内源..." -ForegroundColor Yellow
        }
        # 2) Gitee split volumes (cu134 only; cu128 falls through to mirrors)
        if (-not $downloaded -and $cuda -eq "cu134" -and $EngineVersion -eq $GiteeEngineSplitVersion) {
            $downloaded = Get-EngineFromGiteeSplit $zipPath
        }
        # 3) gh mirrors
        $engineUrls = @("https://ghfast.top/$url", "https://gh-proxy.com/$url")
        foreach ($tryUrl in $engineUrls) {
            if ($downloaded) { break }
            Write-Host "下载：$tryUrl"
            try {
                Invoke-WebRequest -UseBasicParsing -Uri $tryUrl -OutFile $zipPath -TimeoutSec 1800
                if ((Test-Path -LiteralPath $zipPath) -and ((Get-Item -LiteralPath $zipPath).Length -gt 1MB)) {
                    $downloaded = $true
                    break
                }
            } catch {
                Write-Host "这个下载源失败，换下一个..." -ForegroundColor Yellow
            }
        }
        if (-not $downloaded) {
            Write-Host "引擎下载失败（直连和镜像都失败）。" -ForegroundColor Red
            if (Restore-EngineBackup) {
                Write-Host "已恢复旧引擎，继续启动。" -ForegroundColor Yellow
                return $true
            }
            Write-Host "可以手动下载 $zipName 放到本文件夹后重新双击启动脚本：$url" -ForegroundColor Yellow
            return $false
        }
    }

    $extractDir = Join-Path $env:TEMP ("tela-engine-" + [Guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Force -Path $extractDir | Out-Null
    try {
        Expand-Archive -LiteralPath $zipPath -DestinationPath $extractDir -Force
        $found = Get-ChildItem -LiteralPath $extractDir -Recurse -File -Filter "tela.exe" -ErrorAction SilentlyContinue |
            Where-Object { (Split-Path -Leaf (Split-Path -Parent $_.FullName)) -eq "bin" } |
            Select-Object -First 1
        if (-not $found) {
            Write-Host "引擎压缩包里没找到 bin\tela.exe。" -ForegroundColor Red
            if (Restore-EngineBackup) { return $true }
            return $false
        }
        $engineRoot = Split-Path -Parent (Split-Path -Parent $found.FullName)
        $protected = @("studio", "run_tela.py", "Install-And-Start.ps1", "tela_launcher_config.json", "studio_config.json")
        foreach ($item in (Get-ChildItem -LiteralPath $engineRoot -Force)) {
            if ($protected -contains $item.Name) { continue }
            Copy-Item -LiteralPath $item.FullName -Destination $RootDir -Recurse -Force
        }
    } finally {
        Remove-Item -LiteralPath $extractDir -Recurse -Force -ErrorAction SilentlyContinue
    }
    if (Test-Path -LiteralPath $exe -PathType Leaf) {
        $newVer = Get-EngineVersion $exe
        if ($script:EngineBackupDir -and $newVer -and ($newVer -lt [version]($EngineVersion.TrimStart("v")))) {
            Write-Host "更新后引擎版本 v$newVer 低于目标 $EngineVersion，恢复旧引擎。" -ForegroundColor Red
            if (Restore-EngineBackup) { return $true }
            return $false
        }
        Set-Content -LiteralPath (Join-Path $RootDir "bin\.tela-version") -Value $EngineVersion -Encoding ASCII
        if ($script:EngineBackupDir -and (Test-Path -LiteralPath $script:EngineBackupDir)) {
            Remove-Item -LiteralPath $script:EngineBackupDir -Recurse -Force -ErrorAction SilentlyContinue
            $script:EngineBackupDir = ""
            Write-Host "引擎更新完成并校验通过，旧引擎备份已清理。" -ForegroundColor Green
        }
        return $true
    }
    if (Restore-EngineBackup) { return $true }
    return $false
}

function Test-Python([string]$Exe) {
    if (-not $Exe -or -not (Test-Path -LiteralPath $Exe -PathType Leaf)) { return $false }
    try {
        $out = & $Exe -c "import sys; print('PY_OK' if sys.version_info >= (3, 9) else 'OLD')" 2>$null
        return ($LASTEXITCODE -eq 0 -and ($out -join "") -match "PY_OK")
    } catch { return $false }
}

function Test-PythonDeps([string]$Exe) {
    try {
        & $Exe -c "import fastapi, uvicorn, multipart, requests" 2>$null
        return ($LASTEXITCODE -eq 0)
    } catch { return $false }
}

function Install-PortablePython {
    Write-Step "没找到可用的 Python，正在下载便携版 Python 3.12（只需第一次）..."
    $pyDir = Join-Path $RootDir "python_embeded"
    New-Item -ItemType Directory -Force -Path $pyDir | Out-Null
    $zip = Join-Path $env:TEMP "tela_python312_embed.zip"
    $ok = $false
    foreach ($url in @(
        "https://mirrors.huaweicloud.com/python/3.12.8/python-3.12.8-embed-amd64.zip",
        "https://www.python.org/ftp/python/3.12.8/python-3.12.8-embed-amd64.zip"
    )) {
        try {
            Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $zip -TimeoutSec 300
            if ((Test-Path $zip) -and ((Get-Item $zip).Length -gt 5000000)) { $ok = $true; break }
        } catch {}
    }
    if (-not $ok) { return "" }
    Expand-Archive -LiteralPath $zip -DestinationPath $pyDir -Force
    "python312.zip`r`n.`r`n..`r`nLib\site-packages`r`nimport site`r`n" |
        Set-Content -LiteralPath (Join-Path $pyDir "python312._pth") -Encoding ASCII
    $exe = Join-Path $pyDir "python.exe"
    $getPip = Join-Path $env:TEMP "tela_get_pip.py"
    foreach ($url in @("https://mirrors.aliyun.com/pypi/get-pip.py", "https://bootstrap.pypa.io/get-pip.py")) {
        try {
            Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $getPip -TimeoutSec 120 -ErrorAction Stop
            break
        } catch {}
    }
    if (Test-Path -LiteralPath $getPip -PathType Leaf) {
        & $exe $getPip -i https://pypi.tuna.tsinghua.edu.cn/simple --no-warn-script-location | Out-Host
        if ($LASTEXITCODE -ne 0) { & $exe $getPip --no-warn-script-location | Out-Host }
    }
    if (Test-Python $exe) { return $exe }
    return ""
}

function Find-Python([string]$ModelsDir) {
    $candidates = New-Object System.Collections.Generic.List[string]
    $candidates.Add((Join-Path $RootDir "python_embeded\python.exe"))
    $candidates.Add((Join-Path $RootDir ".venv\Scripts\python.exe"))
    $candidates.Add((Join-Path $RootDir "venv\Scripts\python.exe"))
    $pyLauncher = Get-Command "py.exe" -ErrorAction SilentlyContinue
    if ($pyLauncher) {
        try {
            $resolved = (& $pyLauncher.Source -3 -c "import sys; print(sys.executable)" 2>$null | Select-Object -First 1)
            if ($resolved) { $candidates.Add($resolved.Trim()) }
        } catch {}
    }
    foreach ($name in @("python.exe", "python3.exe")) {
        foreach ($cmd in (Get-Command $name -All -ErrorAction SilentlyContinue)) {
            $candidates.Add($cmd.Source)
        }
    }
    if ($ModelsDir) {
        $comfyDir = Split-Path -Parent $ModelsDir
        $portableDir = Split-Path -Parent $comfyDir
        if ($portableDir) { $candidates.Add((Join-Path $portableDir "python_embeded\python.exe")) }
        if ($comfyDir) { $candidates.Add((Join-Path $comfyDir "python_embeded\python.exe")) }
    }
    $firstWorking = ""
    $seen = @{}
    foreach ($cand in $candidates) {
        if (-not $cand) { continue }
        $key = $cand.ToLower()
        if ($seen.ContainsKey($key)) { continue }
        $seen[$key] = $true
        if (Test-Python $cand) {
            if (-not $firstWorking) { $firstWorking = $cand }
            if (Test-PythonDeps $cand) { return $cand }
        }
    }
    if ($firstWorking) { return $firstWorking }
    return (Install-PortablePython)
}

function Ensure-PythonDeps([string]$PythonExe) {
    if (Test-PythonDeps $PythonExe) { return $true }
    Write-Step "正在安装 Tela Studio 界面依赖（只需第一次）..."
    & $PythonExe -m pip --version >$null 2>$null
    if ($LASTEXITCODE -ne 0) { & $PythonExe -m ensurepip --upgrade }
    & $PythonExe -m pip install fastapi uvicorn python-multipart requests -i https://pypi.tuna.tsinghua.edu.cn/simple --no-warn-script-location
    if ($LASTEXITCODE -ne 0) {
        Write-Host "镜像源安装失败，改用官方 PyPI 重试..." -ForegroundColor Yellow
        & $PythonExe -m pip install fastapi uvicorn python-multipart requests --no-warn-script-location
    }
    return (Test-PythonDeps $PythonExe)
}

function Update-StudioConfig([string]$ModelsDir) {
    $configFile = Join-Path $RootDir "studio_config.json"
    $cfg = $null
    if (Test-Path -LiteralPath $configFile -PathType Leaf) {
        try { $cfg = Get-Content -LiteralPath $configFile -Raw -Encoding UTF8 | ConvertFrom-Json } catch {}
    }
    if ($null -eq $cfg) { $cfg = New-Object PSObject }
    $oldModels = ""
    if ($cfg.PSObject.Properties.Name -contains "models_dir") { $oldModels = [string]$cfg.models_dir }
    if ($oldModels -ne $ModelsDir -and (Test-Path -LiteralPath $configFile -PathType Leaf)) {
        $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
        Copy-Item -LiteralPath $configFile -Destination "$configFile.bak-$stamp" -Force
        Write-Host "已备份原配置：studio_config.json.bak-$stamp" -ForegroundColor DarkGray
    }
    $cfg | Add-Member -NotePropertyName "models_dir" -NotePropertyValue $ModelsDir -Force
    $cfg | Add-Member -NotePropertyName "onboarding_done" -NotePropertyValue $true -Force
    $cfg | Add-Member -NotePropertyName "user_mode" -NotePropertyValue "comfyui" -Force
    $cfg | Add-Member -NotePropertyName "comfyui_fallback" -NotePropertyValue $true -Force
    if (-not ($cfg.PSObject.Properties.Name -contains "extra_models_dirs")) {
        $cfg | Add-Member -NotePropertyName "extra_models_dirs" -NotePropertyValue @() -Force
    }
    # Only rewrite when something actually changed; a PowerShell JSON
    # round-trip every startup risks mangling saved LLM profiles/keys.
    $needWrite = ($oldModels -ne $ModelsDir) -or -not (Test-Path -LiteralPath $configFile -PathType Leaf) -or ($cfg.onboarding_done -ne $true)
    if ($needWrite) {
        $cfg | ConvertTo-Json -Depth 20 | Set-Content -LiteralPath $configFile -Encoding UTF8
    }
}

function Resolve-OldInstance {
    # An old instance still holding 17860 would keep serving the old UI and
    # block the new one from starting. This check must run AFTER the
    # auto-update, never before it (previously it exited before updating,
    # so the window flashed and the UI stayed old forever).
    $running = $false
    try {
        $resp = Invoke-WebRequest -UseBasicParsing -Uri "http://127.0.0.1:17860/" -TimeoutSec 2 -ErrorAction Stop
        if ($resp.Content -match "(?i)tela") { $running = $true }
    } catch {}
    if (-not $running) { return }
    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Yellow
    Write-Host "检测到旧的 Tela 还在运行（占用 17860 端口）。" -ForegroundColor Yellow
    Write-Host "不关掉它，新版本不会生效，你打开的还是旧界面。" -ForegroundColor Yellow
    Write-Host "==================================================" -ForegroundColor Yellow
    $ans = Read-Host "直接按回车关闭旧实例并用新版本启动；输入 N 打开旧界面退出"
    if ($ans -match "^[Nn]$") {
        Start-Process "http://127.0.0.1:17860/"
        exit 0
    }
    $killed = $false
    try {
        $conns = Get-NetTCPConnection -LocalPort 17860 -State Listen -ErrorAction Stop
        foreach ($pidToKill in ($conns.OwningProcess | Select-Object -Unique)) {
            if ($pidToKill -and $pidToKill -ne $PID) {
                Stop-Process -Id $pidToKill -Force -ErrorAction Stop
                $killed = $true
            }
        }
    } catch {}
    if ($killed) {
        Start-Sleep -Seconds 2
        Write-Host "旧实例已关闭，继续用新版本启动。" -ForegroundColor Green
    } else {
        Write-Host "没能自动关闭旧实例。请手动关掉旧的 Tela 黑色窗口后重新双击脚本。" -ForegroundColor Red
        Pause-Exit 1
    }
}


Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  Tela Studio 一键安装并启动（不启动 ComfyUI，只读取它的模型）" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan

function New-DesktopShortcut {
    # 桌面「Tela Studio」文件夹：各快捷方式对应各自 bat 真实功能
    try {
        $icon = Join-Path $RootDir "tela-icon.ico"
        if (-not (Test-Path $icon)) {
            try { Invoke-WebRequest -Uri "https://gitee.com/mstzle/Tela-Studio-web/raw/master/tela-icon.ico" -OutFile $icon -UseBasicParsing -TimeoutSec 20 } catch {}
        }
        $desktop = [Environment]::GetFolderPath("Desktop")
        $folder = Join-Path $desktop "Tela Studio"
        New-Item -ItemType Directory -Force -Path $folder | Out-Null
        foreach ($bat in (Get-ChildItem -Path $RootDir -Filter "*.bat")) {
            foreach ($dir in @($desktop, $RootDir)) {
                $extra = Join-Path $dir ([IO.Path]::GetFileNameWithoutExtension($bat.Name) + ".lnk")
                if (Test-Path $extra) { Remove-Item $extra -Force -ErrorAction SilentlyContinue }
            }
        }
        $shell = New-Object -ComObject WScript.Shell
        foreach ($bat in (Get-ChildItem -Path $RootDir -Filter "*.bat")) {
            $name = [IO.Path]::GetFileNameWithoutExtension($bat.Name)
            $lnk = $shell.CreateShortcut((Join-Path $folder "$name.lnk"))
            $lnk.TargetPath = $bat.FullName
            $lnk.WorkingDirectory = $RootDir
            if (Test-Path $icon) { $lnk.IconLocation = "$icon,0" }
            $lnk.Description = "Tela Studio - $name"
            $lnk.Save()
        }
        Write-Host "桌面文件夹「Tela Studio」快捷方式已更新。"
    } catch {
        Write-Host "快捷方式生成失败，不影响启动：$($_.Exception.Message)"
    }
}
New-DesktopShortcut
if ($NoUpdate) { $script:UpdateChoice = 4; Write-Host "直接启动（不更新）" } else { $script:UpdateChoice = Ask-UpdateChoice }
Backup-Config
if ($script:UpdateChoice -in @(1, 2)) {
    Update-FromGitHub
} else {
    Write-Host "按选择跳过 UI 更新。"
}
Resolve-OldInstance
$EngineVersion = Resolve-LatestEngineVersion

if (-not (Install-Engine)) {
    Restore-ConfigIfLost
    Write-Host "tela 引擎准备失败，已停止。" -ForegroundColor Red
    Pause-Exit 1
}
Restore-ConfigIfLost
Write-Host "tela 引擎：bin\tela.exe 已就绪" -ForegroundColor Green

$ModelsDir = ""
if (-not $ResetPaths -and (Test-Path -LiteralPath $LauncherConfigFile -PathType Leaf)) {
    try {
        $saved = Get-Content -LiteralPath $LauncherConfigFile -Raw -Encoding UTF8 | ConvertFrom-Json
        $ModelsDir = Resolve-ModelsDir ([string]$saved.comfyui_models)
    } catch {}
}
if ((Get-H3ModelScore $ModelsDir) -lt 0) {
    if ($ModelsDir) {
        Write-Host "配置里的旧模型路径已失效（拷贝目录/换盘）：$ModelsDir，重新判断。" -ForegroundColor Yellow
    }
    if ($ResetPaths) {
        Write-Step "请选择 ComfyUI 文件夹（或直接选 ComfyUI\models 文件夹），取消则组建 Tela 自己的 models"
        $picked = Pick-Folder "选择 ComfyUI 文件夹或 ComfyUI\models 文件夹" (Split-Path -Parent $RootDir)
        if ($picked) {
            $ModelsDir = Test-ModelsDirInput $picked
        }
        if (-not $ModelsDir -or (Get-H3ModelScore $ModelsDir) -lt 0) {
            $ModelsDir = Resolve-ModelsDirInteractive
        }
    } else {
        $ModelsDir = Resolve-ModelsDirInteractive
    }
}
if (-not (Test-Path -LiteralPath $ModelsDir -PathType Container)) {
    Write-Host "找不到模型目录：$ModelsDir" -ForegroundColor Red
    Pause-Exit 1
}
[ordered]@{ comfyui_models = $ModelsDir } | ConvertTo-Json |
    Set-Content -LiteralPath $LauncherConfigFile -Encoding UTF8

Write-Host ""
Write-Host "模型目录：$ModelsDir（只读使用，不启动 ComfyUI）" -ForegroundColor Green
if ((Get-H3ModelScore $ModelsDir) -le 4) {
    Write-Host "提醒：这个目录里没扫到明显的 MiniMax-H3 模型文件，启动后请在「模型管家」里确认或下载。" -ForegroundColor Yellow
}

Update-StudioConfig $ModelsDir

$PythonExe = Find-Python $ModelsDir
if (-not $PythonExe) {
    Write-Host "找不到 Python，也没能下载便携版，请检查网络后重试。" -ForegroundColor Red
    Pause-Exit 1
}
Write-Host "Python：$PythonExe" -ForegroundColor Green
if (-not (Ensure-PythonDeps $PythonExe)) {
    Write-Host "界面依赖安装失败，请检查网络后重试。" -ForegroundColor Red
    Pause-Exit 1
}

if (-not (Get-Command "ffmpeg.exe" -ErrorAction SilentlyContinue)) {
    Write-Host "提醒：系统 PATH 里没找到 ffmpeg，生成视频可能受影响；可在 Tela 的「模型管家」里补齐。" -ForegroundColor Yellow
}

$env:TELA_MODELS = $ModelsDir
$env:COMFYUI_MODELS = $ModelsDir
$env:PYTHONPATH = $RootDir
$env:TELA_ROOT_DIR = $RootDir
$env:TELA_PORT = "17860"
$env:CUDA_DEVICE_ORDER = "PCI_BUS_ID"

Write-Step "正在启动 Tela Studio，浏览器会自动打开 http://127.0.0.1:17860/"
Write-Host "使用期间请保持这个黑色窗口开启；要停止就按 Ctrl+C 或关闭窗口。" -ForegroundColor Yellow
Write-Host ""

Set-Location -LiteralPath $RootDir
& $PythonExe (Join-Path $RootDir "run_tela.py")
$code = $LASTEXITCODE
if ($code -ne 0) {
    Write-Host ""
    Write-Host "Tela Studio 已退出，代码：$code" -ForegroundColor Red
    Pause-Exit $code
}
exit 0
