# Third-party files · Сторонние файлы

The [MIT license](LICENSE) covers the files written for this repository: `setup.sh`, `compose.yaml`, `podman/`,
`tools/`, `.env.example`, `bots/install-bots.sh`, our plugins in `bots/plugins/` and `config/plugins/`, the settings in
`bots/cfg/`, the nav meshes in `bots/navmesh/`, `config/lgsm-zpsserver.cfg.template`, `docs/` and the README.

## Based on other people's files

| File | Based on |
| --- | --- |
| `config/zpsserver.cfg.template`, `config/mapcycle.txt`, `config/default_plugins.json`, `config/rockthevote.json` | Config files that come with Zombie Panic! Source |
| `bots/configs/navbot/` | Config files of [NavBot](https://github.com/caxanga334/NavBot) by caxanga334, changed by us. This folder is under [GPL-3.0](LICENSES/GPL-3.0.txt), not MIT |

The game's config files stay under the terms of their authors.

## Downloaded, not included

`bots/install-bots.sh` downloads these from their authors, only for `MODE="bots"`:

| Project | License | Version |
| --- | --- | --- |
| [Metamod:Source](https://www.sourcemm.net) | zlib/libpng | 1.12.0, build 1228 |
| [SourceMod](https://www.sourcemod.net) | GPL-3.0 | 1.12.0, build 7259 |
| [NavBot](https://github.com/caxanga334/NavBot) by caxanga334 | GPL-3.0 | 0.1.3-pr1 |
| [navbot-plugins](https://github.com/caxanga334/navbot-plugins) by caxanga334 | GPL-3.0 | commit `eff5649` |
| [ZPS-Helper-Plugins](https://github.com/DNA-styx/ZPS-Helper-Plugins) by DNA.styx | no license file, all rights stay with the author | commit `157ca4c` |

`tools/fix-libs.sh` downloads libraries from the Ubuntu 18.04 and 24.04 archives. The game itself comes from Steam.

Zombie Panic! Source is made by the Zombie Panic! Team. This project is not affiliated with them, Valve or LinuxGSM.

---

[Лицензия MIT](LICENSE) относится к файлам, написанным для этого репозитория: `setup.sh`, `compose.yaml`, `podman/`,
`tools/`, `.env.example`, `bots/install-bots.sh`, наши плагины в `bots/plugins/` и `config/plugins/`, настройки в
`bots/cfg/`, навмеши в `bots/navmesh/`, `config/lgsm-zpsserver.cfg.template`, `docs/` и README.

Остальные конфиги в `config/` сделаны на основе файлов самой игры, права на них остаются за авторами. Папка
`bots/configs/navbot/` сделана на основе файлов NavBot (автор caxanga334) и распространяется под [GPL-3.0](LICENSES/GPL-3.0.txt), а не MIT.

Metamod:Source, SourceMod, NavBot и вспомогательные плагины в репозиторий не входят: установщик скачивает их у авторов
(таблица выше). Игра скачивается из Steam.

Zombie Panic! Source создана Zombie Panic! Team. Проект не связан с ними, с Valve и с LinuxGSM.
