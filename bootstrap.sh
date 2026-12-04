#!/usr/bin/env bash
# ubuntudevsetting — 직접 만든 우분투 데스크톱·터미널 표준 설정 배포 스크립트
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=0
DO_SHELL=0
DO_VIEWER=0
DO_TOPBAR=0
DO_DESKTOP=0
DO_STATUSBAR=0
DO_MAC_KEYS=0
DO_HARDWARE=0
DO_EXT_TOOLS=0
DO_WHITESUR=0

usage() {
  cat <<'EOF'
사용법: ./bootstrap.sh [옵션...]

기본 모듈 (자체 설정 배포):
  --all            하드웨어·WhiteSur를 제외한 표준 데스크톱·터미널 설정 일괄 적용
  --shell          Zsh 고속 설정 · Starship 알약 프롬프트 · Tux 배너 · lsd 설정
  --viewer         만능 파일 뷰어(fview) + Yazi 탐색기 설정
  --topbar         상단바 실시간 RunCat CPU & 도커 리모컨 서비스 등록
  --desktop        맥 스타일 하단 중앙 독 · 다크모드 · D2Coding 폰트 · 한글 입력기 적용
  --statusbar      AI 코딩 CLI(AGY · Claude) 하단 상태줄 스크립트 배치

선택 모듈:
  --mac-keys       macOS 스타일 키배열(keyd 앱별 분기 · CapsLock 한영 · GNOME 45~51 확장)
  --hardware       AULA 키보드 유선 멈춤 우회 데몬 + 오디오 절전 노이즈 패치 안내
  --external-tools 외부 오픈소스 도구(starship, lsd, yazi, veet, D2Coding 등) 공식 설치
  --whitesur       외부 WhiteSur 맥 테마·아이콘·배경화면 임시 클론 설치

안전 옵션:
  --dry-run        실제 파일을 바꾸지 않고 복사·실행 예정 내역만 출력
  -h, --help       도움말 출력
EOF
}

if [[ $# -eq 0 ]]; then
  usage
  exit 0
fi

while [[ $# -gt 0 ]]; do
  case "$1" in
    --all)
      DO_SHELL=1; DO_VIEWER=1; DO_TOPBAR=1; DO_DESKTOP=1; DO_STATUSBAR=1 ;;
    --shell)          DO_SHELL=1 ;;
    --viewer)         DO_VIEWER=1 ;;
    --topbar)         DO_TOPBAR=1 ;;
    --desktop)        DO_DESKTOP=1 ;;
    --statusbar)      DO_STATUSBAR=1 ;;
    --mac-keys)       DO_MAC_KEYS=1 ;;
    --hardware)       DO_HARDWARE=1 ;;
    --external-tools) DO_EXT_TOOLS=1 ;;
    --whitesur)       DO_WHITESUR=1 ;;
    --dry-run)        DRY_RUN=1 ;;
    -h|--help)        usage; exit 0 ;;
    *) echo "[오류] 알 수 없는 옵션: $1" >&2; usage; exit 2 ;;
  esac
  shift
done

BACKUP_DIR="$HOME/.cache/ubuntudevsetting-backup/$(date +%Y%m%d-%H%M%S)"

deploy_file() {
  local src="$1" dst="$2" mode="${3:-0644}"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] install -m $mode ${src#"$ROOT"/} -> $dst"
    return 0
  fi
  mkdir -p "$(dirname "$dst")"
  if [[ -f "$dst" ]] && ! cmp -s "$src" "$dst"; then
    mkdir -p "$BACKUP_DIR"
    cp -a "$dst" "$BACKUP_DIR/$(basename "$dst").bak"
  fi
  install -m "$mode" "$src" "$dst"
  echo "[적용] $dst"
}

run_step() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] exec: $*"
  else
    "$@"
  fi
}

[[ "$DO_EXT_TOOLS" -eq 1 ]] && run_step bash "$ROOT/external/install-tools.sh"
[[ "$DO_WHITESUR" -eq 1 ]]  && run_step bash "$ROOT/external/install-whitesur.sh"

if [[ "$DO_SHELL" -eq 1 ]]; then
  deploy_file "$ROOT/shell/zshrc"          "$HOME/.zshrc"                   0644
  deploy_file "$ROOT/shell/starship.toml"  "$HOME/.config/starship.toml"    0644
  deploy_file "$ROOT/shell/tux-banner.zsh" "$HOME/.config/zsh/tux-banner.zsh" 0644
  deploy_file "$ROOT/shell/lsd-config.yaml" "$HOME/.config/lsd/config.yaml" 0644
  if [[ ! -f "$HOME/.secrets.zsh" && "$DRY_RUN" -eq 0 ]]; then
    umask 077
    cp "$ROOT/shell/secrets.zsh.example" "$HOME/.secrets.zsh"
    chmod 600 "$HOME/.secrets.zsh"
    echo "[생성] ~/.secrets.zsh (mode 600 빈 템플릿)"
  fi
fi

if [[ "$DO_VIEWER" -eq 1 ]]; then
  deploy_file "$ROOT/viewer/fview"             "$HOME/.local/bin/fview"             0755
  deploy_file "$ROOT/viewer/yazi/yazi.toml"    "$HOME/.config/yazi/yazi.toml"       0644
  deploy_file "$ROOT/viewer/yazi/keymap.toml"  "$HOME/.config/yazi/keymap.toml"     0644
  deploy_file "$ROOT/viewer/yazi/package.toml" "$HOME/.config/yazi/package.toml"    0644
fi

if [[ "$DO_TOPBAR" -eq 1 ]]; then
  deploy_file "$ROOT/topbar/topbar_monitors.py"             "$HOME/.local/share/topbar-monitors/topbar_monitors.py" 0755
  deploy_file "$ROOT/topbar/docker-topbar-symbolic.svg"     "$HOME/.local/share/topbar-monitors/icons/docker-topbar-symbolic.svg" 0644
  deploy_file "$ROOT/topbar/ubuntu-topbar-monitors.service" "$HOME/.config/systemd/user/ubuntu-topbar-monitors.service" 0644
  if [[ "$DRY_RUN" -eq 0 ]] && command -v systemctl >/dev/null 2>&1; then
    systemctl --user daemon-reload || true
    systemctl --user enable --now ubuntu-topbar-monitors.service || true
  fi
fi

if [[ "$DO_DESKTOP" -eq 1 ]]; then
  run_step bash "$ROOT/desktop/apply-gnome-settings.sh"
fi

if [[ "$DO_STATUSBAR" -eq 1 ]]; then
  deploy_file "$ROOT/statusbar/statusline-command.sh" "$HOME/.local/share/ubuntudevsetting/statusline-command.sh" 0755
fi

if [[ "$DO_MAC_KEYS" -eq 1 ]]; then
  deploy_file "$ROOT/mac-keys/keyd/app.conf"                            "$HOME/.config/keyd/app.conf"                                    0644
  deploy_file "$ROOT/mac-keys/xkb/symbols/custom"                       "$HOME/.config/xkb/symbols/custom"                               0644
  deploy_file "$ROOT/mac-keys/xkb/rules/evdev"                          "$HOME/.config/xkb/rules/evdev"                                  0644
  deploy_file "$ROOT/mac-keys/gnome-extension/keyd/metadata.json"       "$HOME/.local/share/gnome-shell/extensions/keyd/metadata.json"   0644
  deploy_file "$ROOT/mac-keys/gnome-extension/keyd/extension.js"        "$HOME/.local/share/gnome-shell/extensions/keyd/extension.js"    0644
  run_step bash "$ROOT/mac-keys/apply-mac-keys-user.sh"
  echo "[안내] 전역 키배열 데몬(keyd · keyd-application-mapper · wl-clipboard)은 아래 1줄로 설치·활성화하세요:"
  echo "  sudo '$ROOT/mac-keys/install-mac-keys.sh'"
  echo "[안내] 터미널 전용 Cmd+T/W/C/V 분기는 설치 후 1회 로그아웃·재로그인하면 활성화됩니다."
fi

if [[ "$DO_HARDWARE" -eq 1 ]]; then
  deploy_file "$ROOT/hardware/aula-hid-keepalive"         "$HOME/.local/bin/aula-hid-keepalive" 0755
  deploy_file "$ROOT/hardware/aula-hid-keepalive.service" "$HOME/.config/systemd/user/aula-hid-keepalive.service" 0644
  if [[ "$DRY_RUN" -eq 0 ]] && command -v systemctl >/dev/null 2>&1; then
    systemctl --user daemon-reload || true
    systemctl --user enable --now aula-hid-keepalive.service || true
  fi
  echo "[안내] 시스템 루트 규칙(키보드 WebHID · 오디오 절전 노이즈 방지)은 필요 시 아래 1줄을 실행하세요:"
  echo "  sudo cp '$ROOT/hardware/70-aula-hero68-air.rules' /etc/udev/rules.d/ && sudo cp '$ROOT/hardware/audio_disable_powersave.conf' /etc/modprobe.d/ && sudo udevadm control --reload-rules"
fi

echo "[완료] ubuntudevsetting 작업이 끝났습니다."
