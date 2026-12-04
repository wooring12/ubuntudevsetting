#!/usr/bin/env bash
# macOS 스타일 키배열(keyd + CapsLock 한영 + GNOME 45~51 창 감지 확장)에 필요한 사용자 GNOME 설정 적용
set -euo pipefail

if ! command -v gsettings >/dev/null 2>&1; then
  echo "[건너뜀] gsettings 를 찾을 수 없습니다 (GNOME 환경 아님)."
  exit 0
fi

echo "[mac-keys] GNOME 단축키 및 CapsLock 한영 XKB 옵션 적용..."
gsettings set org.gnome.desktop.wm.keybindings activate-window-menu "[]" || true
gsettings set org.gnome.mutter overlay-key "''" || true
gsettings set org.gnome.shell.keybindings toggle-overview "['<Alt>space']" || true
gsettings set org.gnome.desktop.wm.keybindings toggle-fullscreen "['<Control><Alt><Super>f']" || true
gsettings set org.gnome.desktop.input-sources xkb-options "['custom:caps_hangul']" || true

echo "[mac-keys] GNOME Shell keyd 창 감지 확장 활성화..."
if command -v python3 >/dev/null 2>&1; then
  python3 - <<'PY' || true
import ast, subprocess
cur = subprocess.check_output(
    ["gsettings", "get", "org.gnome.shell", "enabled-extensions"], text=True
).strip()
exts = ast.literal_eval(cur) if cur.startswith("[") else []
if "keyd" not in exts:
    exts.append("keyd")
    val = "[" + ", ".join(f"'{e}'" for e in exts) + "]"
    subprocess.check_call(["gsettings", "set", "org.gnome.shell", "enabled-extensions", val])
subprocess.check_call(["gsettings", "set", "org.gnome.shell", "disable-user-extensions", "false"])
PY
fi

echo "[mac-keys] 사용자 GNOME 설정 적용 완료."
