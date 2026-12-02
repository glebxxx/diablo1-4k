<p align="center"><img src="assets/icon.png" width="120" alt="Diablo 4K"></p>

# Diablo 4K — Diablo 1 для macOS

![Diablo 1 на macOS в 4K](assets/banner.jpg)

**Классическая Diablo (1996) и дополнение Hellfire — нативно на macOS, в Full HD / 4K / 5K, полностью на русском.**

## ⬇️ Скачать

**[Diablo-4K-v1.0-macOS-Intel.dmg](https://github.com/glebxxx/diablo1-4k/raw/main/download/Diablo-4K-v1.0-macOS-Intel.dmg)** — один файл, около 10 МБ.

Для Mac на Intel, macOS 13.3 и новее. На Apple Silicon запускается через Rosetta 2. Файл лежит в папке [`download/`](download/) и в [релизах](https://github.com/glebxxx/diablo1-4k/releases/latest).

## Установка

1. Откройте `.dmg` и перетащите **Diablo 4K** в «Программы».
2. В том же окне откройте **«Добавить файлы игры»** и выберите, откуда их взять:
   - папка с **вашей** Diablo: GOG, диск, другой компьютер;
   - установщик [GOG](https://www.gog.com/game/diablo) для Windows (`setup_diablo_….exe`) — помощник распакует его сам, нужен `brew install innoextract`;
   - **бесплатная демо-версия** (shareware) — помощник скачает её с GitHub DevilutionX. В ней два первых уровня подземелья и только Воин.

   Там же можно скачать русскую озвучку. В конце нажмите «Запустить Diablo 4K».
3. Приложения не подписаны Apple. Если macOS не даёт открыть помощника, нажмите на него правой кнопкой → «Открыть», а на macOS 15 и новее — «Системные настройки → Конфиденциальность и безопасность → Всё равно открыть».
4. Русский язык включается в игре: «Настройки → Язык».

Полной игры в образе нет: Diablo и Hellfire — платные игры Blizzard, их продаёт, например, GOG. Файлы можно положить и вручную в `~/Library/Application Support/diasurgical/devilution/`: `DIABDAT.MPQ` — Diablo; `hellfire.mpq`, `hfmonk.mpq`, `hfmusic.mpq`, `hfvoice.mpq` — Hellfire; [`ru.mpq`](https://github.com/diasurgical/devilutionx-assets/releases) — русская озвучка. Из Терминала то же самое делает `source/scripts/install-game-files.sh`.

## Что умеет

- **Родное приложение для Mac.** Без эмуляторов, Wine и виртуальных машин.
- **Full HD по умолчанию.** На Retina и 5K список разрешений помечает те, что ложатся на экран ровно, например `1080p (x3)` и `1620p (x2)`.
- **Бег в подземельях.** Клавиша **J** включает и выключает. Только в одиночной игре.
- **Зум мира.** **+** и **−** или Ctrl/Cmd + колесо мыши приближают и отдаляют мир, интерфейс при этом не меняется. По умолчанию мир идёт в том же масштабе, что и интерфейс.
- **Сглаживание пикселей.** Фильтры Scale2x и MMPX: «Настройки → Графика → Пост-фильтр».
- **Полностью на русском.** Интерфейс, тексты и озвучка.

Сохранения и настройки лежат там же, где у DevilutionX, поэтому старые герои подхватываются.

## Что в репозитории

| Папка | Что внутри |
|---|---|
| [`download/`](download/) | готовое приложение: `.dmg` |
| [`assets/`](assets/) | баннер, иконки, фон окна DMG |
| [`source/`](source/) | исходный код, патчи и скрипты сборки |

## Сборка из исходников

Нужны Xcode Command Line Tools (`xcode-select --install`), CMake 3.22 или новее и gettext для переводов (`brew install gettext`).

```bash
cd source
scripts/build.sh    # -> source/build/Diablo 4K.app
```

Подробности — в [source/BUILDING.md](source/BUILDING.md). Движок — это [DevilutionX](https://github.com/diasurgical/DevilutionX); все наши изменения лежат патчами в `source/patches/` и описаны в [source/MODIFICATIONS.md](source/MODIFICATIONS.md).

## Спасибо

- **[DevilutionX](https://github.com/diasurgical/DevilutionX)** — команде diasurgical и всем участникам: на их открытом движке держится весь проект.
- **Stream** — авторам локализации «Дьябло: Пламя ада»: их русская озвучка распространяется DevilutionX как `ru.mpq`.
- **Переводчикам DevilutionX** — за русский интерфейс и кириллические шрифты.

## Лицензия и оговорки

- Лицензия — **Sustainable Use License v1.0** ([LICENSE.md](LICENSE.md)): пользоваться и распространять можно только бесплатно и некоммерчески. Это изменённая версия DevilutionX, список изменений — в [source/MODIFICATIONS.md](source/MODIFICATIONS.md), сторонние библиотеки — в [source/NOTICE.md](source/NOTICE.md).
- Проект не связан с Blizzard Entertainment и с командой DevilutionX. *Diablo* и *Hellfire* — товарные знаки их владельцев.
- **Файлов игры здесь нет.** Нужна своя копия Diablo.

---

## English

**Classic Diablo (1996) + Hellfire as a native macOS app, in Full HD / 4K / 5K.** A fork of the open-source [DevilutionX](https://github.com/diasurgical/DevilutionX) engine.

- **Download:** [Diablo-4K-v1.0-macOS-Intel.dmg](https://github.com/glebxxx/diablo1-4k/raw/main/download/Diablo-4K-v1.0-macOS-Intel.dmg). Intel Macs, macOS 13.3+; Apple Silicon runs it through Rosetta 2.
- **Install:** drag **Diablo 4K** to Applications, then open **Add Game Files** in the same window. It installs the game files from your own copy (a game folder or the GOG installer) or downloads the free shareware demo from DevilutionX, plus the Russian voice-over if you want it. The apps are not notarized: if macOS refuses to open the helper, right-click → Open, or on macOS 15 and later use System Settings → Privacy & Security → Open Anyway. The full game is not included.
- **Added to DevilutionX:** Full HD by default, a correct Retina/5K resolution list, running in dungeons (**J**), world zoom (**+** / **−**, Ctrl/Cmd + wheel), Scale2x/MMPX pixel-art filters.
- **Build from source:** `cd source && scripts/build.sh`, see [source/BUILDING.md](source/BUILDING.md).
- **License:** Sustainable Use License v1.0, free and non-commercial use only. Not affiliated with Blizzard Entertainment. No game files are included.
