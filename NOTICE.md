# NOTICE

This repository is an unofficial community packaging of upstream projects.
It exists only to make the upstream software easier to install and use
(one-click start, auto-update, and model-download scripts, plus a beginner
tutorial). It is not the original software and is not affiliated with or
endorsed by the upstream authors.

## Upstream projects and licenses

- UI: Tela-H3-Studio — https://github.com/panxxpan/Tela-H3-Studio
  Copyright (c) 2026 Shawll (panxxpan).
  Licensed under the Source-Available Community License, Version 1.0.
  The full license text is retained in [LICENSE](LICENSE) in this repository.
  Free use/copy/modify/redistribute for individuals (personal, hobbyist, or
  non-commercial), accredited academic/non-profit institutions, and legal
  entities below USD $1,000,000 in both annual gross revenue and cumulative
  external funding. Redistribution must retain the license and copyright
  notices, indicate modifications, and remain subject to the same license.
  Commercial use at or above the threshold requires a separate commercial
  license from the licensor.

- Engine: tela — https://github.com/sfumato-ai/tela
  Copyright © 2026 ScrapeGraphAI Inc. (d/b/a Sfumato AI).
  Licensed under the Business Source License 1.1 (see upstream repository).
  The engine binary is NOT included in this repository or its release
  packages; the one-click scripts download the latest engine release
  directly from the upstream project at first run.

- AI model weights (MiniMax-H3, Qwen3-VL, VAEs, LoRAs, etc.), NVIDIA CUDA
  runtime libraries, and FFmpeg are not included and remain subject to
  their respective licenses.

## Modifications in this repository

All changes relative to the upstream UI are recorded in
[CHANGES.md](CHANGES.md). In summary: one-click install/start/update
scripts for Windows/Linux/macOS/Docker, per-project model filtering with
hardware recommendations, stage-top model selectors, full ComfyUI model
directory scanning, package-local default model directory with standard
subdirectories, beginner tutorial, and related UI wording.

## No warranty

The software is provided "AS IS", without warranty of any kind, as stated
in the upstream licenses.
