# PiliPlus for OPPO Pad Mini Mac

## 安装

### 使用 Codex 部署

在要安装应用的 Apple 芯片 Mac 上，用 Codex 打开一个空文件夹。使用 [Codex CLI](https://developers.openai.com/codex/cli/) 时，在该文件夹的终端里运行 `codex`。登录后，将下面整段文字发给 Codex。

```text
请在这台 Apple 芯片 Mac 上构建并安装 PiliPlus 触屏版。
1. 将以下仓库克隆到当前文件夹，阅读 README 和构建脚本。
   https://github.com/zhzipu/piliplus-for-oppo-pad-mini-mac.git
2. 检查 Xcode、Git、Python 3 和 CocoaPods，缺少依赖时先告诉我安装方案。
3. 进入仓库，运行 ./build.sh，让脚本在独立缓存中准备 Flutter 和补丁。
4. 检查 build/macos/Build/Products/Release/PiliPlus.app 的版本、签名和 ARM64 架构。
5. 验证通过后将生成的 PiliPlus.app 安装到 /Applications。
   遇到同名应用先询问我。打开安装好的应用，报告路径、版本和启动结果。
```

### 手动安装

在 Apple 芯片 Mac 上安装并首次打开 Xcode，准备好 CocoaPods、Git 和 Python 3。在终端运行以下命令。

```sh
git clone https://github.com/zhzipu/piliplus-for-oppo-pad-mini-mac.git
cd piliplus-for-oppo-pad-mini-mac
./build.sh
```

首次构建会联网下载 Flutter 3.50.4 和依赖，在独立缓存中应用补丁。构建完成后，将 `build/macos/Build/Products/Release/PiliPlus.app` 拖入「应用程序」后打开。

## 上游

基于 [bggRGjQaUbCoE/PiliPlus 2.2.2](https://github.com/bggRGjQaUbCoE/PiliPlus/commit/948adfe5bddb566b1e4c3edebd8ae926882aa534) 修改，沿用 [GPL-3.0](LICENSE)。本仓库保留 macOS 工程、共享 Dart 源码及触屏适配，版本为 `2.2.3+5766`。构建补丁适用于 [Flutter 3.50.4](https://github.com/flutter/flutter/tree/3.50.4)。
