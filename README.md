<p align="center"><img src="assets/icon.png" width="120" alt="Diablo 4K"></p>

# Diablo 4K — Diablo 1 для macOS

![Diablo 1 на macOS в 4K](assets/banner.jpg)

**Классическая Diablo (1996) и дополнение Hellfire — нативно на macOS, в Full HD / 4K / 5K, полностью на русском.**

## ⬇️ Скачать

**[Diablo-4K-v1.0-macOS-Intel.dmg](https://github.com/glebxxx/diablo1-4k/raw/main/download/Diablo-4K-v1.0-macOS-Intel.dmg)** — около 10 МБ.

Для Mac на Intel, macOS 13.3 и новее. На Apple Silicon запускается через Rosetta 2. Файл лежит в папке [`download/`](download/) и в [релизах](https://github.com/glebxxx/diablo1-4k/releases/latest).

## Установка

1. Откройте `.dmg` и перетащите **Diablo 4K** в «Программы».
2. Первый запуск: приложение не подписано Apple, поэтому нажмите на него правой кнопкой → «Открыть». Если macOS не пускает, откройте «Системные настройки → Конфиденциальность и безопасность → Всё равно открыть» или выполните в Терминале:
   ```bash
   xattr -dr com.apple.quarantine "/Applications/Diablo 4K.app"
   ```
3. Положите файлы игры из **вашей** копии Diablo (например, с [GOG](https://www.gog.com/game/diablo)) в папку `~/Library/Application Support/diasurgical/devilution/`:
   - `DIABDAT.MPQ` — сама Diablo;
   - `hellfire.mpq`, `hfmonk.mpq`, `hfmusic.mpq`, `hfvoice.mpq` — Hellfire;
   - [`ru.mpq`](https://github.com/diasurgical/devilutionx-assets/releases) — русская озвучка, по желанию.

   Установщик GOG распаковывается прямо на Mac, без Windows: `brew install innoextract`, затем `source/scripts/install-gog-data.sh "<путь к setup_diablo_*.exe>"`.
4. Русский язык включается в игре: «Настройки → Язык».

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
| [`assets/`](assets/) | баннер и иконка |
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
- **Install:** drag **Diablo 4K** to Applications. The app is not notarized: on first launch right-click → Open, or on macOS 15 and later use System Settings → Privacy & Security → Open Anyway (or the `xattr` command above). Copy `DIABDAT.MPQ` (and the Hellfire MPQs) from **your own** copy of the game into `~/Library/Application Support/diasurgical/devilution/`.
- **Added to DevilutionX:** Full HD by default, a correct Retina/5K resolution list, running in dungeons (**J**), world zoom (**+** / **−**, Ctrl/Cmd + wheel), Scale2x/MMPX pixel-art filters.
- **Build from source:** `cd source && scripts/build.sh`, see [source/BUILDING.md](source/BUILDING.md).
- **License:** Sustainable Use License v1.0, free and non-commercial use only. Not affiliated with Blizzard Entertainment. No game files are included.
