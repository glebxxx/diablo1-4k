#!/usr/bin/env bash
# Build the release disk image: Diablo 4K, the "Add Game Files" helper, a link to Applications, the read-me
# and the licences, laid out in a Finder window with the background from ../assets.
# Usage: scripts/make-dmg.sh [path/to/Diablo 4K.app] [output.dmg]
# Run it after scripts/build.sh. The first run needs internet access: pip installs dmgbuild into build/dmg/venv.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO="$(cd "$ROOT/.." && pwd)"
BUILD_DIR="${BUILD_DIR:-$ROOT/build}"
APP="${1:-$BUILD_DIR/Diablo 4K.app}"
OUT="${2:-$REPO/download/Diablo-4K-v1.0-macOS-Intel.dmg}"
WORK="$BUILD_DIR/dmg"
STAGE="$WORK/stage"
DOCS="Лицензии"

[ -d "$APP" ] || { echo "app not found: $APP (run scripts/build.sh first)" >&2; exit 1; }
[ -d "$BUILD_DIR/_deps" ] || { echo "no $BUILD_DIR/_deps: run scripts/build.sh first" >&2; exit 1; }
rm -rf "$STAGE"
mkdir -p "$STAGE/$DOCS"

# dmgbuild writes the Finder window layout itself, without scripting Finder.
if [ ! -x "$WORK/venv/bin/dmgbuild" ]; then
	python3 -m venv "$WORK/venv"
	"$WORK/venv/bin/pip" install --quiet --disable-pip-version-check 'dmgbuild==2.0.0'
fi

# 1. The game.
ditto "$APP" "$STAGE/Diablo 4K.app"

# 2. The helper: an AppleScript app around install-game-files.sh, named "Добавить файлы игры" on Russian systems.
HELPER="$STAGE/Add Game Files.app"
osacompile -o "$HELPER" "$ROOT/scripts/game-files-helper.applescript"
cp "$ROOT/scripts/install-game-files.sh" "$HELPER/Contents/Resources/"
cp "$REPO/assets/add-game-files.icns" "$HELPER/Contents/Resources/applet.icns"
PLIST="$HELPER/Contents/Info.plist"
/usr/libexec/PlistBuddy -c 'Delete :CFBundleIdentifier' "$PLIST" 2>/dev/null || true
/usr/libexec/PlistBuddy -c 'Add :CFBundleIdentifier string io.github.glebxxx.diablo1-4k.game-files' \
	-c 'Add :LSHasLocalizedDisplayName bool true' "$PLIST"
mkdir -p "$HELPER/Contents/Resources/en.lproj" "$HELPER/Contents/Resources/ru.lproj"
printf '"CFBundleName" = "Add Game Files";\n"CFBundleDisplayName" = "Add Game Files";\n' \
	>"$HELPER/Contents/Resources/en.lproj/InfoPlist.strings"
printf '"CFBundleName" = "Добавить файлы игры";\n"CFBundleDisplayName" = "Добавить файлы игры";\n' \
	>"$HELPER/Contents/Resources/ru.lproj/InfoPlist.strings"

# 3. Read-me and licences.
cp "$REPO/LICENSE.md" "$ROOT/MODIFICATIONS.md" "$ROOT/NOTICE.md" "$STAGE/$DOCS/"
python3 "$ROOT/scripts/third-party-licenses.py" "$BUILD_DIR" "$ROOT/devilutionx" "$STAGE/$DOCS/THIRD-PARTY-LICENSES.txt"
cat >"$STAGE/ПРОЧТИ — READ ME.txt" <<'EOF'
DIABLO 4K для macOS (Intel, macOS 13.3 и новее; на Apple Silicon — через Rosetta 2)
===================================================================================

1. Перетащите «Diablo 4K» в «Программы» (Applications).
2. Откройте «Добавить файлы игры» и выберите, откуда взять файлы игры:
     • папка с вашей Diablo (GOG, диск, другой компьютер);
     • установщик GOG для Windows (setup_diablo_….exe);
     • бесплатная демо-версия (shareware): её скачают с GitHub DevilutionX.
   Там же можно скачать русскую озвучку. В конце нажмите «Запустить Diablo 4K».
3. Приложения не подписаны Apple. Если macOS не даёт открыть помощника: правая кнопка мыши → «Открыть»,
   а на macOS 15 и новее — Системные настройки → Конфиденциальность и безопасность → «Всё равно открыть».

Файлы игры можно положить и вручную в папку ~/Library/Application Support/diasurgical/devilution/ :
   DIABDAT.MPQ — Diablo; hellfire.mpq, hfmonk.mpq, hfmusic.mpq, hfvoice.mpq — Hellfire;
   ru.mpq — русская озвучка (https://github.com/diasurgical/devilutionx-assets/releases).

Управление, которого нет в оригинале:
   J                              — бег в подземельях (вкл/выкл)
   + / −  или Ctrl/Cmd + колесо   — зум мира
   Настройки → Графика            — разрешение, фильтры сглаживания (Пост-фильтр)
Русский язык: Настройки → Язык.

Полной игры в образе нет: Diablo и Hellfire — игры Blizzard, их продаёт, например, GOG.
Исходный код и инструкции: https://github.com/glebxxx/diablo1-4k
Лицензии и список изменений — в папке «Лицензии».

--------------------------------------------------------------------------

DIABLO 4K for macOS (Intel, macOS 13.3+; Apple Silicon via Rosetta 2)

1. Drag "Diablo 4K" to Applications.
2. Open "Add Game Files" and choose where the game files come from: your Diablo folder (GOG, CD,
   another computer), the GOG installer for Windows, or the free shareware demo from DevilutionX.
   Then click "Start Diablo 4K".
3. The apps are not notarized. If macOS refuses to open the helper: right-click → Open, or on
   macOS 15 and later System Settings → Privacy & Security → Open Anyway.

Manual install: copy DIABDAT.MPQ (and hellfire.mpq, hfmonk.mpq, hfmusic.mpq, hfvoice.mpq for Hellfire)
into ~/Library/Application Support/diasurgical/devilution/.

Keys: J toggles running in dungeons; + / − or Ctrl/Cmd + mouse wheel zoom the world.

The full game is not included: Diablo and Hellfire are Blizzard games, sold for example by GOG.
Based on DevilutionX (Sustainable Use License). This is a modified version: the licences and the list of
changes are in the "Лицензии" folder. Not affiliated with Blizzard Entertainment.
EOF

# 4. Signatures: the helper was changed after osacompile; the game must still verify.
xattr -cr "$STAGE"
codesign --force --deep --sign - "$HELPER"
codesign --verify --deep --strict "$HELPER"
codesign --verify --deep --strict "$STAGE/Diablo 4K.app"

# 5. Window background: the 2x picture in assets plus a 1x copy, joined into one HiDPI TIFF.
sips --resampleWidth 800 "$REPO/assets/dmg-background.png" --out "$WORK/background.png" >/dev/null
tiffutil -cathidpicheck "$WORK/background.png" "$REPO/assets/dmg-background.png" -out "$WORK/background.tiff" 2>/dev/null

cat >"$WORK/settings.py" <<EOF
format = 'UDZO'
files = ['$STAGE/Diablo 4K.app', '$STAGE/Add Game Files.app', '$STAGE/ПРОЧТИ — READ ME.txt', '$STAGE/$DOCS']
symlinks = {'Applications': '/Applications'}
icon = '$STAGE/Diablo 4K.app/Contents/Resources/AppIcon.icns'
background = '$WORK/background.tiff'
# 780x480 pt of content plus the title bar and the status bar, which Finder shows when the user has it on.
window_rect = ((200, 120), (780, 530))
default_view = 'icon-view'
show_status_bar = show_tab_view = show_toolbar = show_pathbar = show_sidebar = False
show_icon_preview = False
include_list_view_settings = False
arrange_by = None
label_pos = 'bottom'
text_size = 12
icon_size = 88
icon_locations = {
    'Diablo 4K.app': (230, 195),
    'Applications': (550, 195),
    'Add Game Files.app': (230, 380),
    'ПРОЧТИ — READ ME.txt': (390, 380),
    '$DOCS': (550, 380),
}
EOF
mkdir -p "$(dirname "$OUT")"
rm -f "$OUT"
"$WORK/venv/bin/dmgbuild" -s "$WORK/settings.py" "Diablo 4K" "$OUT"
hdiutil verify "$OUT" >/dev/null
# Both apps must pass a strict signature check inside the image (no Finder info or other detritus).
CHECK="$WORK/check"
mkdir -p "$CHECK"
hdiutil attach -nobrowse -readonly -mountpoint "$CHECK" "$OUT" >/dev/null
status=0
codesign --verify --deep --strict "$CHECK/Diablo 4K.app" && codesign --verify --deep --strict "$CHECK/Add Game Files.app" || status=$?
hdiutil detach "$CHECK" >/dev/null
[ "$status" = 0 ] || { echo "signature check failed inside $OUT" >&2; exit 1; }
echo "Built: $OUT ($(stat -f %z "$OUT") bytes)"
shasum -a 256 "$OUT"
