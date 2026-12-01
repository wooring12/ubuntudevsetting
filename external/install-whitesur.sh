#!/usr/bin/env bash
# WhiteSur 맥 스타일 테마·아이콘·배경화면을 공식 GitHub에서 임시 클론해 사용자 영역에 설치하고 원본을 지운다.
set -euo pipefail

WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT

echo "[whitesur] 1/3 WhiteSur GTK 다크 테마 설치..."
git clone --depth=1 https://github.com/vinceliuice/WhiteSur-gtk-theme.git "$WORKDIR/gtk"
(cd "$WORKDIR/gtk" && ./install.sh -c Dark -l)

echo "[whitesur] 2/3 WhiteSur 아이콘 테마 설치..."
git clone --depth=1 https://github.com/vinceliuice/WhiteSur-icon-theme.git "$WORKDIR/icons"
(cd "$WORKDIR/icons" && ./install.sh)

echo "[whitesur] 3/3 WhiteSur 배경화면 설치..."
git clone --depth=1 https://github.com/vinceliuice/WhiteSur-wallpapers.git "$WORKDIR/wallpapers"
(cd "$WORKDIR/wallpapers" && ./install-wallpapers.sh)

echo "[whitesur] 완료 (임시 클론 폴더 자동 삭제됨)."
