#!/usr/bin/env bash
# macOS 스타일 전역 키배열(keyd + keyd-application-mapper + wl-clipboard) 시스템 설치 스크립트
set -euo pipefail

if [[ ${EUID} -ne 0 ]]; then
  echo "오류: sudo로 실행해야 합니다. 예: sudo $0" >&2
  exit 1
fi

TARGET_USER="${SUDO_USER:-}"
if [[ -z "${TARGET_USER}" || "${TARGET_USER}" == "root" ]]; then
  echo "오류: 일반 사용자 계정에서 sudo로 실행해 주세요." >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_CONF="${SCRIPT_DIR}/keyd/default.conf"
if [[ ! -f "${SRC_CONF}" ]]; then
  echo "오류: 설정 파일을 찾을 수 없습니다: ${SRC_CONF}" >&2
  exit 1
fi

PKGS=(keyd keyd-application-mapper wl-clipboard)
MISSING=()
for pkg in "${PKGS[@]}"; do
  if ! dpkg -s "${pkg}" >/dev/null 2>&1; then
    MISSING+=("${pkg}")
  fi
done

if [[ ${#MISSING[@]} -gt 0 ]]; then
  DEBIAN_FRONTEND=noninteractive apt-get install -y "${MISSING[@]}" || {
    apt-get update
    DEBIAN_FRONTEND=noninteractive apt-get install -y "${MISSING[@]}"
  }
fi

if command -v keyd.rvaiya >/dev/null 2>&1; then
  KEYD_BIN="keyd.rvaiya"
elif command -v keyd >/dev/null 2>&1; then
  KEYD_BIN="keyd"
else
  echo "오류: keyd 실행 파일을 찾지 못했습니다." >&2
  exit 1
fi

mkdir -p /etc/keyd
TMP_CONF="$(mktemp)"
cleanup() {
  rm -f -- "${TMP_CONF}"
}
trap cleanup EXIT

cp "${SRC_CONF}" "${TMP_CONF}"
if "${KEYD_BIN}" list-keys 2>/dev/null | grep -qx 'hangeul'; then
  sed -i '/^rightalt = overload(globe, rightalt)$/a hangeul = overload(globe, hangeul)' "${TMP_CONF}"
fi

install -o root -g root -m 0644 "${TMP_CONF}" /etc/keyd/default.conf

if getent group keyd >/dev/null 2>&1; then
  usermod -aG keyd "${TARGET_USER}"
fi

systemctl enable keyd
systemctl restart keyd
sleep 1
systemctl is-active --quiet keyd

if journalctl -u keyd --since "30 seconds ago" --no-pager | grep -q "ERROR:"; then
  echo "오류: keyd 설정 로드 중 오류가 발생했습니다:" >&2
  journalctl -u keyd --since "30 seconds ago" --no-pager >&2
  exit 1
fi

echo "완료: keyd + keyd-application-mapper + wl-clipboard 적용 성공"
echo "- 브라우저·일반 앱·시스템 맥 단축키는 즉시 동작합니다."
echo "- 터미널 전용 Cmd+T/W/C/V 분기(keyd 그룹 + GNOME 확장)는 로그아웃 후 재로그인하면 활성화됩니다."
echo "- 비상 시 Backspace+Escape+Enter 동시 입력으로 keyd를 즉시 중지할 수 있습니다."
