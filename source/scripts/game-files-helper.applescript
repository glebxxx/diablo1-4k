-- Diablo 4K: the "Add Game Files" helper in the disk image.
-- Installs the game files from the player's own copy of Diablo (a folder or a GOG installer), or downloads
-- the free shareware demo and the Russian voice pack from DevilutionX's releases.
-- The work is done by install-game-files.sh, which scripts/make-dmg.sh puts into this app's Resources.

property isRussian : true
property knowsRussian : true
property appPath : "/Applications/Diablo 4K.app"

on tr(ruText, enText)
	if isRussian then return ruText
	return enText
end tr

on runStep(shellCommand, stepTitle)
	set progress total steps to -1
	set progress description to stepTitle
	set progress additional description to ""
	return do shell script shellCommand
end runStep

on run
	-- Dialogs follow the first preferred language; the Russian voice-over is offered if Russian is in the list at all.
	set langs to ""
	try
		set langs to do shell script "defaults read -g AppleLanguages"
	end try
	if langs is "" then
		set isRussian to ((user locale of (system info)) starts with "ru")
	else
		set isRussian to (paragraph 2 of langs contains "\"ru")
	end if
	set knowsRussian to isRussian or (langs contains "\"ru")
	set helper to "/bin/bash " & quoted form of (POSIX path of (path to resource "install-game-files.sh"))
	set optFolder to tr("Папка с игрой Diablo (GOG, диск, другой компьютер)", "Folder with Diablo (GOG, CD, another computer)")
	set optGog to tr("Установщик GOG для Windows (setup_diablo….exe)", "GOG installer for Windows (setup_diablo….exe)")
	set optDemo to tr("Бесплатная демо-версия (shareware, 25 МБ)", "Free demo version (shareware, 25 MB)")
	set picked to choose from list {optFolder, optGog, optDemo} with title "Diablo 4K" with prompt tr("Diablo 4K нужны файлы игры. Откуда их взять?", "Diablo 4K needs the game files. Where should they come from?") default items {optFolder} OK button name tr("Дальше", "Next") cancel button name tr("Отмена", "Cancel")
	if picked is false then return
	set picked to item 1 of picked
	try
		if picked is optFolder then
			set src to choose folder with prompt tr("Выберите папку с игрой: DIABDAT.MPQ должен лежать в ней или глубже.", "Choose the game folder: DIABDAT.MPQ must be in it or below it.")
			my installFolder(helper, POSIX path of src)
		else if picked is optGog then
			set exe to choose file with prompt tr("Выберите установщик GOG: setup_diablo_….exe", "Choose the GOG installer: setup_diablo_….exe")
			my installGog(helper, POSIX path of exe)
		else
			my runStep(helper & " demo", tr("Скачиваю демо-версию…", "Downloading the demo…"))
		end if
	on error errText number errNum
		if errNum is not -128 then my showError(errText, errNum)
		return
	end try

	set installed to do shell script helper & " status"
	set hasFull to installed contains "DIABDAT.MPQ"
	if not hasFull and installed does not contain "spawn.mpq" then
		display dialog tr("Файлы Hellfire скопированы, но игре нужен ещё DIABDAT.MPQ из Diablo.", "The Hellfire files were copied, but the game also needs DIABDAT.MPQ from Diablo.") buttons {"OK"} default button 1 with title "Diablo 4K" with icon caution
		return
	end if

	if knowsRussian and installed does not contain "ru.mpq" then
		set downloadLabel to tr("Скачать", "Download")
		set answer to button returned of (display dialog tr("Скачать русскую озвучку (ru.mpq, 35 МБ) с GitHub DevilutionX?", "Download the Russian voice-over (ru.mpq, 35 MB) from DevilutionX on GitHub?") buttons {tr("Не нужно", "No, thanks"), downloadLabel} default button 2 with title "Diablo 4K")
		if answer is downloadLabel then
			try
				my runStep(helper & " russian", tr("Скачиваю русскую озвучку…", "Downloading the Russian voice-over…"))
			on error errText number errNum
				if errNum is not -128 then my showError(errText, errNum)
			end try
		end if
	end if

	set doneText to tr("Готово! Файлы игры установлены.", "Done! The game files are installed.")
	if not hasFull then set doneText to doneText & return & return & tr("Это демо-версия: два первых уровня подземелья и только Воин. Для полной игры запустите помощника снова и укажите свою копию Diablo.", "This is the demo: the first two dungeon levels and the Warrior only. For the full game, run this helper again with your own copy of Diablo.")
	set startLabel to tr("Запустить Diablo 4K", "Start Diablo 4K")
	set answer to button returned of (display dialog doneText buttons {tr("Закрыть", "Close"), startLabel} default button 2 with title "Diablo 4K")
	if answer is startLabel then my startGame()
end run

on installFolder(helper, folderPath)
	try
		my runStep(helper & " folder " & quoted form of folderPath, tr("Копирую файлы игры…", "Copying the game files…"))
	on error errText number errNum
		if errNum is not 5 then error errText number errNum
		-- No game files in the folder, but a GOG installer is there (its path is the error text).
		display dialog tr("В папке нет файлов игры, но есть установщик GOG:", "There are no game files in this folder, but there is a GOG installer:") & return & errText & return & return & tr("Распаковать его?", "Unpack it?") buttons {tr("Отмена", "Cancel"), tr("Распаковать", "Unpack")} default button 2 cancel button 1 with title "Diablo 4K"
		my installGog(helper, errText)
	end try
end installFolder

on installGog(helper, exePath)
	my runStep(helper & " gog " & quoted form of exePath, tr("Распаковываю установщик GOG… Это займёт около минуты.", "Unpacking the GOG installer… This takes about a minute."))
end installGog

on showError(errText, errNum)
	if errNum is 2 then
		display dialog tr("В выбранной папке нет DIABDAT.MPQ. Укажите папку, куда установлена Diablo, или установщик GOG.", "There is no DIABDAT.MPQ in that folder. Choose the folder where Diablo is installed, or the GOG installer.") buttons {"OK"} default button 1 with title "Diablo 4K" with icon caution
	else if errNum is 3 then
		set answer to button returned of (display dialog tr("Чтобы распаковать установщик GOG, нужна бесплатная утилита innoextract. Установите её в Терминале командой", "Unpacking the GOG installer needs the free innoextract tool. Install it in Terminal with") & return & return & "brew install innoextract" & return & return & tr("(нужен Homebrew: brew.sh) и запустите помощника снова.", "(this needs Homebrew: brew.sh) and run this helper again.") buttons {tr("Скопировать команду", "Copy the command"), "OK"} default button 2 with title "Diablo 4K" with icon caution)
		if answer is not "OK" then set the clipboard to "brew install innoextract"
	else if errNum is 6 then
		display dialog tr("Не удалось распаковать этот файл. Нужен установщик Diablo от GOG (setup_diablo_….exe); если рядом с ним лежит файл .bin, он тоже нужен.", "Could not unpack this file. It must be the GOG installer of Diablo (setup_diablo_….exe); if there is a .bin file next to it, that file is needed too.") buttons {"OK"} default button 1 with title "Diablo 4K" with icon caution
	else if errNum is 4 then
		display dialog tr("Не удалось скачать файл. Проверьте интернет и попробуйте ещё раз.", "The download failed. Check the internet connection and try again.") buttons {"OK"} default button 1 with title "Diablo 4K" with icon caution
	else
		display dialog tr("Что-то пошло не так:", "Something went wrong:") & return & errText buttons {"OK"} default button 1 with title "Diablo 4K" with icon stop
	end if
end showError

on startGame()
	try
		do shell script "test -d " & quoted form of appPath
	on error
		display dialog tr("Сначала перетащите Diablo 4K в «Программы» и запустите игру оттуда.", "First drag Diablo 4K to Applications, then start it from there.") buttons {"OK"} default button 1 with title "Diablo 4K"
		return
	end try
	-- The app is not notarized: clear the download quarantine so macOS starts it without asking again.
	do shell script "xattr -dr com.apple.quarantine " & quoted form of appPath & " 2>/dev/null || true"
	do shell script "open " & quoted form of appPath
end startGame
