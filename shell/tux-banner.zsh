# ~/.config/zsh/tux-banner.zsh — 대화형 터미널 시작 시 미니 펭귄(Tux) 상태 카드 및 `tux` 명령
tux() {
  local c_reset=$'\e[0m'
  local c_dark=$'\e[38;2;88;91;112m'
  local c_white=$'\e[38;2;205;214;244m'
  local c_ylw=$'\e[38;2;249;226;175m'
  local c_sap=$'\e[1;38;2;116;199;236m'
  local c_mauve=$'\e[38;2;203;166;247m'
  local c_green=$'\e[38;2;166;227;161m'
  local c_teal=$'\e[38;2;148;226;213m'
  local c_blue=$'\e[38;2;137;180;250m'
  local c_sub=$'\e[38;2;166;173;200m'

  local mem_info load_info up_info docker_info l1 l5
  mem_info=$(awk '/MemTotal:/ {t=$2} /MemAvailable:/ {a=$2} END {if(t>0) printf "%.1f / %.1f GiB (%d%%)", (t-a)/1048576, t/1048576, int((t-a)*100/t)}' /proc/meminfo 2>/dev/null)
  read -r l1 l5 _ < /proc/loadavg 2>/dev/null
  load_info="${l1:-0.00} · ${l5:-0.00}"
  up_info=$(awk '{d=int($1/86400); h=int(($1%86400)/3600); m=int(($1%3600)/60); if(d>0) printf "%dd %dh %dm",d,h,m; else if(h>0) printf "%dh %dm",h,m; else printf "%dm",m}' /proc/uptime 2>/dev/null)
  if [[ -S /var/run/docker.sock ]] && command -v curl >/dev/null 2>&1; then
    docker_info=$(curl -s --max-time 0.15 --unix-socket /var/run/docker.sock "http://localhost/info" 2>/dev/null | grep -o '"ContainersRunning":[0-9]*' | cut -d: -f2)
    [[ -n "$docker_info" ]] && docker_info="${docker_info} running" || docker_info="inactive"
  else
    docker_info="n/a"
  fi

  print -r -- ""
  print -r -- "   ${c_dark}.--.${c_reset}      ${c_sap}  ${USER}@${HOST:-$(hostname -s)}${c_reset}"
  print -r -- "  ${c_dark}|${c_white}o${c_ylw}_${c_white}o${c_dark} |${c_reset}     ${c_mauve}  OS${c_reset}      ${c_sub}Ubuntu 26.04 LTS · GNOME 50${c_reset}"
  print -r -- "  ${c_dark}|${c_ylw}:_/${c_dark} |${c_reset}     ${c_green}  Load${c_reset}    ${c_sub}${load_info} (up ${up_info})${c_reset}"
  print -r -- " ${c_dark}//   \\ \\${c_reset}    ${c_teal}󰍛  RAM${c_reset}     ${c_sub}${mem_info}${c_reset}"
  print -r -- "${c_dark}(|     | )${c_reset}   ${c_blue}  Docker${c_reset}  ${c_sub}${docker_info}${c_reset}"
  print -r -- "${c_ylw}/'\_   _/\`\\${c_reset}  ${c_ylw}  Shell${c_reset}   ${c_sub}zsh ${ZSH_VERSION} · starship${c_reset}"
  print -r -- "${c_ylw}\___)=(___/${c_reset}"
}

if [[ -o interactive && -t 1 && -z "${VSCODE_RESOLVING_ENVIRONMENT:-}${ANTIGRAVITY_SOURCE_METADATA:-}${CLAUDECODE:-}${ZSH_NO_TUX:-}" ]]; then
  tux
fi
