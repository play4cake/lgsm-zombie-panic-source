<p align="center"><img src="docs/banner.png" alt="Zombie Panic! Source dedicated server" width="100%"></p>

<p align="center"><a href="#english">🇬🇧 English</a> · <a href="#russian">🇷🇺 Русский</a></p>

<p align="center">
  <a href="https://github.com/play4cake/lgsm-zombie-panic-source/releases"><img src="https://img.shields.io/github/v/release/play4cake/lgsm-zombie-panic-source?style=flat-square&amp;color=7cc4ff&amp;labelColor=231b4a" alt="Release"></a>
  <a href="https://github.com/play4cake/lgsm-zombie-panic-source/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/play4cake/lgsm-zombie-panic-source/ci.yml?branch=main&amp;label=CI&amp;style=flat-square&amp;labelColor=231b4a" alt="CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/play4cake/lgsm-zombie-panic-source?style=flat-square&amp;color=a99be0&amp;labelColor=231b4a" alt="License: MIT"></a>
  <img src="https://img.shields.io/badge/game-Zombie_Panic!_Source-5f9e3a?style=flat-square&amp;labelColor=231b4a" alt="Zombie Panic! Source">
  <img src="https://img.shields.io/badge/LinuxGSM-zpsserver-2f6f4f?style=flat-square&amp;labelColor=231b4a" alt="LinuxGSM">
  <img src="https://img.shields.io/badge/Docker-compose-2496ED?logo=docker&amp;logoColor=white&amp;style=flat-square&amp;labelColor=231b4a" alt="Docker">
  <img src="https://img.shields.io/badge/Podman-Quadlet-892CA0?logo=podman&amp;logoColor=white&amp;style=flat-square&amp;labelColor=231b4a" alt="Podman">
  <img src="https://img.shields.io/badge/mode-vanilla_or_bots-9bd15b?style=flat-square&amp;labelColor=231b4a" alt="Vanilla or bots">
</p>

<p align="center">
  <img src="docs/badges/achievements.svg" alt="Steam achievements work in vanilla mode">
  <img src="docs/badges/bots.svg" alt="15 bots and one free slot in bots mode">
  <img src="docs/badges/maps.svg" alt="27 maps in the cycle, 25 with nav meshes">
  <img src="docs/badges/health-check.svg" alt="Health check that notices a crash loop">
  <img src="docs/badges/languages.svg" alt="Documentation in English and Russian">
</p>

<a id="contents"></a>

## 📖 Contents · Содержание

| 🇬🇧 English | 🇷🇺 Русский |
| --- | --- |
| [🧟 Zombie Panic! Source dedicated server](#english) | [🧟 Выделенный сервер Zombie Panic! Source](#russian) |
| [✨ What you get](#en-what-you-get) | [✨ Что внутри](#ru-what-you-get) |
| [🧟 Vanilla or bots](#en-vanilla-or-bots) | [🧟 Ваниль или боты](#ru-vanilla-or-bots) |
| [📦 What you need](#en-what-you-need) | [📦 Что нужно](#ru-what-you-need) |
| [🚀 Start with Docker](#en-start-with-docker) | [🚀 Запуск в Docker](#ru-start-with-docker) |
| [🦭 Start with Podman](#en-start-with-podman) | [🦭 Запуск в Podman](#ru-start-with-podman) |
| [🧰 Without compose: docker run, podman run](#en-without-compose) | [🧰 Без compose: docker run, podman run](#ru-without-compose) |
| [🔗 How to join](#en-how-to-join) | [🔗 Как подключиться](#ru-how-to-join) |
| [⚙️ Settings (.env)](#en-settings-env) | [⚙️ Настройки (.env)](#ru-settings-env) |
| [🗺️ Maps, votes and chat](#en-maps-and-chat) | [🗺️ Карты, голосования и чат](#ru-maps-and-chat) |
| [🤖 Bots in detail](#en-bots) | [🤖 Подробнее о ботах](#ru-bots) |
| [🔄 Updates](#en-updates) | [🔄 Обновления](#ru-updates) |
| [🛠️ Useful commands](#en-useful-commands) | [🛠️ Полезные команды](#ru-useful-commands) |
| [❓ Problems](#en-problems) | [❓ Если что-то не так](#ru-problems) |
| [🙏 Thanks](#en-thanks) | [🙏 Спасибо](#ru-thanks) |

<a id="english"></a>

# 🧟 Zombie Panic! Source dedicated server

A ready Zombie Panic! Source server for Linux. It runs in a container with [LinuxGSM](https://linuxgsm.com),
on Docker or Podman.

One repo, two kinds of server: **vanilla** with Steam achievements, or **bots** that fill the empty slots.
These are the same settings we run on our own servers.

| | At a glance |
| --- | --- |
| 🎮 Game | Zombie Panic! Source, 16 slots, 45 minutes per map |
| 🗺️ Maps | 27 stock maps with votes in the chat: `rtv`, `nominate` |
| 🔑 Setup | two runs of `setup.sh`: before the first start and after the download |
| 🐳 Runs on | LinuxGSM image pinned by digest, with Docker compose, `docker run`, `podman run` or Podman Quadlet |
| 📦 Needs | about 2 GB of free RAM, 15 GB of disk, a free GSLT token, UDP 27015 |

<a id="en-what-you-get"></a>
## ✨ What you get

- 🔀 **Two modes.** `MODE="vanilla"` or `MODE="bots"` in `.env`, the rest is done by `setup.sh`.
- 💥 **The crash is fixed.** The game needs old 32-bit libraries that the image doesn't have. `setup.sh` adds them.
- 🏆 **Achievements work.** Vanilla mode keeps the server clean and removes a false "Custom" label from the server browser (a bug in game version 3.3.1).
- 🤖 **Bots that know the maps.** NavBot with human-like profiles and ready nav meshes for 25 stock maps.
- 🩺 **Honest health check.** It notices a crash loop, not only a missing process.
- 🐳 **Docker or 🦭 Podman.** `compose.yaml` for Docker, a Quadlet unit for Podman.
- 🔒 **No secrets in git.** The token and passwords live in `.env`, which is in `.gitignore`.

<p align="center"><img src="docs/how-it-works.png" alt="How it works: setup.sh writes the LinuxGSM config, the container downloads the game, setup.sh --finish adds the 32-bit libraries and our files; then vanilla mode with achievements or bots mode with SourceMod and NavBot" width="100%"></p>

<a id="en-vanilla-or-bots"></a>
## 🧟 Vanilla or bots

| | 🧟 `vanilla` | 🤖 `bots` |
| --- | --- | --- |
| Steam achievements | ✅ yes | ❌ no |
| Label in the server browser | `ZPS 3.3.1` | `ZPS 3.3.1 Custom` |
| Plugins | no addons, only the game's own scripts and two small ones of ours | Metamod, SourceMod, NavBot, helper plugins |
| Players | people only | 15 bots, one slot is always free. When people join, bots leave |
| First map | `zpo_frozenheart` | `zpo_keretti` |

Both modes: 16 slots, 45 minutes per map, 27 stock maps, all-talk on, AFK kick off.
There are no achievements with bots because the game turns them off when a bot is on the server.

<p align="center"><img src="docs/bots-slots.png" alt="16 slots in bots mode: 15 bots and a free slot when nobody plays, 14 bots with one player, 11 with four, 5 with ten, no bots with fifteen or sixteen" width="100%"></p>

Want both? Clone the repo twice and give the second copy its own `PORT`, `CONTAINER_NAME` and `GSLT`.

<a id="en-what-you-need"></a>
## 📦 What you need

- 🐧 An x86_64 Linux server with about 2 GB of free RAM and 15 GB of free disk
- 🐳 Docker with the compose plugin, **or** 🦭 Podman 5+ (for Quadlet)
- 🐍 `python3`, `curl` and `tar` on the server
- 🔑 A free Game Server Login Token (GSLT), app ID **17500**: [steamcommunity.com/dev/managegameservers](https://steamcommunity.com/dev/managegameservers)
- 🔓 UDP port **27015** open in your firewall and forwarded on your router

> 🔒 The GSLT is tied to your Steam account. Don't share it and don't put it in git. One token works for one server.
> LinuxGSM passes it on the command line, so other users of the same host can see it in `ps`.

<a id="en-start-with-docker"></a>
## 🚀 Start with Docker

```bash
git clone https://github.com/play4cake/lgsm-zombie-panic-source.git zps
cd zps
cp .env.example .env
nano .env
sudo ./setup.sh
docker compose up -d
sudo ./setup.sh --finish
```

- In `.env` set the mode, the server name and the GSLT. Keep the quotes.
- `setup.sh` writes the LinuxGSM config.
- `docker compose up -d` starts the container, and it downloads the game, about 7.4 GB.
- `setup.sh --finish` waits for the download, sets up the game and restarts the server.

<p align="center"><img src="docs/terminal-setup.svg" alt="Animated terminal: setup.sh, docker compose up, setup.sh --finish and check-vanilla.sh with the result vanilla" width="100%"></p>

Don't skip the last step. Until then the server restarts in a loop with "Segmentation fault", that's expected.

Watch it: `docker compose logs -f`

Docker with SELinux turned on: add `:Z` to the end of the `volumes` line in `compose.yaml`.

<a id="en-start-with-podman"></a>
## 🦭 Start with Podman

```bash
cp .env.example .env
nano .env
sudo ./setup.sh --podman
sudo systemctl start lgsm-zps
sudo ./setup.sh --finish
```

- In `.env` set the mode, the server name and the GSLT. For `DATA_DIR` an absolute path is best, for example `/opt/zps`.
- `setup.sh --podman` also installs `/etc/containers/systemd/lgsm-zps.container`.

The server starts again after a reboot on its own. Logs: `journalctl -u lgsm-zps -f`

<a id="en-without-compose"></a>
## 🧰 Without compose: docker run, podman run

`podman compose up -d` works with the same `compose.yaml` (Podman needs `podman-compose` or the Docker compose plugin for that).

No compose at all? This is the same container in one command. `.env` and `setup.sh` stay as they are:

```bash
sudo ./setup.sh
set -a; . ./.env; set +a
docker run -d --name "${CONTAINER_NAME:-lgsm-zps}" --restart unless-stopped \
  --ulimit core=0 --security-opt seccomp=unconfined \
  -p "${PORT:-27015}:${PORT:-27015}/udp" \
  -v "$(readlink -m "${DATA_DIR:-./data}"):/data" \
  --health-cmd 'p=$(pgrep -xo srcds_linux) && [ $(ps -o etimes= -p $p) -ge 60 ] && ps -o stat= -p $p | grep -qv Z' \
  --health-interval 90s --health-timeout 10s --health-start-period 30m --health-retries 4 \
  --stop-timeout 60 --log-opt max-size=2m --log-opt max-file=5 \
  "$IMAGE"
```

- `setup.sh` writes the LinuxGSM config, as above.
- `set -a; . ./.env; set +a` loads the same `.env` that compose uses into your shell.

Then `sudo ./setup.sh --finish`, as above: it finds the container by its name, with or without compose.

- 🦭 **Podman:** the same command with `sudo podman run`. On SELinux systems (Fedora, RHEL, Rocky) write `/data:Z` instead of `/data`. After a reboot a `podman run` container starts again only with `podman-restart.service` turned on, so for a server the Quadlet unit above is better.
- 📜 Logs: `docker logs -f lgsm-zps`. Stop and remove: `docker rm -f lgsm-zps` (the game stays in `DATA_DIR`). Change the image: read [Updates](#en-updates) first, set the new `IMAGE` in `.env`, then `docker rm -f lgsm-zps` and run the commands above again.

<a id="en-how-to-join"></a>
## 🔗 How to join

- **Server browser:** look for your `SERVER_NAME`.
- **By IP:** open the game console (`~`) and type `connect your.server.ip:27015`.

<a id="en-settings-env"></a>
## ⚙️ Settings (.env)

| Setting | Default | What it means |
| --- | --- | --- |
| `MODE` | `vanilla` | `vanilla` or `bots` |
| `SERVER_NAME` | `My Zombie Panic Server` | Name in the server browser and in chat messages |
| `SERVER_PASSWORD` | empty | Password to join. Empty = public |
| `GSLT` | empty | Your Game Server Login Token. Keep it secret |
| `RCON_PASSWORD` | empty | Remote console. Empty = off. Its TCP port is not published, add it yourself if you need it |
| `MAX_PLAYERS` | `16` | Slots |
| `TIME_LIMIT` | `45` | Minutes per map |
| `DEFAULT_MAP` | empty | First map. Empty = depends on the mode |
| `BOT_COUNT` | `16` | How many bots to keep, up to 30. They never take the free slots |
| `BOT_FREE_SLOTS` | `1` | Slots that always stay free for people. When they run out, a bot leaves |
| `BOT_SKILL` | `1` | `0` easy, `1` normal, `2` hard, `3` expert |
| `PORT` | `27015` | Game port, UDP |
| `CLIENT_PORT` / `TV_PORT` | `27005` / `27020` | Used inside the container only |
| `LOG_DAYS` | `7` | How long LinuxGSM keeps logs |
| `DATA_DIR` | `./data` | Game files and logs. Starts with `./` or `/`, must be a separate folder |
| `CONTAINER_NAME` | `lgsm-zps` | Container name |
| `IMAGE` | v26.5.0 by digest | LinuxGSM image. See [Updates](#en-updates) before you change it |

After a change: `sudo ./setup.sh`, then `sudo ./setup.sh --finish`. It restarts the server.
If you changed `PORT`, `DATA_DIR` or `IMAGE`, recreate the container in between:
`docker compose up -d` (Podman: `sudo ./setup.sh --podman && sudo systemctl restart lgsm-zps`).

New `CONTAINER_NAME`? Remove the old container first: `docker compose down` before you edit `.env`
(Podman: `sudo systemctl stop lgsm-zps && sudo rm /etc/containers/systemd/lgsm-zps.container`).

<a id="en-maps-and-chat"></a>
## 🗺️ Maps, votes and chat

- 🗺️ Maps: [`config/mapcycle.txt`](config/mapcycle.txt), 27 of the 28 stock maps. `zpo_biotec` is left out: its script makes the server "Custom" until a restart.
- 🗳️ Votes: players type `rtv` to change the map, `nominate <map>` to suggest one, `nominatelist` to see the list.
- 💬 Chat messages: [`config/plugins/chat_messages.as.template`](config/plugins/chat_messages.as.template), one every 2 minutes.
- 🎛️ Game settings: [`config/zpsserver.cfg.template`](config/zpsserver.cfg.template).

<p align="center"><img src="docs/chat-and-votes.png" alt="Six chat messages, one every 2 minutes, and the vote commands rtv, nominate and nominatelist" width="100%"></p>

Edit these files, not the copies in `data/`, then run `sudo ./setup.sh --finish`.

<a id="en-bots"></a>
## 🤖 Bots in detail

`setup.sh --finish` downloads everything from the authors at fixed versions: Metamod:Source and SourceMod 1.12,
[NavBot](https://github.com/caxanga334/NavBot) 0.1.3-pr1 and the helper plugins. This repo adds:

| | |
| --- | --- |
| 🤖 [`zps_autobots`](bots/plugins/zps_autobots.sp) | Keeps bots on every map and frees a slot when people need it |
| 🧭 [`zps_navgen`](bots/plugins/zps_navgen.sp) | Makes nav meshes for maps that have none. Off by default, see below |
| 🗺️ [`bots/navmesh/`](bots/navmesh) | Ready nav meshes for 25 of the 27 maps |
| 🧠 [`bots/configs/navbot/`](bots/configs/navbot) | 20 "normal" profiles: slower aim, 0.3–0.45 s reaction, different hearing and character |
| 🎛️ [`bots/cfg/`](bots/cfg) | Settings of the helper plugins |

<p align="center"><img src="docs/maps.png" alt="27 maps of the cycle: 25 have a nav mesh for bots, zpo_aquatica and zpo_frozenheart do not" width="100%"></p>

Good to know:

- On `zpo_frozenheart` and `zpo_aquatica` bots just stand still: NavBot can't make a nav mesh for them. Remove these maps from `config/mapcycle.txt` if that bothers you.
- Some plugins are installed but off, in `addons/sourcemod/plugins/disabled`. To turn one on, move it to `plugins`. Updates keep your choice.
  - `zps_hlstatsx_helper` writes kills, chat and **players' IP addresses** to the log for HLstatsX statistics.
  - `sm_navbot_vote` lets players vote for bots, but `zps_autobots` brings the bots back after "remove bots".
- Change bot settings in `bots/` of this repo. Copies in the game folder are overwritten by `--finish`.
- **Nav mesh for a new map:** add the map to `config/mapcycle.txt`, run `--finish`, move `zps_navgen.smx` to `plugins`, then type in the server console: `sm plugins load zps_navgen`, `sm_autobots_count 0`, `sv_hibernate_when_empty 0`, `sm_navgen_auto 1`. When it's done, move the plugin back and restart the server.
- Admins: add yourself to `addons/sourcemod/configs/admins_simple.ini`. `setup.sh` keeps this file.

The game folder is `serverfiles/zps` inside `DATA_DIR`, by default `data/serverfiles/zps`.

**Back to vanilla:** set `MODE="vanilla"` in `.env`, then:

```bash
docker compose stop
cd data/serverfiles/zps/addons
sudo rm -r metamod sourcemod metamod.vdf metamod_x64.vdf
cd -
sudo ./setup.sh
docker compose up -d
sudo ./setup.sh --finish
```

- If you changed `DATA_DIR`, use your own path in the `cd` line.
- With Podman, use `sudo systemctl stop lgsm-zps` instead of `docker compose stop` and `sudo systemctl start lgsm-zps` instead of `docker compose up -d`.

<a id="en-updates"></a>
## 🔄 Updates

- 🎮 **Game:** LinuxGSM updates it on every start and checks once an hour. A big update can overwrite the map list and the plugin list, so run `sudo ./setup.sh --finish` after it.
- 🏷️ **"Custom" label:** the fix changes one byte in `server_srv.so` and only in the build it knows. After a game update it may print `WARN: unknown server_srv.so build` and leave the file alone. The label is cosmetic, achievements work with it too.
- 🐳 **Image:** pinned on purpose. v26.6.0 has another OpenSSL, and the server crashed in a loop with it. If you change `IMAGE`, test it first.
- 🛟 **Backup:** there is no world to save. Keep your `.env`, your changes in `config/` and `bots/`, and `admins_simple.ini`.

<a id="en-useful-commands"></a>
## 🛠️ Useful commands

| Command | What it does |
| --- | --- |
| `./zpsserver details` | Server info, ports, status. It also shows passwords, don't post it |
| `./zpsserver console` | Server console, leave with Ctrl+B then D |
| `./zpsserver send "changelevel zps_cinema"` | Change the map |
| `./zpsserver update` | Update the game now |

Run them inside the container: `docker exec -it -u linuxgsm lgsm-zps <command>`
(Podman: `sudo podman exec -it -u linuxgsm lgsm-zps <command>`).

Is the server still vanilla? `sudo tools/check-vanilla.sh`

<a id="en-problems"></a>
## ❓ Problems

- **"Segmentation fault" again and again.** Run `sudo ./setup.sh --finish`, it adds the missing libraries.
- **Not in the server browser.** Check `GSLT` (app ID 17500, not used by another server) and UDP 27015 in the firewall and on the router.
- **No achievements or "Custom" in vanilla mode.** Run `sudo tools/check-vanilla.sh`, it shows the reason.
- **No bots.** Give them 10–25 seconds after a map change, then run `sm plugins list` in the server console.
- **The container is "starting" or "unhealthy" for long.** The game is still downloading, or `--finish` has not been run yet.

<a id="en-thanks"></a>
## 🙏 Thanks

- [LinuxGSM](https://linuxgsm.com) and its [Docker images](https://github.com/GameServerManagers/docker-gameserver)
- [AlliedModders](https://www.alliedmods.net) for Metamod:Source and SourceMod
- [caxanga334](https://github.com/caxanga334) for NavBot and its plugins
- [DNA.styx](https://github.com/DNA-styx/ZPS-Helper-Plugins) for the ZPS helper plugins
- The Zombie Panic! Team for the game

Not affiliated with the Zombie Panic! Team or Valve. Our own files are under the [MIT license](LICENSE).
Third-party files: [THIRD-PARTY.md](THIRD-PARTY.md).

<p align="right"><a href="#contents">⬆️ Contents</a></p>

---

<a id="russian"></a>

# 🧟 Выделенный сервер Zombie Panic! Source

Готовый сервер Zombie Panic! Source для Linux. Работает в контейнере через [LinuxGSM](https://linuxgsm.com),
запускается в Docker или Podman.

Один репозиторий, два вида сервера: **ваниль** с ачивками Steam или **боты**, которые занимают пустые места.
Это те же настройки, что стоят на наших серверах.

| | Коротко |
| --- | --- |
| 🎮 Игра | Zombie Panic! Source, 16 мест, 45 минут на карту |
| 🗺️ Карты | 27 стандартных карт, голосования в чате: `rtv`, `nominate` |
| 🔑 Установка | два запуска `setup.sh`: до первого старта и после загрузки игры |
| 🐳 Где работает | образ LinuxGSM, закреплённый по digest: Docker compose, `docker run`, `podman run` или Podman Quadlet |
| 📦 Что нужно | около 2 ГБ свободной памяти, 15 ГБ на диске, бесплатный токен GSLT, UDP 27015 |

<a id="ru-what-you-get"></a>
## ✨ Что внутри

- 🔀 **Два режима.** `MODE="vanilla"` или `MODE="bots"` в `.env`, остальное делает `setup.sh`.
- 💥 **Вылет при запуске исправлен.** Игре нужны старые 32-битные библиотеки, которых нет в образе. `setup.sh` их добавляет.
- 🏆 **Ачивки работают.** В режиме ванили сервер остаётся чистым, а ложная метка «Custom» в списке серверов (баг версии 3.3.1) убирается.
- 🤖 **Боты знают карты.** NavBot с «человеческими» профилями и готовыми навмешами для 25 стандартных карт.
- 🩺 **Честная проверка здоровья.** Замечает цикл падений, а не только отсутствие процесса.
- 🐳 **Docker или 🦭 Podman.** `compose.yaml` для Docker и юнит Quadlet для Podman.
- 🔒 **Без секретов в git.** Токен и пароли лежат в `.env`, он в `.gitignore`.

<p align="center"><img src="docs/how-it-works.png" alt="Как устроено: setup.sh пишет конфиг LinuxGSM, контейнер скачивает игру, setup.sh --finish добавляет 32-битные библиотеки и наши файлы; дальше ваниль с ачивками или боты на SourceMod и NavBot" width="100%"></p>

<a id="ru-vanilla-or-bots"></a>
## 🧟 Ваниль или боты

| | 🧟 `vanilla` | 🤖 `bots` |
| --- | --- | --- |
| Ачивки Steam | ✅ да | ❌ нет |
| Метка в списке серверов | `ZPS 3.3.1` | `ZPS 3.3.1 Custom` |
| Плагины | без аддонов: скрипты самой игры и два наших маленьких | Metamod, SourceMod, NavBot, вспомогательные плагины |
| Игроки | только люди | 15 ботов, одно место всегда свободно. Когда заходят люди, боты уходят |
| Первая карта | `zpo_frozenheart` | `zpo_keretti` |

В обоих режимах: 16 мест, 45 минут на карту, 27 стандартных карт, общий голосовой чат, за AFK не выкидывает.
С ботами ачивок нет, потому что игра отключает их, когда на сервере есть бот.

<p align="center"><img src="docs/bots-slots.png" alt="16 мест в режиме ботов: 15 ботов и свободное место, когда никого нет, 14 ботов с одним игроком, 11 с четырьмя, 5 с десятью, без ботов с пятнадцатью и шестнадцатью" width="100%"></p>

Нужны оба? Склонируйте репозиторий дважды и задайте второй копии свои `PORT`, `CONTAINER_NAME` и `GSLT`.

<a id="ru-what-you-need"></a>
## 📦 Что нужно

- 🐧 Сервер на Linux (x86_64): около 2 ГБ свободной памяти и 15 ГБ на диске
- 🐳 Docker с плагином compose **или** 🦭 Podman 5+ (для Quadlet)
- 🐍 `python3`, `curl` и `tar` на сервере
- 🔑 Бесплатный токен игрового сервера (GSLT), app ID **17500**: [steamcommunity.com/dev/managegameservers](https://steamcommunity.com/dev/managegameservers)
- 🔓 Открытый UDP-порт **27015** на файрволе и проброс на роутере

> 🔒 GSLT привязан к вашему аккаунту Steam. Никому его не показывайте и не кладите в git. Один токен подходит для одного сервера.
> LinuxGSM передаёт его в командной строке, поэтому другие пользователи того же сервера видят его в `ps`.

<a id="ru-start-with-docker"></a>
## 🚀 Запуск в Docker

```bash
git clone https://github.com/play4cake/lgsm-zombie-panic-source.git zps
cd zps
cp .env.example .env
nano .env
sudo ./setup.sh
docker compose up -d
sudo ./setup.sh --finish
```

- В `.env` впишите режим, название сервера и GSLT. Кавычки оставьте.
- `setup.sh` создаёт конфиг LinuxGSM.
- `docker compose up -d` запускает контейнер, и он скачивает игру, около 7,4 ГБ.
- `setup.sh --finish` ждёт конца загрузки, настраивает игру и перезапускает сервер.

<p align="center"><img src="docs/terminal-setup.svg" alt="Анимированный терминал: setup.sh, docker compose up, setup.sh --finish и check-vanilla.sh с результатом vanilla" width="100%"></p>

Последний шаг обязателен. До него сервер перезапускается по кругу с ошибкой «Segmentation fault», это ожидаемо.

Посмотреть, что происходит: `docker compose logs -f`

Docker с включённым SELinux: допишите `:Z` в конец строки `volumes` в `compose.yaml`.

<a id="ru-start-with-podman"></a>
## 🦭 Запуск в Podman

```bash
cp .env.example .env
nano .env
sudo ./setup.sh --podman
sudo systemctl start lgsm-zps
sudo ./setup.sh --finish
```

- В `.env` впишите режим, название сервера и GSLT. Для `DATA_DIR` лучше абсолютный путь, например `/opt/zps`.
- `setup.sh --podman` ещё и ставит `/etc/containers/systemd/lgsm-zps.container`.

После перезагрузки сервер поднимется сам. Логи: `journalctl -u lgsm-zps -f`

<a id="ru-without-compose"></a>
## 🧰 Без compose: docker run, podman run

`podman compose up -d` работает с тем же `compose.yaml` (Podman'у для этого нужен `podman-compose` или плагин Docker compose).

Совсем без compose? Это тот же контейнер одной командой. `.env` и `setup.sh` остаются как есть:

```bash
sudo ./setup.sh
set -a; . ./.env; set +a
docker run -d --name "${CONTAINER_NAME:-lgsm-zps}" --restart unless-stopped \
  --ulimit core=0 --security-opt seccomp=unconfined \
  -p "${PORT:-27015}:${PORT:-27015}/udp" \
  -v "$(readlink -m "${DATA_DIR:-./data}"):/data" \
  --health-cmd 'p=$(pgrep -xo srcds_linux) && [ $(ps -o etimes= -p $p) -ge 60 ] && ps -o stat= -p $p | grep -qv Z' \
  --health-interval 90s --health-timeout 10s --health-start-period 30m --health-retries 4 \
  --stop-timeout 60 --log-opt max-size=2m --log-opt max-file=5 \
  "$IMAGE"
```

- `setup.sh` создаёт конфиг LinuxGSM, как выше.
- `set -a; . ./.env; set +a` загружает в вашу оболочку тот же `.env`, что и для compose.

Потом `sudo ./setup.sh --finish`, как выше: он находит контейнер по имени, с compose и без.

- 🦭 **Podman:** та же команда с `sudo podman run`. На системах с SELinux (Fedora, RHEL, Rocky) пишите `/data:Z` вместо `/data`. Контейнер из `podman run` после перезагрузки поднимется сам, только если включён `podman-restart.service`, поэтому для сервера лучше юнит Quadlet выше.
- 📜 Логи: `docker logs -f lgsm-zps`. Остановить и удалить: `docker rm -f lgsm-zps` (игра останется в `DATA_DIR`). Сменить образ: сначала прочитайте [«Обновления»](#ru-updates), впишите новый `IMAGE` в `.env`, потом `docker rm -f lgsm-zps` и снова команды выше.

<a id="ru-how-to-join"></a>
## 🔗 Как подключиться

- **Список серверов:** найдите своё название из `SERVER_NAME`.
- **По IP:** откройте консоль игры (`~`) и введите `connect ip.вашего.сервера:27015`.

<a id="ru-settings-env"></a>
## ⚙️ Настройки (.env)

| Настройка | По умолчанию | Что значит |
| --- | --- | --- |
| `MODE` | `vanilla` | `vanilla` (ваниль) или `bots` (боты) |
| `SERVER_NAME` | `My Zombie Panic Server` | Название в списке серверов и в сообщениях чата |
| `SERVER_PASSWORD` | пусто | Пароль на вход. Пусто = открытый сервер |
| `GSLT` | пусто | Ваш токен игрового сервера. Держите в секрете |
| `RCON_PASSWORD` | пусто | Удалённая консоль. Пусто = выключена. Её TCP-порт не открыт, при необходимости добавьте сами |
| `MAX_PLAYERS` | `16` | Количество мест |
| `TIME_LIMIT` | `45` | Минут на карту |
| `DEFAULT_MAP` | пусто | Первая карта. Пусто = зависит от режима |
| `BOT_COUNT` | `16` | Сколько ботов держать, до 30. Свободные места они не занимают |
| `BOT_FREE_SLOTS` | `1` | Сколько мест всегда свободно для людей. Когда они кончаются, бот уходит |
| `BOT_SKILL` | `1` | `0` лёгкие, `1` обычные, `2` сложные, `3` эксперты |
| `PORT` | `27015` | Игровой порт, UDP |
| `CLIENT_PORT` / `TV_PORT` | `27005` / `27020` | Используются только внутри контейнера |
| `LOG_DAYS` | `7` | Сколько дней LinuxGSM хранит логи |
| `DATA_DIR` | `./data` | Файлы игры и логи. Начинается с `./` или `/`, нужна отдельная папка |
| `CONTAINER_NAME` | `lgsm-zps` | Имя контейнера |
| `IMAGE` | v26.5.0 по digest | Образ LinuxGSM. Перед заменой прочитайте [«Обновления»](#ru-updates) |

После изменений: `sudo ./setup.sh`, затем `sudo ./setup.sh --finish`. Сервер перезапустится.
Если меняли `PORT`, `DATA_DIR` или `IMAGE`, между ними пересоздайте контейнер:
`docker compose up -d` (Podman: `sudo ./setup.sh --podman && sudo systemctl restart lgsm-zps`).

Новое имя в `CONTAINER_NAME`? Сначала уберите старый контейнер: `docker compose down` до правки `.env`
(Podman: `sudo systemctl stop lgsm-zps && sudo rm /etc/containers/systemd/lgsm-zps.container`).

<a id="ru-maps-and-chat"></a>
## 🗺️ Карты, голосования и чат

- 🗺️ Карты: [`config/mapcycle.txt`](config/mapcycle.txt), 27 из 28 стандартных. `zpo_biotec` убрана: её скрипт включает метку «Custom» до перезапуска.
- 🗳️ Голосования: игроки пишут `rtv`, чтобы сменить карту, `nominate <карта>`, чтобы предложить свою, `nominatelist`, чтобы увидеть список.
- 💬 Сообщения в чате: [`config/plugins/chat_messages.as.template`](config/plugins/chat_messages.as.template), по одному раз в 2 минуты.
- 🎛️ Настройки игры: [`config/zpsserver.cfg.template`](config/zpsserver.cfg.template).

<p align="center"><img src="docs/chat-and-votes.png" alt="Шесть сообщений в чате, по одному раз в 2 минуты, и команды голосований rtv, nominate и nominatelist" width="100%"></p>

Правьте эти файлы, а не копии в `data/`, затем запустите `sudo ./setup.sh --finish`.

<a id="ru-bots"></a>
## 🤖 Подробнее о ботах

`setup.sh --finish` скачивает всё у авторов, версии закреплены: Metamod:Source и SourceMod 1.12,
[NavBot](https://github.com/caxanga334/NavBot) 0.1.3-pr1 и вспомогательные плагины. Из этого репозитория добавляются:

| | |
| --- | --- |
| 🤖 [`zps_autobots`](bots/plugins/zps_autobots.sp) | Держит ботов на каждой карте и освобождает место, когда оно нужно людям |
| 🧭 [`zps_navgen`](bots/plugins/zps_navgen.sp) | Создаёт навмеши для карт, где их нет. По умолчанию выключен, см. ниже |
| 🗺️ [`bots/navmesh/`](bots/navmesh) | Готовые навмеши для 25 карт из 27 |
| 🧠 [`bots/configs/navbot/`](bots/configs/navbot) | 20 «обычных» профилей: медленнее целятся, реакция 0,3–0,45 с, разный слух и характер |
| 🎛️ [`bots/cfg/`](bots/cfg) | Настройки вспомогательных плагинов |

<p align="center"><img src="docs/maps.png" alt="27 карт цикла: у 25 есть навмеш для ботов, у zpo_aquatica и zpo_frozenheart его нет" width="100%"></p>

Полезно знать:

- На `zpo_frozenheart` и `zpo_aquatica` боты просто стоят: NavBot не может построить для них навмеш. Если мешает, уберите эти карты из `config/mapcycle.txt`.
- Часть плагинов установлена, но выключена и лежит в `addons/sourcemod/plugins/disabled`. Чтобы включить, перенесите файл в `plugins`. При обновлении ваш выбор сохраняется.
  - `zps_hlstatsx_helper` пишет в лог убийства, чат и **IP-адреса игроков** для статистики HLstatsX.
  - `sm_navbot_vote` даёт игрокам голосовать за ботов, но после «убрать ботов» `zps_autobots` вернёт их обратно.
- Настройки ботов меняйте в папке `bots/` этого репозитория. Копии в папке игры `--finish` перезаписывает.
- **Навмеш для новой карты:** добавьте карту в `config/mapcycle.txt`, запустите `--finish`, перенесите `zps_navgen.smx` в `plugins` и введите в консоли сервера: `sm plugins load zps_navgen`, `sm_autobots_count 0`, `sv_hibernate_when_empty 0`, `sm_navgen_auto 1`. Когда закончит, верните плагин обратно и перезапустите сервер.
- Админы: впишите себя в `addons/sourcemod/configs/admins_simple.ini`. `setup.sh` этот файл не трогает.

Папка игры: `serverfiles/zps` внутри `DATA_DIR`, по умолчанию `data/serverfiles/zps`.

**Вернуться на ваниль:** поставьте `MODE="vanilla"` в `.env`, затем:

```bash
docker compose stop
cd data/serverfiles/zps/addons
sudo rm -r metamod sourcemod metamod.vdf metamod_x64.vdf
cd -
sudo ./setup.sh
docker compose up -d
sudo ./setup.sh --finish
```

- Если меняли `DATA_DIR`, в строке с `cd` укажите свой путь.
- В Podman замените команды: `sudo systemctl stop lgsm-zps` вместо `docker compose stop` и `sudo systemctl start lgsm-zps` вместо `docker compose up -d`.

<a id="ru-updates"></a>
## 🔄 Обновления

- 🎮 **Игра:** LinuxGSM обновляет её при каждом старте и проверяет раз в час. Крупное обновление может перезаписать список карт и плагинов, после него запустите `sudo ./setup.sh --finish`.
- 🏷️ **Метка «Custom»:** исправление меняет один байт в `server_srv.so` и только в известной ему сборке. После обновления игры оно может написать `WARN: unknown server_srv.so build` и ничего не менять. Метка косметическая, ачивки работают и с ней.
- 🐳 **Образ:** закреплён намеренно. В v26.6.0 другой OpenSSL, с ним сервер падал по кругу. Если меняете `IMAGE`, сначала проверьте.
- 🛟 **Резервная копия:** мира здесь нет, сохранять нечего. Берегите `.env`, свои правки в `config/` и `bots/` и файл `admins_simple.ini`.

<a id="ru-useful-commands"></a>
## 🛠️ Полезные команды

| Команда | Что делает |
| --- | --- |
| `./zpsserver details` | Сведения о сервере, порты, статус. Показывает и пароли, не выкладывайте вывод |
| `./zpsserver console` | Консоль сервера, выход Ctrl+B, затем D |
| `./zpsserver send "changelevel zps_cinema"` | Сменить карту |
| `./zpsserver update` | Обновить игру прямо сейчас |

Команды запускаются внутри контейнера: `docker exec -it -u linuxgsm lgsm-zps <команда>`
(Podman: `sudo podman exec -it -u linuxgsm lgsm-zps <команда>`).

Сервер всё ещё ванильный? `sudo tools/check-vanilla.sh`

<a id="ru-problems"></a>
## ❓ Если что-то не так

- **«Segmentation fault» снова и снова.** Запустите `sudo ./setup.sh --finish`, он добавит недостающие библиотеки.
- **Сервера нет в списке.** Проверьте `GSLT` (app ID 17500, не занят другим сервером) и UDP 27015 на файрволе и роутере.
- **Нет ачивок или метка «Custom» в режиме ванили.** Запустите `sudo tools/check-vanilla.sh`, он покажет причину.
- **Нет ботов.** Подождите 10–25 секунд после смены карты, затем введите `sm plugins list` в консоли сервера.
- **Контейнер долго «starting» или «unhealthy».** Игра ещё качается или не выполнен шаг `--finish`.

<a id="ru-thanks"></a>
## 🙏 Спасибо

- [LinuxGSM](https://linuxgsm.com) и его [образы Docker](https://github.com/GameServerManagers/docker-gameserver)
- [AlliedModders](https://www.alliedmods.net) за Metamod:Source и SourceMod
- [caxanga334](https://github.com/caxanga334) за NavBot и плагины к нему
- [DNA.styx](https://github.com/DNA-styx/ZPS-Helper-Plugins) за вспомогательные плагины для ZPS
- Zombie Panic! Team за игру

Проект не связан с Zombie Panic! Team и Valve. Наши файлы под [лицензией MIT](LICENSE).
Сторонние файлы: [THIRD-PARTY.md](THIRD-PARTY.md).

<p align="right"><a href="#contents">⬆️ К содержанию</a></p>
