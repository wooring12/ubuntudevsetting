#!/usr/bin/env bash
# 외부 오픈소스 CLI 도구 · D2Coding Nerd Font · RunCat 아이콘을 공식 출처에서 내려받아 설치한다.
# 제3자 바이너리·테마 원본을 저장소에 포함하지 않기 위한 외부 설치 스크립트.
set -euo pipefail

mkdir -p "$HOME/.local/bin" "$HOME/.local/share/fonts" "$HOME/.local/share/topbar-monitors/icons"
ARCH="$(uname -m)"

echo "[external] 1) 기본 apt 유틸리티 점검 (zsh, tmux, fzf, zoxide, ripgrep, chafa, jq, curl, unzip)..."
if command -v apt-get >/dev/null 2>&1; then
  missing=()
  for pkg in zsh tmux fzf zoxide ripgrep chafa jq curl unzip pdftotext w3m pandoc sqlite3 python3-gi gir1.2-gtk-3.0; do
    dpkg -s "$pkg" >/dev/null 2>&1 || missing+=("$pkg")
  done
  if (( ${#missing[@]} > 0 )); then
    echo "  -> 미설치 apt 패키지 설치 (sudo 필요): ${missing[*]}"
    sudo apt-get update -qq && sudo apt-get install -y "${missing[@]}"
  fi
fi

install_gh_tar_bin() {
  local repo="$1" asset_regex="$2" bin_name="$3"
  if command -v "$bin_name" >/dev/null 2>&1; then
    echo "[external] ✓ $bin_name 이미 설치됨 ($(command -v "$bin_name"))"
    return 0
  fi
  echo "[external] ↓ $repo 에서 $bin_name 최신 배포본 다운로드 중..."
  local tmpdir url
  tmpdir="$(mktemp -d)"
  url="$(curl -fsSL "https://api.github.com/repos/$repo/releases/latest" \
    | jq -r --arg re "$asset_regex" '.assets[] | select(.name | test($re)) | .browser_download_url' | head -n 1)"
  if [[ -z "$url" || "$url" == "null" ]]; then
    echo "[경고] $repo 에셋 조회 실패 — 건너뜀"
    rm -rf "$tmpdir"
    return 0
  fi
  curl -fsSL "$url" -o "$tmpdir/pkg.archive"
  case "$url" in
    *.zip) unzip -q "$tmpdir/pkg.archive" -d "$tmpdir/out" ;;
    *)     mkdir -p "$tmpdir/out" && tar -xf "$tmpdir/pkg.archive" -C "$tmpdir/out" ;;
  esac
  local found
  found="$(find "$tmpdir/out" -type f \( -name "$bin_name" -o -name "${bin_name}-linux-*" \) | head -n 1)"
  if [[ -n "$found" ]]; then
    install -m 0755 "$found" "$HOME/.local/bin/$bin_name"
    echo "[external] ✓ $bin_name -> ~/.local/bin/$bin_name"
  fi
  rm -rf "$tmpdir"
}

if [[ "$ARCH" == "x86_64" ]]; then
  install_gh_tar_bin "starship/starship" "starship-x86_64-unknown-linux-gnu\\.tar\\.gz$" "starship"
  install_gh_tar_bin "lsd-rs/lsd"        "lsd-.*-x86_64-unknown-linux-gnu\\.tar\\.gz$"   "lsd"
  install_gh_tar_bin "sxyazi/yazi"       "yazi-x86_64-unknown-linux-gnu\\.zip$"          "yazi"
  install_gh_tar_bin "charmbracelet/glow" "glow_.*_Linux_x86_64\\.tar\\.gz$"             "glow"
  install_gh_tar_bin "swadhinbiswas/veet" "veet-.*-linux-amd64\\.tar\\.gz$"              "veet"
fi

# D2Coding Nerd Font
if ! ls "$HOME/.local/share/fonts"/D2Coding* >/dev/null 2>&1; then
  echo "[external] ↓ D2Coding Nerd Font 다운로드 중..."
  tmpdir="$(mktemp -d)"
  curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/D2Coding.zip" -o "$tmpdir/D2Coding.zip"
  unzip -q "$tmpdir/D2Coding.zip" -d "$HOME/.local/share/fonts/D2CodingNerdFont"
  fc-cache -f "$HOME/.local/share/fonts" >/dev/null 2>&1 || true
  rm -rf "$tmpdir"
fi

# RunCat 심볼릭 아이콘 6장 (win0err/gnome-runcat 공식 저장소)
RUNCAT_BASE="https://raw.githubusercontent.com/win0err/gnome-runcat/master/src/icons/runcat"
for f in runcat-0-symbolic.svg runcat-1-symbolic.svg runcat-2-symbolic.svg runcat-3-symbolic.svg runcat-4-symbolic.svg runcat-idle-symbolic.svg; do
  target="$HOME/.local/share/topbar-monitors/icons/$f"
  if [[ ! -s "$target" ]]; then
    curl -fsSL "$RUNCAT_BASE/$f" -o "$target" || true
  fi
done

# Yazi 플러그인 동기화 (piper)
if command -v ya >/dev/null 2>&1 && [[ -f "$HOME/.config/yazi/package.toml" ]]; then
  ya pkg install >/dev/null 2>&1 || true
fi

# Zsh 플러그인 2종 (이전 명령어 회색 자동 추천 · 실시간 문법 하이라이팅)
mkdir -p "$HOME/.local/share/zsh/plugins"
for repo in zsh-autosuggestions zsh-syntax-highlighting; do
  if [[ ! -f "$HOME/.local/share/zsh/plugins/$repo/$repo.zsh" ]]; then
    echo "[external] ↓ zsh-users/$repo 클론 중..."
    git clone --depth=1 "https://github.com/zsh-users/$repo.git" "$HOME/.local/share/zsh/plugins/$repo"
  fi
done

echo "[external] 외부 도구 점검·설치 완료."
