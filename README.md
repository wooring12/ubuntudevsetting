<div align="center">

# ubuntudevsetting

**Ubuntu GNOME 데스크톱과 쾌적한 Zsh 터미널 개발 환경을 명령 한 줄로 깔끔하게 세팅하는 모듈형 워크스테이션 도구**

[![Platform](https://img.shields.io/badge/Platform-Ubuntu%20GNOME%20%7C%20Headless%20Linux-E95420?logo=ubuntu&logoColor=white)](#download--installation)
[![Shell](https://img.shields.io/badge/Shell-Bash%20%2B%20Zsh-4EAA25?logo=gnu-bash&logoColor=white)](#tech-stack)
[![Python](https://img.shields.io/badge/Python-3%20%2B%20GTK3%20%2F%20SNI-3776AB?logo=python&logoColor=white)](#tech-stack)
[![Prompt](https://img.shields.io/badge/Prompt-Starship%20%28Catppuccin%20Mocha%29-DD0B78?logo=starship&logoColor=white)](#key-features)
[![AI Agent](https://img.shields.io/badge/Agent%20Skill-ubuntu--dev--setup-8957e5?logo=anthropic&logoColor=white)](./skills/ubuntu-dev-setup/SKILL.md)

<br/>

<p>
  <a href="#quick-start">
    <img src="https://img.shields.io/badge/Quick%20Start-5%20Min%20Setup-1f6feb?style=for-the-badge&logo=rocket&logoColor=white" alt="Quick Start"/>
  </a>
  <a href="#architecture">
    <img src="https://img.shields.io/badge/Architecture-Excalidraw%20Map-238636?style=for-the-badge&logo=diagramsdotnet&logoColor=white" alt="Architecture"/>
  </a>
  <a href="./skills/ubuntu-dev-setup/SKILL.md">
    <img src="https://img.shields.io/badge/Agent%20Skill-SKILL.md-8957e5?style=for-the-badge&logo=bookstack&logoColor=white" alt="SKILL.md"/>
  </a>
</p>

[Demo](#demo) · [Tech Stack](#tech-stack) · [Architecture](#architecture) · [Key Features](#key-features) · [Download & Installation](#download--installation) · [Quick Start](#quick-start) · [Project Structure](#project-structure) · [References](#references--inspirations)

</div>

---

## Demo

<div align="center">
  <img src="./docs/demo.gif" alt="ubuntudevsetting demo" width="100%"/>
</div>

새 Ubuntu PC나 원격 Linux 서버를 받아도 매번 똑같이 쾌적한 개발 환경을 5분 만에 복원할 수 있습니다. **WhiteSur 다크 데스크톱 · 상단바 RunCat CPU/Docker 모니터**부터 **0.1초 만에 열리는 Zsh · Catppuccin Mocha Starship 프롬프트 · 터미널 만능 문서 뷰어(`fview` + `Yazi`) · AI CLI 상태줄**까지 원하는 모듈만 골라 적용할 수 있으며, `--dry-run` 미리보기와 자동 백업으로 기존 설정을 안전하게 보호합니다.

---

## Tech Stack

<div align="center">

![Ubuntu](https://img.shields.io/badge/Ubuntu%20Desktop-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)
![GNU Bash](https://img.shields.io/badge/GNU%20Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)
![Zsh](https://img.shields.io/badge/Zsh-F15A24?style=for-the-badge&logo=zsh&logoColor=white)
![Python 3](https://img.shields.io/badge/Python%203-3776AB?style=for-the-badge&logo=python&logoColor=white)
![GTK3](https://img.shields.io/badge/GTK3%20%2F%20DBus%20SNI-4A86CF?style=for-the-badge&logo=gtk&logoColor=white)
![GNOME](https://img.shields.io/badge/GNOME%20%2F%20gsettings-4A86CF?style=for-the-badge&logo=gnome&logoColor=white)
![Docker](https://img.shields.io/badge/Docker%20Unix%20API-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![systemd](https://img.shields.io/badge/systemd%20--user-000000?style=for-the-badge&logo=linux&logoColor=white)
![Starship](https://img.shields.io/badge/Starship-DD0B78?style=for-the-badge&logo=starship&logoColor=white)

</div>

---

## Architecture

<div align="center">
  <img src="./docs/architecture.svg" alt="ubuntudevsetting architecture" width="100%"/>
</div>

> **가볍고 깔끔한 저장소 구성**: `starship`, `lsd`, `yazi`, `glow`, `veet`, `D2Coding Nerd Font`, `WhiteSur` 테마 같은 외부 도구·테마는 저장소에 묶어 두지 않고 `external/` 스크립트로 공식 배포처에서 직접 설치합니다. 개인 API 키와 별칭은 Git 추적에서 제외된 `~/.secrets.zsh`(`0600`)와 `~/.zshrc.local`에만 분리 보관합니다.

---

## Key Features

| 영역 | 기본 우분투의 불편함 | `ubuntudevsetting`의 해결 방식 |
| :--- | :--- | :--- |
| **macOS 감성 GNOME 다크 데스크톱** | 테마·하단 독·한글 입력기·고정폭 개발 폰트를 매번 수동 세팅 | `desktop/apply-gnome-settings.sh`로 `WhiteSur-Dark` 테마·아이콘·배경화면, 하단 중앙 자동숨김 독(`48px`), `D2Coding Nerd Font`, `ibus` 한글(`kr+kr104`)을 한 번에 적용 |
| **macOS 스타일 키배열 (`--mac-keys`)** | 우분투 기본 `Ctrl` 단축키와 터미널 복붙(`Ctrl+Shift+C/V`)이 맥 습관과 충돌 | `mac-keys/`가 `keyd`로 `Alt→Cmd`·`Win→Option`·`CapsLock` 한영·`Cmd+T/W/Q`·`Ctrl+Cmd+Q`(잠금)·`Option` 단어 이동/삭제·`Cmd+Shift+3/4/5`(스크린샷)을 적용하고, `keyd-application-mapper` + GNOME 45~51 확장으로 터미널 `Cmd+T/W/C/V`와 물리 `Ctrl+C`(중단)를 분리 |
| **상단바 RunCat & Docker 라이브 제어** | GNOME 확장이 업데이트마다 깨지거나 Docker 확인을 매번 터미널에서 입력 | `topbar/topbar_monitors.py`가 GNOME 상단바에 **CPU 사용률에 맞춰 달리는 RunCat**과 **실행 중 Docker 컨테이너 수(`N up`) + 스크롤 GTK3 제어창(검색·셸·로그·재시작)**을 안정적으로 띄움 |
| **0.1초 고속 Zsh & Starship 프롬프트** | `nvm` 초기화로 터미널이 느리게 열리고 기본 프롬프트 가독성이 낮음 | `shell/zshrc`의 `nvm` 지연 로드로 ~0.1초 만에 기동하며, Catppuccin Mocha 2줄 알약 `Starship`, `tux` 시스템 배너, `lsd` 아이콘 목록, `zoxide`·`fzf`·자동 추천, macOS 호환 `open`·`pbcopy`·`pbpaste`를 기본 통합 |
| **터미널 만능 문서 뷰어 (`fview` + `Yazi`)** | 터미널에서 `.pdf`, `.docx`, `.xlsx`, `.pptx`, `.sqlite`, `.ipynb` 내용 확인이 번거로움 | `viewer/fview`와 `Yazi` 미리보기가 문서 형식별로 자동 변환해 한글 폭이 깨지지 않는 깔끔한 표로 바로 보여 주고 캐시 재사용 |
| **AI 코딩 CLI 전용 상태줄** | Claude Code / Antigravity CLI 작업 중 남은 컨텍스트와 토큰·쿼터를 한눈에 보기 어려움 | `statusbar/statusline-command.sh`가 모델명, 8칸 `CTX` 게이지, `↑/↓` 토큰·캐시 히트율, `5h`/`7d` 쿼터, 디스크 여유 공간을 2줄로 실시간 표시 |
| **키보드·오디오 하드웨어 잔버그 수정** | AULA HERO 68 Air 유선 입력 멈춤 및 오디오 절전 팝 노이즈 발생 | `hardware/aula-hid-keepalive` 데몬과 `70-aula-hero68-air.rules` · `audio_disable_powersave.conf` 규칙으로 안정화 |
| **안전 배포 & AI 에이전트 자동 설치** | 기존 설정 덮어쓰기 부담과 PC마다 달라지는 수동 설치 순서 | `--dry-run` 사전 확인 + `~/.cache/ubuntudevsetting-backup/<timestamp>` 자동 백업, `skills/ubuntu-dev-setup/SKILL.md`로 에이전트가 GUI/서버 환경을 자동 판별해 설치·검증 |

---

## Download & Installation

별도 컴파일 없이 저장소를 클론한 뒤 `bootstrap.sh`로 원하는 모듈만 적용합니다.

### 1. 저장소 클론

```bash
git clone https://github.com/wooring12/ubuntudevsetting.git
cd ubuntudevsetting
```

### 2. 외부 오픈소스 도구 및 테마 설치 (`external/`)

```bash
# APT 필수 패키지 + starship, lsd, yazi, glow, veet, D2Coding Nerd Font, RunCat SVG, Zsh 플러그인 설치
./external/install-tools.sh

# (GUI 데스크톱 선택) WhiteSur 다크 GTK 테마 · 아이콘 · 배경화면 설치
./external/install-whitesur.sh
```

> `./bootstrap.sh --external-tools --whitesur --all`처럼 `bootstrap.sh` 옵션으로 한 번에 실행할 수도 있습니다.

---

## Quick Start

### 1. 전체 설치 (Ubuntu GNOME 데스크톱)

```bash
# 1) 변경될 파일 경로 미리 확인 (실제 파일 미변경)
./bootstrap.sh --dry-run --all

# 2) 외부 도구 · WhiteSur 테마 · 표준 설정 + macOS 키배열 일괄 적용
./bootstrap.sh --external-tools --whitesur --all --mac-keys
sudo ./mac-keys/install-mac-keys.sh
```

### 2. 필요한 모듈만 골라 설치 (SSH 서버 / WSL / 선택 설치)

```bash
# GUI 없는 원격 서버 · WSL: 셸, 문서 뷰어, AI 상태줄만 깔끔하게 적용
./bootstrap.sh --external-tools --shell --viewer --statusbar

# 하드웨어 패치 적용 (AULA HERO 68 Air 키보드 데몬 + udev/modprobe 안내 출력)
./bootstrap.sh --hardware
```

| 옵션 | 적용 내용 |
| :--- | :--- |
| `--all` | `--shell`, `--viewer`, `--topbar`, `--desktop`, `--statusbar` 전체 적용 |
| `--shell` | `~/.zshrc`, `~/.config/starship.toml`, `~/.config/zsh/tux-banner.zsh`, `~/.config/lsd/config.yaml`, `~/.secrets.zsh`(`0600`) |
| `--viewer` | `~/.local/bin/fview` 및 `~/.config/yazi/{yazi,keymap,package}.toml` |
| `--topbar` | `topbar_monitors.py`, `docker-topbar-symbolic.svg` 설치 및 `ubuntu-topbar-monitors.service` 활성화 |
| `--desktop` | GNOME 다크 모드, `WhiteSur-Dark` 테마·아이콘, 하단 중앙 독(`48px`), `D2Coding` 폰트, `ibus` 한글 입력기 |
| `--statusbar` | `~/.local/share/ubuntudevsetting/statusline-command.sh` 설치 |
| `--mac-keys` | macOS 키배열(`keyd`·앱별 분기 `app.conf`·GNOME 45~51 확장·`CapsLock` 한영 XKB) 및 `install-mac-keys.sh` 안내 |
| `--hardware` | `aula-hid-keepalive.service` 활성화 및 `/etc/udev/rules.d/`·`/etc/modprobe.d/` 복사 명령 안내 |
| `--external-tools` | `external/install-tools.sh` 실행 (`x86_64` 공식 릴리스 + APT + 폰트 + Zsh 플러그인) |
| `--whitesur` | `external/install-whitesur.sh` 실행 (임시 클론·설치 후 자동 정리) |
| `--dry-run` | 실제 변경 없이 적용 예정 경로만 미리 출력 |

### 3. 개인 시크릿 분리 및 설치 확인

개인 API 키·토큰·SSH 별칭은 `~/.secrets.zsh`(권한 `600`)에만 보관합니다.

```bash
chmod 600 ~/.secrets.zsh
chsh -s "$(command -v zsh)"
exec zsh
```

설치 후 동작 확인:

```bash
zsh -n ~/.zshrc
stat -c '%a %n' ~/.secrets.zsh
ZSH_NO_TUX=1 zsh -ic 'typeset -f _zsh_autosuggest_start >/dev/null && alias ll >/dev/null && echo "ZSH_OK"'
~/.local/bin/fview ./README.md 80 | head -n 5
systemctl --user is-active ubuntu-topbar-monitors.service || true
```

### 4. macOS 스타일 주요 단축키 (`--mac-keys`)

물리 키 배열: `[Ctrl]` `[Win = Option]` `[Alt = Cmd]` `[Space]` `[오른쪽 Alt = Globe(짧게 누르면 한영)]`

| 동작 | 단축키 |
| :--- | :--- |
| 한영 전환 / 입력 소스 전환 | `CapsLock` (또는 오른쪽 Alt 탭) / `Cmd + Space` |
| 앱 검색 (Spotlight) / 이모지 | `Option + Space` / `Ctrl + Cmd + Space` |
| 화면 잠금 / 전체화면 전환 | `Ctrl + Cmd + Q` / `Ctrl + Cmd + F` (`Globe + F`) |
| 앱 종료 / 숨기기·최소화 / 앱 전환 | `Cmd + Q` / `Cmd + H`·`M` / `Cmd + Tab` (`Cmd + \``) |
| 새 탭 / 탭 닫기 / 닫은 탭 복원 / 탭 이동 | `Cmd + T` / `Cmd + W` / `Cmd + Shift + T` / `Cmd + Shift + [ ]` |
| 터미널 복붙·새 탭·닫기·비우기 (재로그인 후) | `Cmd + C`·`V`·`T`·`W`·`K` (물리 `Ctrl + C`는 명령 중단 유지) |
| 줄·문서 이동 / 단어 이동·삭제 | `Cmd + 방향키` / `Option + 방향키`·`Backspace` |
| 스크린샷 (전체 / 영역·창 UI / 화면 녹화) | `Cmd + Shift + 3` / `4` / `5` |

> 비상 시 `Backspace + Escape + Enter`를 동시에 누르면 `keyd`를 즉시 중지할 수 있습니다.

### 5. AI 코딩 에이전트로 자동 세팅

Claude Code, Codex, Antigravity 등의 에이전트에서 아래 문장 한 줄로 PC 환경 감지부터 설치·검증까지 자동으로 진행할 수 있습니다.

```text
skills/ubuntu-dev-setup/SKILL.md 읽고 이 PC 환경에 맞게 순서대로 세팅해줘
```

---

## Project Structure

```text
ubuntudevsetting/
├── bootstrap.sh                         # 모듈별 배포 CLI (--all, --dry-run, 자동 백업)
├── docs/
│   ├── architecture.svg                 # 아키텍처 다이어그램
│   └── demo.gif                         # GNOME 데스크톱 · 상단바 · Starship · Yazi 데모
├── desktop/
│   └── apply-gnome-settings.sh          # gsettings 기반 WhiteSur 다크모드 · 독 · 한글 입력기 설정
├── external/
│   ├── README.md                        # 외부 오픈소스 공식 저장소 목록
│   ├── install-tools.sh                 # APT · GitHub 최신 릴리스 · D2Coding · RunCat · Zsh 플러그인 설치
│   └── install-whitesur.sh              # WhiteSur GTK 테마 · 아이콘 · 배경화면 설치
├── hardware/
│   ├── 70-aula-hero68-air.rules         # AULA 키보드(372e) WebHID udev 규칙
│   ├── audio_disable_powersave.conf     # snd_hda_intel power_save=0 오디오 노이즈 방지
│   ├── aula-hid-keepalive               # AULA HERO 68 Air(372e:103e) HID keepalive 데몬
│   └── aula-hid-keepalive.service       # systemd --user HID keepalive 서비스 유닛
├── mac-keys/
│   ├── apply-mac-keys-user.sh           # GNOME 단축키 · CapsLock 한영 XKB · 확장 활성화
│   ├── install-mac-keys.sh              # keyd · keyd-application-mapper · wl-clipboard 시스템 설치
│   ├── gnome-extension/keyd/            # GNOME 45~51 활성 창 감지 확장 (metadata.json · extension.js)
│   ├── keyd/                            # 전역 macOS 키맵(default.conf) · 터미널/브라우저/Finder 분기(app.conf)
│   └── xkb/                             # CapsLock -> Hangul 사용자 XKB 규칙 (symbols/custom · rules/evdev)
├── shell/
│   ├── lsd-config.yaml                  # lsd 디렉터리 우선 정렬 및 컬럼 설정
│   ├── secrets.zsh.example              # ~/.secrets.zsh (mode 600) 빈 템플릿
│   ├── starship.toml                    # Catppuccin Mocha 2줄 알약 프롬프트 · Docker 모듈
│   ├── tux-banner.zsh                   # 미니 펭귄(Tux) 시스템·RAM·Docker 상태 배너
│   └── zshrc                            # NVM 지연 로드 · zoxide · fzf · 자동 추천 설정
├── skills/
│   └── ubuntu-dev-setup/
│       └── SKILL.md                     # AI 에이전트용 5단계 자동 세팅·스모크 검증 가이드
├── statusbar/
│   └── statusline-command.sh            # AGY · Claude Code 하단 상태줄 (CTX · 캐시 · 쿼터 · 디스크)
├── topbar/
│   ├── docker-topbar-symbolic.svg       # 상단바 Docker 심볼릭 아이콘
│   ├── topbar_monitors.py               # RunCat CPU% & Docker 제어 GTK3 트레이 (SNI D-Bus)
│   └── ubuntu-topbar-monitors.service   # systemd --user 상단바 모니터 서비스 유닛
└── viewer/
    ├── fview                            # md·pdf·docx·xlsx·pptx·html·sqlite 터미널 통합 뷰어
    └── yazi/
        ├── keymap.toml                  # Yazi 키맵 설정
        ├── package.toml                 # yazi-rs/plugins:piper 의존성 고정
        └── yazi.toml                    # Yazi 프리뷰·열기 규칙 (fview 연동)
```

---

## References & Inspirations

| 분류 | 레퍼런스 | 프로젝트 내 활용 |
| :--- | :--- | :--- |
| **Desktop Theme** | [WhiteSur-gtk-theme](https://github.com/vinceliuice/WhiteSur-gtk-theme) · [WhiteSur-icon-theme](https://github.com/vinceliuice/WhiteSur-icon-theme) · [WhiteSur-wallpapers](https://github.com/vinceliuice/WhiteSur-wallpapers) | macOS 스타일 다크 GTK 테마·아이콘·배경화면 (`external/install-whitesur.sh`) |
| **Shell & Prompt** | [Starship](https://github.com/starship/starship) · [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) · [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting) | Catppuccin Mocha 2줄 알약 프롬프트, 히스토리 기반 자동 추천 및 문법 하이라이팅 (`shell/`) |
| **CLI Productivity** | [Yazi](https://github.com/sxyazi/yazi) · [yazi-rs/plugins](https://github.com/yazi-rs/plugins) · [lsd](https://github.com/lsd-rs/lsd) · [zoxide](https://github.com/ajeetdsouza/zoxide) · [fzf](https://github.com/junegunn/fzf) · [veet](https://github.com/swadhinbiswas/veet) | 터미널 파일 매니저(`piper` 미리보기), 아이콘 디렉터리 목록, 스마트 점프 및 앱 삭제기 |
| **Document Rendering** | [glow](https://github.com/charmbracelet/glow) · [Pandoc](https://pandoc.org/) · [Poppler (`pdftotext`)](https://poppler.freedesktop.org/) · [w3m](https://w3m.sourceforge.net/) · [chafa](https://github.com/hpjansson/chafa) | `viewer/fview`의 Markdown·Word·PDF·HTML 변환 및 CJK 폭 정렬 표 렌더링 |
| **Font & Top Bar Icons** | [D2Coding Nerd Font](https://github.com/ryanoasis/nerd-fonts) · [win0err/gnome-runcat](https://github.com/win0err/gnome-runcat) | 한글 고정폭 합자 폰트 및 CPU 사용률 비례 RunCat 심볼릭 아이콘 6종 |
| **Tray & Hardware Protocols** | [StatusNotifierItem / DBusMenu](https://www.freedesktop.org/wiki/Specifications/StatusNotifierItem/) · [Docker Engine API](https://docs.docker.com/engine/api/) · [Linux `hidraw` / `udev`](https://docs.kernel.org/hid/hidraw.html) | `topbar_monitors.py`의 D-Bus 트레이·Unix 소켓 제어 및 `aula-hid-keepalive` HID 드레인 |
| **macOS Keymap** | [keyd](https://github.com/rvaiya/keyd) · [wl-clipboard](https://github.com/bugaevc/wl-clipboard) | `mac-keys/`의 Wayland 전역 키 리매핑·앱별 단축키 분기 및 `pbcopy`/`pbpaste` 클립보드 연동 |

---

## License

현재 저장소 루트에는 별도의 `LICENSE` 파일이 포함되어 있지 않습니다. `external/install-tools.sh` 및 `external/install-whitesur.sh`로 설치되는 외부 오픈소스 도구와 테마는 각 공식 저장소의 라이선스([external/README.md](./external/README.md) 참조)를 따릅니다.
