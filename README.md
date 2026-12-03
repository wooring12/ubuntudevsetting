<div align="center">

# ubuntudevsetting

**Ubuntu GNOME 데스크톱과 고속 Zsh 터미널 개발 환경을 모듈형 스크립트와 AI 에이전트 스킬로 한 번에 구성하는 표준 세팅 도구**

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

`ubuntudevsetting`은 **Ubuntu GNOME 데스크톱(WhiteSur 다크 테마 · 하단 중앙 독 · RunCat/Docker 상단바)**부터 **헤드리스 SSH 서버용 터미널 스택(지연 로드 Zsh · Starship · `fview` 만능 문서 뷰어 · `Yazi` · AI CLI 상태줄)**까지, 필요한 모듈만 골라 안전하게(`--dry-run` 미리보기 & `~/.cache/ubuntudevsetting-backup/` 자동 백업) 배포하는 재현형 워크스테이션 프로비저너입니다.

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

> **Zero Third-Party Bloat in Git**: 외부 바이너리(`starship`, `lsd`, `yazi`, `glow`, `veet`), `D2Coding Nerd Font`, `WhiteSur` 테마, `zsh-autosuggestions`/`zsh-syntax-highlighting`은 저장소에 복사하지 않고 `external/` 스크립트로 공식 GitHub 릴리스·APT에서 내려받습니다. 개인 키와 로컬 별칭은 `~/.secrets.zsh`(`0600`) 및 `~/.zshrc.local`에만 격리됩니다.

---

## Key Features

| 영역 | 기존 우분투 기본 환경의 한계 | `ubuntudevsetting`의 해결 방식 |
| :--- | :--- | :--- |
| **GNOME 데스크톱** | 기본 테마·좌측 전체 독·한글 입력기·개발용 고정폭 폰트를 매번 수동 설정 | `desktop/apply-gnome-settings.sh` + `WhiteSur-Dark` 테마·아이콘·배경화면, 하단 중앙 자동숨김 독(`48px`), `D2KodingLigature Nerd Font Mono 12`, `ibus` 한글(`kr+kr104`, `hangul`) 일괄 적용 |
| **상단바 Live 모니터** | GNOME 셸 확장이 버전마다 깨지거나 Docker 컨테이너 제어를 터미널에서 매번 입력 | `topbar/topbar_monitors.py`가 `org.kde.StatusNotifierItem` D-Bus 프로토콜과 `systemd --user`로 동작해 **CPU 비례 RunCat 애니메이션**과 `/var/run/docker.sock` 연동 **고정 높이 스크롤 GTK3 제어창**(검색·셸·로그·시작/중지/재시작) 제공 |
| **고속 Zsh & 프롬프트** | `nvm.sh` 즉시 로드로 셸 기동이 ~640ms 이상 지연되고, ssh/IDE 환경에서 배너가 충돌 | `shell/zshrc`가 기본 Node `PATH`만 선주입하고 `nvm()` 호출 시 지연 로드(~0.1초 기동); `Starship`(Catppuccin Mocha 2줄 알약 프롬프트), `tux` 시스템 상태 배너, `lsd` 아이콘 목록, `zoxide`·`fzf`·회색 자동 추천 통합 |
| **만능 문서 뷰어 `fview`** | 터미널에서 `.docx`, `.xlsx`, `.pptx`, `.pdf`, `.sqlite`, `.ipynb`를 바로 읽기 어려움 | `viewer/fview` + `Yazi`(`piper` 프리뷰어)가 확장자별 도구(`glow`, `pandoc`, `pdftotext`, `w3m`, `openpyxl`, `python-pptx`, `sqlite3`)로 변환해 동아시아 문자 폭 정렬 표로 출력하고 `${XDG_CACHE_HOME:-~/.cache}/fview`에 캐시 |
| **AI CLI 상태줄** | Antigravity CLI(`agy`) / Claude Code 작업 중 컨텍스트 잔여량·캐시 히트율·쿼터 파악이 어려움 | `statusbar/statusline-command.sh`가 stdin JSON을 파싱해 모델·노력 수준, 8칸 `CTX` 게이지, `↑/↓` 토큰·캐시 히트율, `5h`/`7d` 쿼터, 원격 마운트 안전 디스크 여유량(0.25s `ITIMER_REAL` 가드) 2줄 출력 |
| **하드웨어 잔버그 패치** | AULA HERO 68 Air(`372e:103e`) 유선 입력 멈춤 및 오디오 절전 팝 노이즈 발생 | `hardware/aula-hid-keepalive` 데몬이 HID 인터페이스 2를 비차단 드레인하고 `70-aula-hero68-air.rules`(WebHID)·`audio_disable_powersave.conf`(`snd_hda_intel power_save=0`) 규칙 제공 |
| **안전 배포 & AI 스킬** | 실환경 덮어쓰기 위험 및 새 PC마다 수동 순서 기억 부담 | `--dry-run` 사전 확인 + `~/.cache/ubuntudevsetting-backup/<timestamp>` 자동 백업, `skills/ubuntu-dev-setup/SKILL.md`로 GUI/헤드리스 분기 자동 설치·검증 |

---

## Download & Installation

이 저장소는 셸·Python 스크립트와 선언적 설정 파일로 구성되어 있어 별도 빌드 없이 저장소를 클론한 뒤 `bootstrap.sh`를 실행해 바로 적용합니다.

### 1. 저장소 클론

```bash
git clone https://github.com/wooring12/ubuntudevsetting.git
cd ubuntudevsetting
```

### 2. 외부 오픈소스 도구 및 테마 설치 (`external/`)

```bash
# APT 필수 패키지 + starship, lsd, yazi, glow, veet, D2Coding Nerd Font, RunCat SVG, Zsh 플러그인 2종
./external/install-tools.sh

# (GUI 데스크톱 선택) WhiteSur GTK 다크 테마 · 아이콘 · 배경화면 임시 클론 설치
./external/install-whitesur.sh
```

> `./bootstrap.sh --external-tools --whitesur --all`처럼 부트스트랩 옵션으로 한 번에 실행할 수도 있습니다.

---

## Quick Start

### 1. 전체 설치 (Ubuntu GNOME 데스크톱)

```bash
# 1) 덮어쓸 대상 경로 사전 점검 (실제 파일 미변경)
./bootstrap.sh --dry-run --all

# 2) 외부 도구 · WhiteSur 테마 · 표준 설정 일괄 적용
./bootstrap.sh --external-tools --whitesur --all
```

### 2. 필요한 모듈만 골라 적용 (헤드리스 서버 / 선택 설치)

```bash
# 원격 SSH 서버 / WSL 환경: 터미널 · 문서 뷰어 · AI 상태줄만 적용
./bootstrap.sh --external-tools --shell --viewer --statusbar

# 하드웨어 패치 적용 (AULA HERO 68 Air 키보드 데몬 + udev/modprobe 안내 출력)
./bootstrap.sh --hardware
```

| 옵션 | 적용 내용 |
| :--- | :--- |
| `--all` | `--shell`, `--viewer`, `--topbar`, `--desktop`, `--statusbar` 일괄 적용 |
| `--shell` | `~/.zshrc`, `~/.config/starship.toml`, `~/.config/zsh/tux-banner.zsh`, `~/.config/lsd/config.yaml`, `~/.secrets.zsh`(`0600`) |
| `--viewer` | `~/.local/bin/fview` 및 `~/.config/yazi/{yazi,keymap,package}.toml` |
| `--topbar` | `topbar_monitors.py`, `docker-topbar-symbolic.svg` 배치 및 `ubuntu-topbar-monitors.service` 활성화 |
| `--desktop` | GNOME 다크 모드, `WhiteSur-Dark` 테마·아이콘, 하단 중앙 독(`48px`), `D2Coding` 글꼴, `ibus` 한글 입력기 |
| `--statusbar` | `~/.local/share/ubuntudevsetting/statusline-command.sh` 배치 |
| `--hardware` | `aula-hid-keepalive.service` 활성화 및 `/etc/udev/rules.d/`·`/etc/modprobe.d/` 복사 명령 안내 |
| `--external-tools` | `external/install-tools.sh` 실행 (`x86_64` 공식 릴리스 + APT + 폰트 + Zsh 플러그인) |
| `--whitesur` | `external/install-whitesur.sh` 실행 (임시 폴더 클론·설치 후 자동 삭제) |
| `--dry-run` | 실제 변경 없이 `install`/`exec` 예정 경로만 출력 |

### 3. 개인 시크릿 분리 및 Post-Install 검증

개인 API 키·토큰·SSH 별칭은 버전 관리에서 제외된 `~/.secrets.zsh`(권한 `600`)에만 기입합니다.

```bash
chmod 600 ~/.secrets.zsh
chsh -s "$(command -v zsh)"
exec zsh
```

설치 후 검증 명령:

```bash
zsh -n ~/.zshrc
stat -c '%a %n' ~/.secrets.zsh
ZSH_NO_TUX=1 zsh -ic 'typeset -f _zsh_autosuggest_start >/dev/null && alias ll >/dev/null && echo "ZSH_OK"'
~/.local/bin/fview ./README.md 80 | head -n 5
systemctl --user is-active ubuntu-topbar-monitors.service || true
```

### 4. AI 코딩 에이전트로 자동 세팅

Claude Code, Codex, Antigravity 등의 에이전트에서 아래 한 줄로 환경 감지(GUI/헤드리스/`lsusb`)부터 설치·검증까지 실행할 수 있습니다.

```text
skills/ubuntu-dev-setup/SKILL.md 읽고 이 PC 환경에 맞게 순서대로 세팅해줘
```

---

## Project Structure

```text
ubuntudevsetting/
├── bootstrap.sh                         # 모듈별 배포 CLI (--all, --dry-run, 자동 백업)
├── docs/
│   ├── architecture.svg                 # Excalidraw 스타일 아키텍처 다이어그램
│   └── demo.gif                         # 부트스트랩·미리보기·검증 터미널 데모
├── desktop/
│   └── apply-gnome-settings.sh          # gsettings 기반 WhiteSur 다크모드 · 독 · 한글 입력기 설정
├── external/
│   ├── README.md                        # 외부 오픈소스 공식 저장소 목록
│   ├── install-tools.sh                 # APT · GitHub 최신 릴리스 · D2Coding · RunCat · Zsh 플러그인 설치
│   └── install-whitesur.sh              # WhiteSur GTK 테마 · 아이콘 · 배경화면 임시 클론 설치
├── hardware/
│   ├── 70-aula-hero68-air.rules         # AULA 키보드(372e) WebHID udev 규칙
│   ├── audio_disable_powersave.conf     # snd_hda_intel power_save=0 오디오 노이즈 방지
│   ├── aula-hid-keepalive               # AULA HERO 68 Air(372e:103e) 인터페이스 2 드레인 데몬
│   └── aula-hid-keepalive.service       # systemd --user HID keepalive 서비스 유닛
├── shell/
│   ├── lsd-config.yaml                  # lsd 디렉터리 우선 정렬 및 컬럼 설정
│   ├── secrets.zsh.example              # ~/.secrets.zsh (mode 600) 빈 템플릿
│   ├── starship.toml                    # Catppuccin Mocha 2줄 알약 프롬프트 · Docker 커스텀 모듈
│   ├── tux-banner.zsh                   # 미니 펭귄(Tux) 시스템·RAM·Docker 상태 배너
│   └── zshrc                            # NVM 640ms 지연 로드 · zoxide · fzf · 자동 추천 설정
├── skills/
│   └── ubuntu-dev-setup/
│       └── SKILL.md                     # AI 에이전트용 5단계 자동 세팅·스모크 검증 절차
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

---

## License

현재 저장소 루트에는 별도의 `LICENSE` 파일이 포함되어 있지 않습니다. `external/install-tools.sh` 및 `external/install-whitesur.sh`로 설치되는 외부 오픈소스 도구와 테마는 각 공식 저장소의 라이선스([external/README.md](./external/README.md) 참조)를 따릅니다.
