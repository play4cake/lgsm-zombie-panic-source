#!/usr/bin/env bash
# EN: Installs the bot stack into a ZPS server: Metamod:Source, SourceMod, NavBot and helper plugins.
#   Everything is downloaded from the authors at fixed versions. This repo only adds our own
#   plugins, settings and nav meshes. setup.sh --finish runs this script for MODE="bots".
#
#   Usage:  bots/install-bots.sh <path to serverfiles/zps>
#   Settings from the environment: BOT_COUNT (16), BOT_FREE_SLOTS (1), BOT_SKILL (1)
#
#   Safe to run again. The downloads are skipped if the same versions are already there.
#   SourceMod's own configs (admins, databases...) are kept. Everything from bots/ is copied again
#   on every run, so edit the files in bots/, not the copies in the game folder.
# RU: Ставит на сервер ZPS всё для ботов: Metamod:Source, SourceMod, NavBot и вспомогательные плагины.
#   Всё скачивается у авторов, версии закреплены. Этот репозиторий добавляет только наши
#   плагины, настройки и навмеши. Скрипт запускает setup.sh --finish при MODE="bots".
#
#   Запуск:  bots/install-bots.sh <путь к serverfiles/zps>
#   Настройки из окружения: BOT_COUNT (16), BOT_FREE_SLOTS (1), BOT_SKILL (1)
#
#   Можно запускать повторно. Если те же версии уже стоят, скачивание пропускается.
#   Собственные конфиги SourceMod (админы, базы данных...) сохраняются. Всё из bots/ копируется заново
#   при каждом запуске, поэтому правьте файлы в bots/, а не копии в папке игры.
set -euo pipefail
HERE="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
Z="${1:?usage: bots/install-bots.sh <path to serverfiles/zps>}"
BOT_COUNT="${BOT_COUNT:-16}"; BOT_FREE_SLOTS="${BOT_FREE_SLOTS:-1}"; BOT_SKILL="${BOT_SKILL:-1}"

# --- versions (the set our own server runs) · версии (набор, который работает на нашем сервере) ---
MM_URL=https://github.com/alliedmodders/metamod-source/releases/download/1.12.0.1228/mmsource-1.12.0-git1228-linux.tar.gz
MM_SHA=29f60bb40154fb4d9d0020ee35347c8359eeaf493dc4fdd7182873cf51f83f47
SM_URL=https://github.com/alliedmodders/sourcemod/releases/download/1.12.0.7259/sourcemod-1.12.0-git7259-linux.tar.gz
SM_SHA=1025717c46119c15c6e73fd9b4a190fd8da480987307d133e1281eb9a6f5c91c
NB_URL=https://github.com/caxanga334/NavBot/releases/download/0.1.3-pr1/navbot-linux-sm-stable-0.1.3-pr1.tar.gz
NB_SHA=3eeb32e6fbb23a255e68c3b91b3babe679cb0f6fc31f38a6829c904ee291e409
# EN: These two have no releases, so they are pinned to a commit
# RU: У этих двух нет релизов, поэтому они закреплены по коммиту
NBP_COMMIT=eff56498dc06656b3731f0bc5b5ada7c3c52e03c   # caxanga334/navbot-plugins · репозиторий caxanga334/navbot-plugins
DNA_COMMIT=157ca4ce142a4f7505b17bf76074409e7a59a9bf   # DNA-styx/ZPS-Helper-Plugins · репозиторий DNA-styx/ZPS-Helper-Plugins
STACK="mm1228 sm7259 navbot0.1.3-pr1 ${NBP_COMMIT:0:10} ${DNA_COMMIT:0:10}"

# EN: NavBot plugins that we build from source
# RU: Плагины NavBot, которые собираются из исходников
NBP_PLUGINS="navbot_quota navbot_hearing zps_nav_blockers zps_objective_support"
# EN: ZPS helper plugins: on, and installed but off (move from plugins/disabled to plugins to turn on)
# RU: Вспомогательные плагины ZPS: включённые и установленные, но выключенные (чтобы включить, перенесите из plugins/disabled в plugins)
DNA_ON="sm_firstplayer_restart zps_beacon_lastbot zps_bot_panic zps_bot_volunteer_zombie
        zps_callout_suppress zps_navbot_actions zps_navbot_followme
        zps_navbot_voicedrop zps_navbot_zombie_skills"
# EN:   sm_navbot_vote      changes NavBot's own quota, zps_autobots would put the bots back
#     zps_hlstatsx_helper logs players' IP addresses and chat, needed only for HLstatsX
# RU: sm_navbot_vote      меняет собственную квоту NavBot, а zps_autobots вернул бы ботов обратно
#   zps_hlstatsx_helper записывает IP-адреса и чат игроков, нужен только для HLstatsX
DNA_OFF="sm_navbot_vote zps_hlstatsx_helper zps_fireloopfix zps_player_id zps_restart_vote"

say() { printf '  -> %s\n' "$*"; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
[[ -f "$Z/gameinfo.txt" ]] || die "$Z is not a ZPS folder (no gameinfo.txt)"
for v in BOT_COUNT BOT_FREE_SLOTS BOT_SKILL; do [[ "${!v}" =~ ^[0-9]+$ ]] || die "$v must be a number"; done
for c in curl tar sha256sum setpriv; do command -v "$c" >/dev/null || die "$c is not installed"; done
[[ "$(uname -m)" == x86_64 ]] || die "the plugin compiler needs an x86_64 host"

SM="$Z/addons/sourcemod"
STAMP=addons/sourcemod/.bot-stack
# EN: Files are written as uid 1000 (the game's user), never as root: see as_game in setup.sh
# RU: Файлы записываются от uid 1000 (пользователь игры), никогда от root: см. as_game в setup.sh
as_game() {
  if [[ $EUID -eq 0 ]]; then ( cd "$Z" && exec setpriv --reuid=1000 --regid=1000 --clear-groups -- "$@" )
  else ( cd "$Z" && exec "$@" ); fi
}
install_tree() { tar cf - -C "$1" . | as_game tar xf - --no-same-owner --no-overwrite-dir --warning=no-timestamp; }
stamp() { printf '%s\n' "$1" | as_game bash -c 'mkdir -p addons/sourcemod && cat > "$1"' _ "$STAMP"; }
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT

get() {  # get <file> <url> [sha256] · get <файл> <адрес> [sha256]
  say "download ${2##*/}"
  curl -fsSL --retry 3 -o "$W/$1" "$2"
  [[ -z "${3:-}" ]] || echo "$3  $W/$1" | sha256sum -c --quiet || die "wrong checksum: $2"
}
build() {  # build <source.sp> <output.smx> · build <исходник.sp> <результат.smx>
  local log="$W/build.log"
  "$W/new/addons/sourcemod/scripting/spcomp64" "$1" -i"$W/new/addons/sourcemod/scripting/include" \
    -i"$(dirname "$1")/include" -o"$2" > "$log" 2>&1 || { cat "$log" >&2; die "could not build $(basename "$1")"; }
  say "built $(basename "$2")"
}

state="$(as_game cat "$STAMP" 2>/dev/null || true)"
if [[ "$state" == "$STACK" ]]; then
  say "Metamod, SourceMod, NavBot and plugins are already installed"
else
  mkdir -p "$W/new" "$W/nbp" "$W/dna"
  get mm.tgz "$MM_URL" "$MM_SHA"
  get sm.tgz "$SM_URL" "$SM_SHA"
  get nb.tgz "$NB_URL" "$NB_SHA"
  get nbp.tgz "https://codeload.github.com/caxanga334/navbot-plugins/tar.gz/$NBP_COMMIT"
  get dna.tgz "https://codeload.github.com/DNA-styx/ZPS-Helper-Plugins/tar.gz/$DNA_COMMIT"
  for f in mm sm nb; do tar xzf "$W/$f.tgz" -C "$W/new" --no-same-owner; done
  tar xzf "$W/nbp.tgz" -C "$W/nbp" --strip-components=1 --no-same-owner
  tar xzf "$W/dna.tgz" -C "$W/dna" --strip-components=1 --no-same-owner

  N="$W/new/addons/sourcemod"
  # EN: helper plugins: each one is a folder with addons/sourcemod inside
  # RU: вспомогательные плагины: каждый - папка, внутри которой addons/sourcemod
  for mode in on off; do
    if [[ $mode == on ]]; then list="$DNA_ON"; out="$N/plugins"; else list="$DNA_OFF"; out="$N/plugins/disabled"; fi
    for p in $list; do
      smx="$(find "$W/dna" -name "$p.smx" -print -quit)"
      [[ -n "$smx" ]] || die "$p.smx not found in ZPS-Helper-Plugins"
      ( cd "$(dirname "$smx")" && grep "  $p.smx\$" "$HERE/zps-helper-plugins.sha256" | sha256sum -c --quiet ) || die "wrong checksum: $p.smx"
      cp "$smx" "$out/"
      src="$(dirname "$(dirname "$smx")")"
      for d in gamedata translations; do
        [[ ! -d "$src/$d" ]] || cp -r "$src/$d/." "$N/$d/"
      done
    done
  done
  # EN: NavBot plugins and our own ones are built here
  # RU: плагины NavBot и наши собственные собираются здесь
  cp "$W"/nbp/gamedata/*.txt "$N/gamedata/"
  [[ ! -d "$W/nbp/translations" ]] || cp -r "$W/nbp/translations/." "$N/translations/"
  for p in $NBP_PLUGINS; do build "$W/nbp/scripting/$p.sp" "$N/plugins/$p.smx"; done
  build "$HERE/plugins/zps_autobots.sp" "$N/plugins/zps_autobots.smx"
  build "$HERE/plugins/zps_navgen.sp"   "$N/plugins/disabled/zps_navgen.smx"

  if [[ -d "$SM" && "$state" != installing ]]; then
    # EN: An upgrade: keep SourceMod's configs and the owner's choice of plugins
    # RU: Обновление: сохраняем конфиги SourceMod и выбор плагинов, сделанный владельцем
    say "older install found: SourceMod configs stay"
    while IFS= read -r f; do
      [[ ! -e "$SM/configs/${f#"$N/configs/"}" ]] || rm -f "$f"
    done < <(find "$N/configs" -path "$N/configs/navbot" -prune -o -type f -print)
    [[ ! -e "$Z/cfg/sourcemod/sourcemod.cfg" ]] || rm -f "$W/new/cfg/sourcemod/sourcemod.cfg"
    for f in "$N"/plugins/*.smx; do
      if [[ -e "$SM/plugins/disabled/${f##*/}" ]]; then mv "$f" "$N/plugins/disabled/"; fi
    done
    for f in "$N"/plugins/disabled/*.smx; do
      if [[ -e "$SM/plugins/${f##*/}" ]]; then mv "$f" "$N/plugins/"; fi
    done
    stamp upgrading
  else
    # EN: if this run is interrupted, the next one copies everything again
    # RU: если этот запуск прервётся, следующий скопирует всё заново
    stamp installing
  fi
  install_tree "$W/new"
  stamp "$STACK"
fi

# --- our settings, every run · наши настройки, при каждом запуске ---------
say "bot settings and nav meshes"
O="$W/ours"
mkdir -p "$O/addons/sourcemod/configs" "$O/addons/sourcemod/data/navbot/zps" "$O/cfg/sourcemod"
cp -r "$HERE/configs/navbot" "$O/addons/sourcemod/configs/"
cp "$HERE"/navmesh/* "$O/addons/sourcemod/data/navbot/zps/"
cp "$HERE"/cfg/*.cfg "$O/cfg/sourcemod/"
cat > "$O/cfg/sourcemod/zps_autobots.cfg" <<CFG
// Written by setup.sh --finish from .env
sm_autobots_count "$BOT_COUNT"
sm_autobots_delay "10.0"
sm_autobots_free_slots "$BOT_FREE_SLOTS"
CFG
# EN: two lines of ours at the end of sourcemod.cfg
# RU: две наши строки в конце sourcemod.cfg
as_game sed '/^\/\/ lgsm-zps-bots begin/,/^\/\/ lgsm-zps-bots end/d' cfg/sourcemod/sourcemod.cfg > "$O/cfg/sourcemod/sourcemod.cfg"
cat >> "$O/cfg/sourcemod/sourcemod.cfg" <<CFG
// lgsm-zps-bots begin (written by setup.sh --finish)
sm_navbot_skill_level $BOT_SKILL
sm_navbot_movement_stuck_log 0
// lgsm-zps-bots end
CFG
chmod -R u=rwX,go=rX "$O"
install_tree "$O"
echo "OK: bots are installed (up to $BOT_COUNT bots, $BOT_FREE_SLOTS free slot(s), skill $BOT_SKILL)"
