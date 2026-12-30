#!/usr/bin/env bash
# EN: Checks that a ZPS server is still vanilla, so Steam achievements work. Read-only.
#
#   Usage:  sudo tools/check-vanilla.sh [data folder] [port]      (default: DATA_DIR and PORT from .env)
#   Exit code: 0 = vanilla, 1 = something is wrong, 2 = could not check
# RU: Проверяет, что сервер ZPS остаётся vanilla и достижения Steam работают. Только чтение.
#
#   Запуск:  sudo tools/check-vanilla.sh [папка данных] [порт]      (по умолчанию DATA_DIR и PORT из .env)
#   Код возврата: 0 = vanilla, 1 = что-то не так, 2 = проверить не удалось
set -u
cd "$(dirname "$(readlink -f "$0")")/.." || exit 2
from_env() { sed -nE "s/^$1=\"?([^\"[:space:]]*)\"?[[:space:]]*\$/\1/p" .env 2>/dev/null | tail -1; }
DIR="${1:-$(from_env DATA_DIR)}"; DIR="${DIR:-./data}"
PORT="${2:-$(from_env PORT)}"; PORT="${PORT:-27015}"
Z="$DIR/serverfiles/zps"
bad=0
ok()   { printf '  [OK]   %s\n' "$*"; }
fail() { printf '  [FAIL] %s\n' "$*"; bad=1; }

[[ -d "$Z" ]] || { echo "no folder $Z"; exit 2; }
echo "ZPS: $DIR (port $PORT)"

# EN: 1. any .so or .vdf in addons = custom server
# RU: 1. любой .so или .vdf в addons = сервер custom
mods="$(find "$Z/addons" \( -name '*.so' -o -name '*.vdf' \) 2>/dev/null | head -3)"
if [[ -z "$mods" ]]; then ok "addons: no plugins"; else fail "addons: plugins found, for example ${mods%%$'\n'*}"; fi

# EN: 2. zpo_biotec turns custom settings on until the next restart
# RU: 2. zpo_biotec включает настройки custom до следующего перезапуска
if [[ ! -f "$Z/mapcycle.txt" ]]; then
  fail "mapcycle.txt: no such file"
elif grep -qiE '^[[:space:]]*zpo_biotec[[:space:]]*$' "$Z/mapcycle.txt" 2>/dev/null; then
  fail "mapcycle.txt: zpo_biotec makes the server Custom"
else
  ok "mapcycle.txt: $(grep -c . "$Z/mapcycle.txt" 2>/dev/null) maps, no zpo_biotec"
fi

# EN: 3. built-in bots, cheats, SourceTV (it counts as a bot)
# RU: 3. встроенные боты, читы, SourceTV (считается ботом)
if [[ ! -r "$Z/cfg/zpsserver.cfg" ]]; then
  fail "zpsserver.cfg: can't read it (run with sudo?)"
elif grep -qE '^[[:space:]]*(sv_zps_bot_enable|sv_cheats|sv_testmode|tv_enable)[[:space:]]+"?1' "$Z/cfg/zpsserver.cfg" 2>/dev/null; then
  fail "zpsserver.cfg: bots, cheats, test mode or SourceTV are on"
else
  ok "zpsserver.cfg: no bots, no cheats"
fi

# EN: 4. ask the running server what it calls itself (A2S_INFO)
# RU: 4. спросить у работающего сервера, как он себя называет (A2S_INFO)
desc="$(python3 - "$PORT" <<'PY' 2>/dev/null
import socket, sys
addr = ("127.0.0.1", int(sys.argv[1]))
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
s.settimeout(3)
q = b"\xff\xff\xff\xffTSource Engine Query\x00"
s.sendto(q, addr)
d = s.recv(1400)
if d[4:5] == b"A":  # challenge: repeat the question with it · challenge: повторить запрос с ним
    s.sendto(q + d[5:9], addr)
    d = s.recv(1400)
f = d[6:].split(b"\x00")  # name, map, folder, game description · имя, карта, папка, описание игры
print(f[3].decode("utf-8", "replace") + " | " + f[1].decode("utf-8", "replace"))
PY
)"
if [[ -z "$desc" ]]; then
  echo "  [??]   no answer on 127.0.0.1:$PORT (is the server running?)"
  (( bad )) || exit 2
elif [[ "$desc" == *Custom* ]]; then
  fail "server says: $desc"
else
  ok "server says: $desc"
fi

if (( bad )); then echo "Result: NOT vanilla"; else echo "Result: vanilla"; fi
exit "$bad"
