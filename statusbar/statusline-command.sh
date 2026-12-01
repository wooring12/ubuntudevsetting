#!/bin/bash
# Antigravity CLI (agy) & Claude Code statusLine script
exec 3<&0
timeout 1.5 python3 - 2>/dev/null << 'PYEOF' || true
import datetime, json, os, shutil, signal, sys

sys.excepthook = lambda *_args: sys.exit(0)

raw = ""
try:
    with os.fdopen(3, "r", encoding="utf-8", errors="ignore") as f_in:
        raw = f_in.read()
except Exception:
    raw = ""

try:
    d = json.loads(raw) if raw.strip() else {}
except Exception:
    d = {}
if not isinstance(d, dict):
    d = {}

conv_id = str(d.get("conversation_id") or d.get("session_id") or "")

RESET = "\033[0m"
BOLD = "\033[1m"
DIM = "\033[2m"
SEP = f"{DIM} │ {RESET}"

FG_STAR = "\033[38;5;75m"
FG_MODEL = "\033[38;5;117m"
FG_OK = "\033[38;5;114m"
FG_WARN = "\033[38;5;221m"
FG_CRIT = "\033[38;5;204m"
FG_TOKEN = "\033[38;5;250m"
FG_CACHE = "\033[38;5;114m"
FG_TIER = "\033[38;5;183m"
FG_QUOTA = "\033[38;5;221m"
FG_PATH = "\033[38;5;110m"
FG_MUTE = "\033[38;5;245m"


def fmt_tokens(val):
    try:
        n = float(val or 0)
    except Exception:
        n = 0.0
    if n >= 1000000:
        m = n / 1000000.0
        s = f"{m:.2f}".rstrip("0").rstrip(".")
        return f"{s}M"
    elif n >= 1000:
        return f"{int(round(n / 1000.0))}k"
    return f"{int(n)}"


def fmt_dur(sec):
    try:
        s = int(float(sec))
    except Exception:
        return ""
    if s <= 0:
        return ""
    days = s // 86400
    hours = (s % 86400) // 3600
    mins = (s % 3600) // 60
    if days > 0:
        return f"{days}d{hours:02d}h"
    return f"{hours}h{mins:02d}m"


def fmt_bytes(num_bytes):
    try:
        n = float(num_bytes)
    except Exception:
        return ""
    if n < 0:
        return ""
    tb = 1024.0 ** 4
    gb = 1024.0 ** 3
    mb = 1024.0 ** 2
    kb = 1024.0
    if n >= tb:
        s = f"{n / tb:.1f}".rstrip("0").rstrip(".")
        return f"{s}T"
    if n >= gb:
        g = n / gb
        if g >= 10.0:
            return f"{int(round(g))}G"
        s = f"{g:.1f}".rstrip("0").rstrip(".")
        return f"{s}G"
    if n >= mb:
        return f"{int(round(n / mb))}M"
    if n >= kb:
        return f"{int(round(n / kb))}K"
    return f"{int(n)}B"


# 1. Model: ✦ Gemini 4 Neon (XHigh)
m_obj = d.get("model")
if isinstance(m_obj, dict):
    model_name = m_obj.get("display_name") or m_obj.get("id") or "Model"
    effort = m_obj.get("effort") or ""
elif isinstance(m_obj, str) and m_obj:
    model_name = m_obj
    effort = ""
else:
    model_name = "Model"
    effort = ""

if not effort and isinstance(d.get("effort"), dict):
    effort = d["effort"].get("level") or ""

if effort and "(" not in model_name:
    eff_map = {"low": "Low", "medium": "Medium", "high": "High", "xhigh": "XHigh", "max": "Max"}
    model_name = f"{model_name} ({eff_map.get(str(effort).lower(), str(effort).capitalize())})"

seg_model = f"{FG_STAR}✦{RESET} {FG_MODEL}{BOLD}{model_name}{RESET}"

# 2. Context Window: CTX █░░░░░░░ 7% (78k/1.05M)
cw = d.get("context_window") or d.get("context") or {}
in_tok = cw.get("total_input_tokens") or cw.get("input_tokens") or 0
out_tok = cw.get("total_output_tokens") or cw.get("output_tokens") or 0
win_size = cw.get("context_window_size") or 0
if not win_size or int(win_size) <= 0:
    ml = model_name.lower()
    win_size = 200000 if any(k in ml for k in ("claude", "sonnet", "opus")) else 1048576

cur = cw.get("current_usage") or {}
cur_in = (
    (cur.get("input_tokens") or 0)
    + (cur.get("cache_read_input_tokens") or 0)
    + (cur.get("cache_creation_input_tokens") or 0)
)
ctx_tokens = cur_in if cur_in > 0 else in_tok

used_pct = cw.get("used_percentage")
if used_pct is None:
    if cw.get("remaining_percentage") is not None:
        used_pct = max(0.0, 100.0 - float(cw["remaining_percentage"]))
    elif win_size > 0:
        used_pct = (float(ctx_tokens) * 100.0) / float(win_size)
    else:
        used_pct = 0.0
used_int = max(0, min(100, int(round(float(used_pct)))))
if used_int == 0 and ctx_tokens > 0 and win_size > 0:
    used_int = max(1, int(round(float(ctx_tokens) * 100.0 / float(win_size))))

bar_w = 8
filled = max(0, min(bar_w, int(round(used_int * bar_w / 100.0))))
if used_int > 0 and filled == 0:
    filled = 1
bar = "█" * filled + "░" * (bar_w - filled)

if used_int >= 80 or d.get("exceeds_200k_tokens"):
    c_ctx = FG_CRIT
elif used_int >= 50:
    c_ctx = FG_WARN
else:
    c_ctx = FG_OK

seg_ctx = f"CTX {c_ctx}{bar} {used_int}%{RESET} {FG_MUTE}({fmt_tokens(ctx_tokens)}/{fmt_tokens(win_size)}){RESET}"

# 3. I/O & Cache: ↓74k ↑16k cache 96%
pc = d.get("prompt_cache") or {}
if pc.get("hit_ratio") is not None:
    cache_pct = int(round(float(pc["hit_ratio"]) * 100.0))
elif cur:
    cr = float(cur.get("cache_read_input_tokens") or 0)
    tot_c = cr + float(cur.get("input_tokens") or 0) + float(cur.get("cache_creation_input_tokens") or 0)
    cache_pct = int(round((cr / tot_c) * 100.0)) if tot_c > 0 else 0
else:
    cache_pct = 0

disp_in = in_tok if in_tok > 0 else ctx_tokens
seg_io = f"{FG_TOKEN}↓{fmt_tokens(disp_in)} ↑{fmt_tokens(out_tok)}{RESET} {FG_MUTE}cache{RESET} {FG_CACHE}{cache_pct}%{RESET}"

# 4. Plan Tier: Ultra
tier = d.get("plan_tier") or (d.get("output_style") or {}).get("name") or "Ultra"
seg_tier = f"{FG_TIER}{BOLD}{tier}{RESET}"

line1 = SEP.join([seg_model, seg_ctx, seg_io, seg_tier])

# Line 2: ⚡ 5h:97%(4h09m) 7d:97%(6d23h) 3P-5h:100% │ 📁 ~ │ #6ddfc2a9 │ v1.5.15 │ 08:59
q_parts = []
quota = d.get("quota")
rl = d.get("rate_limits")
if isinstance(quota, dict) and quota:
    key_map = [
        ("gemini-5h", "5h"),
        ("gemini-weekly", "7d"),
        ("3p-5h", "3P-5h"),
        ("3p-weekly", "3P-7d"),
    ]
    seen = set()
    for k, label in key_map:
        if k in quota and isinstance(quota[k], dict):
            seen.add(k)
            v = quota[k]
            rem = None
            if v.get("remaining_fraction") is not None:
                rem = int(round(float(v["remaining_fraction"]) * 100.0))
            elif v.get("remaining_percentage") is not None:
                rem = int(round(float(v["remaining_percentage"])))
            elif v.get("used_percentage") is not None:
                rem = 100 - int(round(float(v["used_percentage"])))
            if rem is not None:
                dur_s = fmt_dur(v.get("reset_in_seconds"))
                q_parts.append(f"{label}:{rem}%({dur_s})" if dur_s else f"{label}:{rem}%")
    for k, v in quota.items():
        if k in seen or not isinstance(v, dict):
            continue
        rem = None
        if v.get("remaining_fraction") is not None:
            rem = int(round(float(v["remaining_fraction"]) * 100.0))
        elif v.get("remaining_percentage") is not None:
            rem = int(round(float(v["remaining_percentage"])))
        if rem is not None:
            dur_s = fmt_dur(v.get("reset_in_seconds"))
            q_parts.append(f"{k}:{rem}%({dur_s})" if dur_s else f"{k}:{rem}%")
elif isinstance(rl, dict) and rl:
    now_ts = datetime.datetime.now().timestamp()
    for k, label in [("five_hour", "5h"), ("seven_day", "7d")]:
        v = rl.get(k)
        if isinstance(v, dict) and v.get("used_percentage") is not None:
            rem = max(0, 100 - int(round(float(v["used_percentage"]))))
            resets_at = v.get("resets_at")
            dur_s = fmt_dur(float(resets_at) - now_ts) if resets_at else ""
            q_parts.append(f"{label}:{rem}%({dur_s})" if dur_s else f"{label}:{rem}%")

if q_parts:
    seg_quota = f"{FG_QUOTA}⚡{RESET} {FG_TOKEN}{' '.join(q_parts)}{RESET}"
else:
    seg_quota = f"{FG_QUOTA}⚡{RESET} {FG_TOKEN}CTX:{100 - used_int}%{RESET}"

ws = d.get("workspace")
cwd = (ws.get("current_dir") if isinstance(ws, dict) else None) or d.get("cwd") or ""
if not cwd:
    try:
        cwd = os.getcwd()
    except Exception:
        cwd = ""
home = os.path.expanduser("~")
try:
    abs_cwd = os.path.abspath(cwd) if cwd else ""
    abs_home = os.path.abspath(home)
    if not abs_cwd or abs_cwd == abs_home:
        disp_path = "~"
    elif abs_cwd.startswith(abs_home + os.sep):
        rel = os.path.relpath(abs_cwd, abs_home)
        parts = rel.split(os.sep)
        disp_path = "~/" + parts[-1] if len(parts) == 1 else "~/…/" + parts[-1]
    else:
        disp_path = os.path.basename(abs_cwd.rstrip("/")) or "/"
except Exception:
    disp_path = "~"


def is_remote_or_fuse_mount(path):
    try:
        abs_path = os.path.abspath(path)
        best_mp = ""
        best_fs = ""
        with open("/proc/mounts", "r", encoding="utf-8", errors="ignore") as mf:
            for line in mf:
                parts = line.split()
                if len(parts) < 3:
                    continue
                mp = parts[1].replace("\\040", " ")
                fs = parts[2]
                if abs_path == mp or abs_path.startswith(mp.rstrip("/") + "/"):
                    if len(mp) >= len(best_mp):
                        best_mp = mp
                        best_fs = fs
        if not best_fs:
            return False
        return best_fs.startswith("fuse.") or best_fs in {
            "nfs", "nfs4", "cifs", "smb3", "smbfs", "9p", "davfs", "afs", "ceph", "glusterfs"
        }
    except Exception:
        return True


def _alarm_timeout(_signum, _frame):
    raise TimeoutError()


disk_tag = ""
try:
    target_dir = cwd
    if target_dir and not is_remote_or_fuse_mount(target_dir):
        prev_handler = signal.signal(signal.SIGALRM, _alarm_timeout)
        signal.setitimer(signal.ITIMER_REAL, 0.25)
        try:
            while target_dir and not os.path.exists(target_dir):
                parent = os.path.dirname(target_dir)
                if parent == target_dir:
                    break
                target_dir = parent
            if target_dir and not is_remote_or_fuse_mount(target_dir):
                du = shutil.disk_usage(target_dir)
                free_s = fmt_bytes(du.free)
                if free_s:
                    avail_tot = du.used + du.free
                    disk_used_pct = (du.used * 100.0 / avail_tot) if avail_tot > 0 else 0.0
                    if du.free < 5 * (1024 ** 3) or disk_used_pct >= 95.0:
                        c_disk = FG_CRIT
                    elif du.free < 15 * (1024 ** 3) or disk_used_pct >= 90.0:
                        c_disk = FG_WARN
                    else:
                        c_disk = FG_MUTE
                    disk_tag = f" {c_disk}({free_s}){RESET}"
        finally:
            signal.setitimer(signal.ITIMER_REAL, 0)
            signal.signal(signal.SIGALRM, prev_handler)
except Exception:
    disk_tag = ""

seg_path = f"📁 {FG_PATH}{BOLD}{disp_path}{RESET}{disk_tag}"

short_id = (conv_id.split("-")[0] if conv_id else "new")[:8]
seg_id = f"{FG_MUTE}#{short_id}{RESET}"

ver = d.get("version") or "1.5.15"
if not str(ver).startswith("v"):
    ver = f"v{ver}"
seg_ver = f"{FG_MUTE}{ver}{RESET}"

now_hm = datetime.datetime.now().strftime("%H:%M")
seg_time = f"{FG_MUTE}{now_hm}{RESET}"

line2 = SEP.join([seg_quota, seg_path, seg_id, seg_ver, seg_time])

print(line1)
print(line2)
PYEOF
