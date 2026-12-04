---
name: ubuntu-dev-setup
description: 새 우분투(Ubuntu) PC나 재설치한 환경에 이 저장소(ubuntudevsetting)의 데스크톱·터미널 표준 개발 환경을 순서대로 자동 세팅하고 검증할 때 사용한다. 사용자가 "우분투 세팅해줘", "개발 환경 맞춰줘", "터미널·테마·상단바 한 번에 깔아줘", "ubuntudevsetting 적용해줘"라고 요청할 때 활성화한다.
---

# Ubuntu Dev Environment Setup (`ubuntudevsetting`)

이 스킬은 **AI 코딩 에이전트**가 새 우분투 PC에서 `ubuntudevsetting` 저장소를 보고 **사전 점검 → 외부 오픈소스 설치 → 자체 설정 배포 → 실기 검증** 순서로 안전하게 환경을 재현하는 표준 절차다.

## 절대 수칙 (Safety Rules)

1. **비밀값·로컬 설정 보호**: `~/.secrets.zsh`와 `~/.zshrc.local`은 절대 덮어쓰거나 Git에 추가하지 않는다.
2. **외부 코드 분리 유지**: `WhiteSur`, `Starship`, `lsd`, `yazi`, `veet`, `zsh-autosuggestions` 등은 저장소에 복사하지 않고 `external/` 스크립트로 공식 출처에서만 설치한다.
3. **권한 경계 준수**: `sudo` 비밀번호 입력이 필요한 작업(`apt` 패키지 설치, `/etc/udev/rules.d/`, `/etc/modprobe.d/`)은 비대화형 환경에서 억지로 우회하지 말고, 실행 불가 시 정확한 1줄 명령만 사용자에게 안내한다.
4. **서버(헤드리스) 자동 분기**: GUI(`DISPLAY` / `WAYLAND_DISPLAY` 및 `gsettings`)가 없는 원격 리눅스·WSL 환경에서는 `--whitesur`, `--desktop`, `--topbar`, `--hardware`를 건너뛰고 `--shell --viewer --statusbar`만 적용한다.

---

## 실행 절차 (순서대로 수행)

저장소 루트 디렉터리(`REPO_ROOT`)로 이동한 상태에서 아래 5단계를 순서대로 실행하고, 단계 전환마다 결과를 짧게 보고한다.

### Step 0. 환경 파악 및 적용 범위 확인

```bash
uname -a
echo "DESKTOP=${XDG_CURRENT_DESKTOP:-none} SESSION=${XDG_SESSION_TYPE:-none}"
lsusb 2>/dev/null | grep -i "372e:" || echo "NO_AULA_KEYBOARD"
sudo -n true 2>/dev/null && echo "SUDO_NOPASSWD" || echo "SUDO_NEEDS_TTY"
```

- **GUI 우분투 데스크톱**: Step 1 → 2 → 3 → (해당 시 4) → 5 전체 수행
- **헤드리스 서버 / SSH 전용**: Step 1(CLI 도구) → Step 3(`--shell --viewer --statusbar`) → Step 5 수행
- **하드웨어 패치(`--hardware`)**: `lsusb`에서 AULA 키보드(`372e:`)가 감지되거나 사용자가 오디오 절전 팝 노이즈 방지를 원할 때만 수행

### Step 1. 외부 오픈소스 도구 · 폰트 · Zsh 플러그인 설치

```bash
./external/install-tools.sh
```

설치 대상(공식 출처 자동 다운로드):
- `apt` 기본 유틸(`zsh`, `tmux`, `fzf`, `zoxide`, `ripgrep`, `chafa`, `jq`, `pdftotext`, `w3m`, `pandoc`, `sqlite3`, `python3-gi`, `gir1.2-gtk-3.0`)
- CLI 바이너리(`~/.local/bin`): `starship`, `lsd`, `yazi`, `glow`, `veet`
- 글꼴: `D2Coding Nerd Font` (`~/.local/share/fonts/`)
- Zsh 플러그인(`~/.local/share/zsh/plugins/`): `zsh-autosuggestions`, `zsh-syntax-highlighting`
- 상단바 아이콘: `win0err/gnome-runcat` 심볼릭 SVG 6장

**스모크 확인**:
```bash
for cmd in zsh starship lsd yazi veet fzf zoxide; do
  command -v "$cmd" >/dev/null && echo "OK: $cmd" || echo "MISSING: $cmd"
done
```

### Step 2. 맥(Apple) 스타일 WhiteSur 테마 설치 (GUI 전용 · 선택)

GUI 데스크톱이고 사용자가 테마를 원하면 실행한다(임시 폴더에서 클론·설치 후 자동 삭제).

```bash
./external/install-whitesur.sh
```

### Step 3. 자체 표준 설정 드라이런 및 배포

반드시 `--dry-run`으로 덮어쓸 경로를 먼저 확인한 뒤 본 배포를 실행한다(`bootstrap.sh`는 기존 파일이 다르면 `~/.cache/ubuntudevsetting-backup/`에 자동 백업한다).

```bash
# GUI 데스크톱 표준 전체
./bootstrap.sh --dry-run --all
./bootstrap.sh --all

# 헤드리스 서버 / 터미널 전용일 때
./bootstrap.sh --dry-run --shell --viewer --statusbar
./bootstrap.sh --shell --viewer --statusbar
```

배포 결과:
- `shell/`: `~/.zshrc`(0.1초 고속 NVM 지연 로드 · Starship · lsd · zoxide · fzf · Tux 배너 · 회색 명령어 자동 추천), `~/.config/starship.toml`, `~/.config/zsh/tux-banner.zsh`, `~/.config/lsd/config.yaml`, `~/.secrets.zsh`(없을 때만 `600` 템플릿 생성)
- `viewer/`: `~/.local/bin/fview`, `~/.config/yazi/{yazi,keymap,package}.toml`
- `topbar/`: `~/.local/share/topbar-monitors/topbar_monitors.py`, `docker-topbar-symbolic.svg`, `systemd --user ubuntu-topbar-monitors.service` 자동 기동
- `desktop/`: 다크 모드, `WhiteSur-Dark` 테마·아이콘, `D2KodingLigature Nerd Font 12`, 하단 중앙 맥 스타일 독(`48px`, 자동숨김), 한국어 `ibus` 입력기 적용
- `statusbar/`: `~/.local/share/ubuntudevsetting/statusline-command.sh` 배치

### Step 3-B. macOS 스타일 키배열 적용 (GUI 데스크톱 · 선택)

사용자가 맥 스타일 단축키(`Cmd+T/W/Q`, `Ctrl+Cmd+Q` 잠금, `CapsLock` 한영, 터미널 `Cmd+C/V/T/W` 분기)를 원하면 실행한다.

```bash
./bootstrap.sh --dry-run --mac-keys
./bootstrap.sh --mac-keys
```

- 사용자 설정(`~/.config/keyd/app.conf`, `~/.config/xkb/`, GNOME 45~51 `keyd` 확장, `gsettings`)은 즉시 반영된다.
- 시스템 데몬(`keyd`, `keyd-application-mapper`, `wl-clipboard`, `/etc/keyd/default.conf`, `keyd` 그룹)은 안내되는 `sudo ./mac-keys/install-mac-keys.sh` 1줄을 사용자가 터미널에서 실행하도록 안내하고, 터미널 전용 분기 활성화에는 1회 로그아웃·재로그인이 필요함을 알린다.

### Step 4. 하드웨어 잔버그 패치 (해당 PC만 선택 적용)

```bash
./bootstrap.sh --hardware
```

- 사용자 데몬(`aula-hid-keepalive.service`)은 즉시 활성화된다.
- 시스템 루트 규칙 2개(`70-aula-hero68-air.rules`, `audio_disable_powersave.conf`)는 출력되는 `sudo cp ... && sudo udevadm control --reload-rules` 1줄을 사용자가 터미널에서 실행하도록 안내한다.

### Step 5. 기본 셸 전환 및 최종 스모크 검증

기본 셸이 `zsh`가 아니면 `chsh -s "$(command -v zsh)"` 안내 후 아래 검증을 모두 실행해 통과 여부를 보고한다.

```bash
# 1) Zsh 문법 · 기동 속도 · secrets 권한 · 자동 추천 플러그인 로드 검증
zsh -n ~/.zshrc
stat -c '%a %n' ~/.secrets.zsh
ZSH_NO_TUX=1 zsh -ic 'typeset -f _zsh_autosuggest_start >/dev/null && alias ll >/dev/null && echo "ZSH_OK"'

# 2) 파일 뷰어 · 통합 앱 청소기 동작 검증
~/.local/bin/fview ./README.md 80 | head -n 5
veet --help | head -n 5

# 3) GUI 데스크톱인 경우 상단바 서비스 상태 확인
systemctl --user is-active ubuntu-topbar-monitors.service || true
```

## 완료 보고 형식

작업 종료 시 사용자에게 아래 3가지를 짧게 요약해 보고한다.
1. 적용된 모듈 목록과 백업 경로(`~/.cache/ubuntudevsetting-backup/...` 생성 여부)
2. Step 5 스모크 검증 결과(통과 항목 / 환경 제약으로 건너뛴 항목 구분)
3. 남은 수동 조치(`chsh -s $(which zsh)`, `~/.secrets.zsh` 개인 키 기입, `sudo` 필요 명령 등)
