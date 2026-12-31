#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
root="$PWD"
for tool in git xcodebuild pod python3; do
  command -v "$tool" >/dev/null || { echo "请先安装 $tool" >&2; exit 1; }
done
[[ "$(uname -s)" == Darwin && "$(uname -m)" == arm64 ]] || {
  echo "请在 Apple 芯片 Mac 的原生终端运行。" >&2
  exit 1
}

# Keep the patched SDK and packages isolated from other Flutter projects.
revision=fd84ba6db81a704a5cc59ea539c3ecc244c930b3
key=$(cat patches/*/*.patch | shasum -a 256 | cut -c1-16)
cache="$HOME/Library/Caches/PiliPlusPadMac/3.50.4-$key"
export FLUTTER_ROOT="$cache/flutter"
export PUB_CACHE="$cache/pub-cache"
export PATH="$FLUTTER_ROOT/bin:$PATH"
mkdir -p "$cache"
if [[ ! -d "$FLUTTER_ROOT/.git" ]]; then
  git clone --depth 1 --branch 3.50.4 https://github.com/flutter/flutter.git "$FLUTTER_ROOT"
fi
[[ "$(git -C "$FLUTTER_ROOT" rev-parse HEAD)" == "$revision" ]] || {
  echo "Flutter 版本与补丁不匹配。" >&2
  exit 1
}

apply_patches() {
  local name="$1" target="$2" file
  for file in "$root/patches/$name/"*.patch; do
    local marker="$target/.padmac-${file##*/}"
    [[ -f "$marker" ]] && continue
    git -C "$target" apply --whitespace=nowarn "$file"
    touch "$marker"
  done
}

apply_patches flutter "$FLUTTER_ROOT"
flutter pub get
for name in material_ui cupertino_ui; do
  dir=$(python3 - "$name" <<'PY'
import json, sys
from urllib.parse import unquote, urlparse
with open('.dart_tool/package_config.json') as f:
    dep = next(p for p in json.load(f)['packages'] if p['name'] == sys.argv[1])
url = urlparse(dep['rootUri'])
if url.scheme != 'file':
    sys.exit('Expected a cached package')
print(unquote(url.path))
PY
  )
  [[ "$dir" == "$PUB_CACHE/"* ]] || exit 1
  apply_patches "$name" "$dir"
done

version=$(awk '/^version:/ {print $2}' pubspec.yaml)
flutter build macos --release --no-pub \
  --dart-define="pili.name=${version%+*}" --dart-define="pili.code=${version#*+}" \
  --dart-define="pili.time=$(date +%s)" --dart-define="pili.hash=$(git rev-parse HEAD 2>/dev/null || echo local)"
