#!/usr/bin/env bash
# 우분투 GNOME 데스크톱을 맥(Apple) 스타일 다크 환경 + 하단 중앙 독 + D2Coding 폰트로 설정한다.
set -euo pipefail

if ! command -v gsettings >/dev/null 2>&1; then
  echo "[건너뜀] gsettings 를 찾을 수 없습니다 (GNOME 환경 아님)."
  exit 0
fi

echo "[desktop] 다크 모드 · WhiteSur 테마 · D2Coding 글꼴 적용..."
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' || true
gsettings set org.gnome.desktop.interface gtk-theme 'WhiteSur-Dark' || true
gsettings set org.gnome.desktop.interface icon-theme 'WhiteSur-dark' || true
gsettings set org.gnome.desktop.interface monospace-font-name 'D2KodingLigature Nerd Font Mono 12' || true

echo "[desktop] 하단 중앙 맥 스타일 독(Ubuntu Dock / Dash-to-Dock) 적용..."
gsettings set org.gnome.shell.extensions.dash-to-dock dock-position 'BOTTOM' || true
gsettings set org.gnome.shell.extensions.dash-to-dock extend-height false || true
gsettings set org.gnome.shell.extensions.dash-to-dock dock-fixed false || true
gsettings set org.gnome.shell.extensions.dash-to-dock dash-max-icon-size 48 || true
gsettings set org.gnome.shell.extensions.dash-to-dock show-mounts false || true
gsettings set org.gnome.shell.extensions.dash-to-dock show-trash true || true

echo "[desktop] 한국어(Hangul) 입력기 등록 확인..."
gsettings set org.gnome.desktop.input-sources sources "[('xkb', 'kr+kr104'), ('ibus', 'hangul')]" || true

echo "[desktop] GNOME 데스크톱 설정 반영 완료."
