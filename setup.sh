#!/usr/bin/env bash
# EN: Prepares everything the Zombie Panic! Source container needs. Two steps, because LinuxGSM
#   downloads the game only into an empty folder:
#     1. before the first start: LinuxGSM config from .env (and the Podman unit)
#     2. after the download (--finish): libraries, game config, maps, plugins, bots
#
#   Usage:
#     sudo ./setup.sh             # step 1, then:  docker compose up -d
#     sudo ./setup.sh --podman    # step 1 + install the Quadlet unit, then:  systemctl start lgsm-zps
#     sudo ./setup.sh --finish    # step 2: waits for the download, then restarts the server
#     ./setup.sh --dry-run        # show what step 1 would write, change nothing
#
#   Changed .env? Run step 1 and then --finish again.
# RU: Готовит всё, что нужно контейнеру Zombie Panic! Source. Шагов два, потому что LinuxGSM
#   скачивает игру только в пустую папку:
#     1. до первого запуска: конфиг LinuxGSM из .env (и юнит Podman)
#     2. после скачивания (--finish): библиотеки, конфиг игры, карты, плагины, боты
#
#   Запуск:
#     sudo ./setup.sh             # шаг 1, затем:  docker compose up -d
#     sudo ./setup.sh --podman    # шаг 1 + установить юнит Quadlet, затем:  systemctl start lgsm-zps
#     sudo ./setup.sh --finish    # шаг 2: ждёт скачивания, затем перезапускает сервер
#     ./setup.sh --dry-run        # показать, что записал бы шаг 1, ничего не менять
#
#   Изменили .env? Снова выполните шаг 1, а затем --finish.
set -euo pipefail
HERE="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
cd "$HERE"

DRY_RUN=0; PODMAN=0; FINISH=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --podman)  PODMAN=1 ;;
    --finish)  FINISH=1 ;;
    -h|--help)
      case ${LC_ALL:-${LC_MESSAGES:-${LANG:-}}} in ru*) l=RU ;; *) l=EN ;; esac
      awk -v l="$l:" 'NR > 1 && !/^#/ {exit} /^# (EN|RU): / {on = $2 == l; sub(/(EN|RU): /, "")} on {sub(/^# ?/, ""); print}' "$0"
      exit 0 ;;
    *) echo "Unknown option: $arg (try --help)" >&2; exit 2 ;;
  esac
done

say()  { printf '\033[1;32m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }
(( ! (DRY_RUN && FINISH) )) || die "--dry-run works only for step 1"
(( DRY_RUN )) || [[ $EUID -eq 0 ]] || die "run it with sudo (game files belong to uid 1000)"

# --- settings · настройки -------------------------------------------------
ENV_FILE=.env
if [[ ! -f .env ]]; then
  if (( DRY_RUN )); then ENV_FILE=.env.example
  else
    ( umask 077; cp .env.example .env )
    [[ -z "${SUDO_UID:-}" ]] || chown "$SUDO_UID:${SUDO_GID:-$SUDO_UID}" .env
    say "Created .env from .env.example - fill it in, then run setup.sh again"; exit 0
  fi
fi
(( DRY_RUN )) || chmod 600 .env   # it has the token and passwords · там токен и пароли

VARS="MODE SERVER_NAME SERVER_PASSWORD GSLT RCON_PASSWORD MAX_PLAYERS TIME_LIMIT DEFAULT_MAP BOT_COUNT
      BOT_FREE_SLOTS BOT_SKILL PORT CLIENT_PORT TV_PORT LOG_DAYS DATA_DIR CONTAINER_NAME IMAGE"
for v in $VARS; do printf -v "$v" '%s' ''; done
# EN: .env is read as plain text, nothing in it is executed
# RU: .env читается как простой текст, ничего из него не выполняется
n=0
while IFS= read -r line || [[ -n "$line" ]]; do
  n=$((n + 1)); line="${line%$'\r'}"
  [[ "$line" =~ ^[[:space:]]*(#|$) ]] && continue
  if [[ "$line" =~ ^([A-Z_]+)=\"([^\"]*)\"[[:space:]]*$ || "$line" =~ ^([A-Z_]+)=([^\"\'[:space:]#]*)[[:space:]]*$ ]]; then
    k="${BASH_REMATCH[1]}"; val="${BASH_REMATCH[2]}"
  else
    die "$ENV_FILE line $n: write it as NAME=\"value\""
  fi
  [[ " ${VARS//$'\n'/ } " == *" $k "* ]] || { warn "$ENV_FILE line $n: unknown setting $k, skipped"; continue; }
  [[ "$val" != *[\'\`\$\\]* ]] || die "$k: do not use ' \` \$ or \\ in values"
  printf -v "$k" '%s' "$val"
done < "$ENV_FILE"

for v in $VARS; do
  case "$v" in SERVER_PASSWORD|GSLT|RCON_PASSWORD|DEFAULT_MAP) ;; *) [[ -n "${!v}" ]] || die "$v is empty in $ENV_FILE" ;; esac
done
[[ "$MODE" == vanilla || "$MODE" == bots ]] || die "MODE must be vanilla or bots"
for v in MAX_PLAYERS TIME_LIMIT BOT_COUNT BOT_FREE_SLOTS BOT_SKILL PORT CLIENT_PORT TV_PORT LOG_DAYS; do
  [[ "${!v}" =~ ^[0-9]{1,5}$ ]] || die "$v must be a number"
done
(( BOT_SKILL <= 3 )) || die "BOT_SKILL must be 0, 1, 2 or 3"
(( BOT_COUNT <= 30 )) || die "BOT_COUNT must be 30 or less"
[[ -n "$DEFAULT_MAP" ]] || { if [[ "$MODE" == bots ]]; then DEFAULT_MAP=zpo_keretti; else DEFAULT_MAP=zpo_frozenheart; fi; }
[[ "$DEFAULT_MAP" =~ ^[A-Za-z0-9_-]+$ ]] || die "DEFAULT_MAP: only the map name, for example zps_cinema"
[[ "$CONTAINER_NAME" =~ ^[A-Za-z0-9][A-Za-z0-9_.-]*$ ]] || die "CONTAINER_NAME: letters, digits, _ . -"
[[ "$IMAGE" =~ ^[A-Za-z0-9][A-Za-z0-9._/:@-]*$ ]] || die "IMAGE: not an image name"
if [[ -z "$GSLT" ]]; then
  warn "GSLT is empty. The server starts, but Steam may not list it. Token: https://steamcommunity.com/dev/managegameservers"
else
  [[ "$GSLT" =~ ^[A-Fa-f0-9]{32}$ ]] || die "GSLT must be 32 characters, 0-9 and A-F (the token, not its memo)"
fi

# EN: The data folder changes its owner to uid 1000, so be strict about what it can be
# RU: У папки данных владельцем становится uid 1000, поэтому строго проверяем, что это за папка
[[ "$DATA_DIR" =~ ^(/|\./|\.\./)[A-Za-z0-9._/-]+$ ]] || die "DATA_DIR must start with / or ./ and have only letters, digits, . _ - /"
DATA_DIR="$(realpath -m -- "$DATA_DIR")"
[[ "$DATA_DIR" =~ ^/[^/]+/.+ ]] || die "DATA_DIR=$DATA_DIR is a top-level folder. Use a separate one, for example /opt/zps"
case "$DATA_DIR/" in
  /etc/*|/usr/*|/bin/*|/sbin/*|/lib*/*|/boot/*|/dev/*|/proc/*|/sys/*|/run/*) die "DATA_DIR=$DATA_DIR is inside a system folder" ;;
esac
[[ "$HERE/" != "$DATA_DIR/"* ]] || die "DATA_DIR must not contain this repo"
if [[ -d "$DATA_DIR" && -n "$(ls -A "$DATA_DIR")" && ! -d "$DATA_DIR/config-lgsm" ]]; then
  die "$DATA_DIR is not empty and is not a LinuxGSM data folder. Use an empty one"
fi

# --- helpers · вспомогательное ------------------------------------
render() {  # render <template>  -> stdout, replaces @VAR@ · render <шаблон>  -> stdout, заменяет @VAR@
  local line v
  while IFS= read -r line || [[ -n "$line" ]]; do
    for v in $VARS; do line="${line//"@$v@"/"${!v}"}"; done
    printf '%s\n' "$line"
  done < "$1"
}
# EN: Runs a command inside the data folder as uid 1000 ("linuxgsm" in the image). The game can write
#   there, so root must not: a symlink left by a hacked server could point to a host file.
# RU: Выполняет команду в папке данных от uid 1000 ("linuxgsm" в образе). Игра может туда писать,
#   поэтому root писать не должен: ссылка от взломанного сервера может вести на файл хоста.
as_game() { ( cd "$DATA_DIR" && exec setpriv --reuid=1000 --regid=1000 --clear-groups -- "$@" ); }
# EN: put <path inside the data folder> <mode>  (content from stdin)
# RU: put <путь внутри папки данных> <режим>  (содержимое из stdin)
put() {
  if (( DRY_RUN )); then
    echo "----- $DATA_DIR/$1 ($2)"; sed -E 's/^(gslt=").+"/\1(hidden)"/'; echo "-----"; return
  fi
  # shellcheck disable=SC2016
  as_game bash -c 'set -e; d="$(dirname "$1")"; mkdir -p "$d"; t="$(mktemp "$d/.put.XXXXXX")"
    cat > "$t"; chmod "$2" "$t"; mv -fT "$t" "$1"' _ "$1" "$2"
}
command -v setpriv >/dev/null || die "setpriv is not installed (package util-linux)"
UNIT="/etc/containers/systemd/$CONTAINER_NAME.container"

# --- step 1: LinuxGSM config · шаг 1: конфиг LinuxGSM ---------------------
if (( ! FINISH )); then
  (( DRY_RUN )) || { mkdir -p "$DATA_DIR"; chown 1000:1000 "$DATA_DIR"; }
  say "LinuxGSM config -> $DATA_DIR/config-lgsm/zpsserver/zpsserver.cfg"
  render config/lgsm-zpsserver.cfg.template | put config-lgsm/zpsserver/zpsserver.cfg 0600

  if (( PODMAN )); then
    say "Podman Quadlet -> $UNIT"
    if (( DRY_RUN )); then
      render podman/lgsm-zps.container.template
    else
      mkdir -p "$(dirname "$UNIT")"
      render podman/lgsm-zps.container.template > "$UNIT"; chmod 644 "$UNIT"
      systemctl daemon-reload
    fi
    START="sudo systemctl start $CONTAINER_NAME"
  else
    START="docker compose up -d"
  fi
  cat <<NEXT

  Mode: $MODE    Name: $SERVER_NAME    First map: $DEFAULT_MAP
  Open this port: $PORT/udp

  Next:
    $START
    sudo ./setup.sh --finish     # waits for the download (about 7.4 GB), then sets up the game
NEXT
  exit 0
fi

# --- step 2: after the game is installed · шаг 2: после установки игры ----
ENGINE=""
running() { command -v "$1" >/dev/null && [[ "$("$1" inspect -f '{{.State.Running}}' "$CONTAINER_NAME" 2>/dev/null)" == true ]]; }
if [[ -f "$UNIT" ]] && running podman; then ENGINE=podman
elif running docker; then ENGINE=docker
elif running podman; then ENGINE=podman
else die "container $CONTAINER_NAME is not running. Start it first, then run --finish"
fi

Z=serverfiles/zps
installed() { [[ -f "$DATA_DIR/$Z/gameinfo.txt" && -f "$DATA_DIR/$Z/cfg/zpsserver.cfg" ]]; }
say "Waiting for the game to be installed (up to 60 minutes)"
for ((i = 0; i < 360; i++)); do if installed; then break; fi; sleep 10; done
installed || die "the game is not installed yet. Look at: $ENGINE logs $CONTAINER_NAME"

if [[ ! -e "$DATA_DIR/$Z/bin/libldap_r-2.4.so.2" || ! -e "$DATA_DIR/$Z/bin/libsqlite3.so.0" ]]; then
  say "32-bit libraries (the game crashes without them)"
  "$ENGINE" exec -i -u root "$CONTAINER_NAME" bash -s < tools/fix-libs.sh
fi

say "Game config, map list, chat and vote plugins"
render config/zpsserver.cfg.template | put "$Z/cfg/zpsserver.cfg" 0600
# EN: the game keeps it with CRLF
# RU: игра хранит этот файл с CRLF
tr -d '\r' < config/mapcycle.txt | sed 's/$/\r/' | put "$Z/mapcycle.txt" 0644
put "$Z/default_plugins.json" 0644 < config/default_plugins.json
put "$Z/data/custom/rockthevote.json" 0644 < config/rockthevote.json
put "$Z/data/scripts/plugins/fix_custom_flag.as" 0644 < config/plugins/fix_custom_flag.as
render config/plugins/chat_messages.as.template | put "$Z/data/scripts/plugins/chat_messages.as" 0644

if [[ "$MODE" == bots ]]; then
  say "Bots: SourceMod + NavBot"
  BOT_COUNT="$BOT_COUNT" BOT_FREE_SLOTS="$BOT_FREE_SLOTS" BOT_SKILL="$BOT_SKILL" bash bots/install-bots.sh "$DATA_DIR/$Z"
else
  if [[ -n "$(find "$DATA_DIR/$Z/addons" \( -name '*.so' -o -name '*.vdf' \) -print -quit 2>/dev/null)" ]]; then
    warn "Bot plugins are still in $DATA_DIR/$Z/addons. See \"Back to vanilla\" in the README."
  fi
  if command -v python3 >/dev/null; then
    say "False Custom label"
    as_game python3 - "$Z/bin/server_srv.so" < tools/fix-custom-label.py || warn "the label fix failed, the server works without it"
  else
    warn "python3 is not installed, so the false Custom label is not fixed"
  fi
fi

say "Restart"
if [[ "$ENGINE" == podman && -f "$UNIT" ]]; then
  systemctl restart "$CONTAINER_NAME"
else
  "$ENGINE" restart "$CONTAINER_NAME" >/dev/null
fi
cat <<DONE

  Done. The server is up in 1-2 minutes.
  Connect from the game console:  connect your.server.ip:$PORT
  Status:  $ENGINE exec -it -u linuxgsm $CONTAINER_NAME ./zpsserver details
DONE
