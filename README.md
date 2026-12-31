# PiliPlus for OPPO Pad Mini Mac

## 安装

在 Apple 芯片 Mac 上安装并首次打开 Xcode，准备好 CocoaPods、Git 和 Python 3。在终端运行以下命令。

```sh
git clone https://github.com/zhzipu/piliplus-for-oppo-pad-mini-mac.git
cd piliplus-for-oppo-pad-mini-mac
./build.sh
```

首次构建会联网下载 Flutter 3.50.4 和依赖，在独立缓存中应用补丁。构建完成后，将 `build/macos/Build/Products/Release/PiliPlus.app` 拖入「应用程序」后打开。

## 上游

基于 [bggRGjQaUbCoE/PiliPlus 2.2.2](https://github.com/bggRGjQaUbCoE/PiliPlus/commit/948adfe5bddb566b1e4c3edebd8ae926882aa534) 修改，沿用 [GPL-3.0](LICENSE)。本仓库保留 macOS 工程、共享 Dart 源码及触屏适配，版本为 `2.2.3+5766`。构建补丁适用于 [Flutter 3.50.4](https://github.com/flutter/flutter/tree/3.50.4)。
