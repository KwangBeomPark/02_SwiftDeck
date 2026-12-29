#Requires AutoHotkey v2.0
#Include Theme.ahk
#Include Config.ahk
#Include Utils.ahk

IsSupportedManualLanguage(langCode) {
    static supportedLanguages := Map(
        "EN", true, "KR", true, "PL", true, "FR", true, "DE", true, "ES", true, "IT", true,
        "GR", true, "PT", true, "CZ", true, "LV", true, "HU", true, "RO", true, "NO", true)
    return supportedLanguages.Has(langCode)
}

GetSavedManualLanguage() {
    savedLanguage := StrUpper(Trim(ConfigReadValue("Settings", "Settings", "ManualLanguage", "EN")))
    return IsSupportedManualLanguage(savedLanguage) ? savedLanguage : "EN"
}

SaveManualLanguage(langCode) {
    if !IsSupportedManualLanguage(langCode)
        return false
    try {
        ConfigWriteValue("Settings", "Settings", "ManualLanguage", langCode)
        return true
    } catch Error as err {
        ToolTip("⚠️ The manual language preference could not be saved.`n" . err.Message)
        SetTimer(() => ToolTip(), -2500)
        return false
    }
}

CalculateManualInitialSize(workWidth, workHeight) {
    ; Leave room for window frame + title bar (~48px vertically, ~24px horizontally)
    ; so even a 720px-tall work area keeps the Close button fully visible.
    return {
        Width: Min(700, Max(520, workWidth - 24)),
        Height: Min(660, Max(420, workHeight - 48))
    }
}

CalculateManualLayout(width, height) {
    margin := 10
    topY := 40
    btnW := 100
    btnH := 32
    contentW := Max(200, width - (margin * 2))
    contentH := Max(120, height - topY - btnH - 22)
    btnX := Max(margin, (width - btnW) // 2)
    btnY := topY + contentH + 10
    return {
        ContentX: margin, ContentY: topY, ContentW: contentW, ContentH: contentH,
        BtnX: btnX, BtnY: btnY, BtnW: btnW, BtnH: btnH
    }
}

OpenAppManual(lang := "", parentHwnd := 0) {
    lang := StrUpper(Trim(lang))
    if (lang == "")
        lang := GetSavedManualLanguage()
    else if !IsSupportedManualLanguage(lang)
        lang := "EN"

    metrics := GetMonitorMetricsAtMouse()
    initSize := CalculateManualInitialSize(metrics.WorkWidth, metrics.WorkHeight)
    mGui := Gui("+Resize +MinSize520x420" . GetFittingGuiOptions(initSize.Width, initSize.Height), "App Manual")
    if (parentHwnd)
        mGui.Opt("+Owner" . parentHwnd)
    EnableDarkMode(mGui)
    mGui.SetFont("s11", "Segoe UI")

    ; --- Language selection dropdown ---
    mGui.Add("Text", "x10 y10 w80", "Language:")
    langChoices := ["🇺🇸 English", "🇰🇷 한국어", "🇵🇱 Polski", "🇫🇷 Français", "🇩🇪 Deutsch", "🇪🇸 Español", "🇮🇹 Italiano", "🇬🇷 Ελληνικά", "🇵🇹 Português", "🇨🇿 Čeština", "🇱🇻 Latviešu", "🇭🇺 Magyar", "🇷🇴 Română", "🇳🇴 Norsk"]

    ; Determine initial selection index
    langMapRev := Map("EN", 1, "KR", 2, "PL", 3, "FR", 4, "DE", 5, "ES", 6, "IT", 7, "GR", 8, "PT", 9, "CZ", 10, "LV", 11, "HU", 12, "RO", 13, "NO", 14)
    langIdx := langMapRev.Has(lang) ? langMapRev[lang] : 1

    mGui.SetFont("cBlack")
    ddlLang := mGui.Add("DropDownList", "x95 y7 w140 Choose" . langIdx, langChoices)
    mGui.SetFont("c" . THEME_TEXT)

    ; --- Content area ---
    ; Helper: returns localized text for the given language
    GetManualTexts(langCode) {
        if (langCode == "KR") {
            return {
                tab1: "🚀 퀵 스타트 (기본 사용법)",
                tab2: "⚙️ 앱 설정 (App Settings)",
                part1: "
                (
                        - 아래 단축키는 기본값임. 바꿨다면 맨 위 '현재 적용된 단축키'를 보고 누르면 됨`n**1. 📂 1초 만에 폴더 열기 (기본 단축키: F1)**`n    - 아무 화면에서나 F1 키를 누르면 내가 저장한 폴더 목록이 짠! 나타남`n    - 파일 탐색기에서 Ctrl+F1을 누르고 별명을 확인하면 지금 보는 폴더가 내 폴더 목록에 추가됨`n**2. ⌨️ 마법의 자동 타이핑 (기본 단축키: Win + 숫자 키패드 0~9)**`n    - 자주 쓰는 긴 문장이나 이메일 양식, 메일 주소, AI 프롬프트 등 입력`n    - Win 키를 누른 채 숫자 키패드를 누르고, Win에서 손을 떼면 미리 저장한 문장이 입력됨`n    - Win을 누른 채 같은 번호를 짧게 또 누르면 그 슬롯의 다음 문장으로 넘어감. Esc를 누르거나 맨 끝의 'Nothing'에서 손을 떼면 아무것도 입력되지 않음`n    - 번호가 기억나지 않으면 Shift + Win + 스페이스바를 눌러 목록에서 고를 수 있음`n**3. ✨ Symbol 메뉴 & Symbol 자동 변환 (단축키: Ctrl + Win + 스페이스바)**`n    - 복잡한 기호 찾지 말고 메뉴를 열어서 선택!`n    - '자동 변환'도 있음! 예를 들어 '_usd'를 치고 스페이스바를 누르면 '$'로 변경됨`n**4. 🔀 키보드 내 맘대로 바꾸기 (키 매핑)**`n    - 잘 안 쓰는 'Caps Lock' 키를 다른 키로 바꿔서 내 손에 딱 맞게 커스텀할 수 있음
                )",
                part2: "
                (
                        - App Settings: 모든 기능을 쉽고 편하게 관리`n**1. 📁 [Folders] 탭, ⌨️ [Prompts] 탭**`n    - [New], [Edit], [Delete] 버튼으로 내 입맛대로 리스트를 정리`n    - 새로 설치하면 [Prompts]의 1~3번 슬롯에 예시가 들어 있으니, 내 문장은 비어 있는 4번 슬롯부터 넣으면 편함`n    - 문장에 {Clipboard}, {Date}, {Time}을 넣으면 복사한 글, 오늘 날짜, 현재 시각으로 바뀌어 입력됨`n**2. ✏️ [Hotstrings] 탭, 🔀 [Key Remap] 탭**`n    - [Hotstrings] 탭에서 나만의 단축어 추가`n    - [Key Remap] 탭에서는 안 쓰는 키를 새롭게 매핑`n**3. ⚙️ [General] 탭**`n    - 단축키 변경, Windows 자동 시작, 설정 폴더 열기, 백업 및 복원을 한곳에서 관리`n    - 숫자 키패드가 없으면 Numpad 0~9를 Standard 0~9로 바꾸고 [Save & Apply Hotkeys (Restarts)]를 누르면 됨`n**4. 💾 저장과 복구**`n    - Folders/Prompts/Hotstrings/Key Remap 변경은 작업 확인 즉시 저장·적용`n    - 여러 단축키 값을 함께 조정하는 General만 [Save & Apply Hotkeys (Restarts)] 사용`n    - [Backup Saved]는 현재 디스크에 저장된 설정을 백업`n**5. 📚 팀원과 나누기: 위쪽 [Catalog] 버튼**`n    - [Export mine]: 나눌 프롬프트 슬롯과 단축어 그룹을 고르고 [Save as file...]을 누르면, 그 안의 내용이 모두 담긴 파일이 만들어짐`n    - [Import]: 받은 파일을 불러온 뒤, 원하는 항목만 체크하고 [Add checked to mine]을 누르면 내 설정에 추가됨. 이미 있는 단축어는 내 것이 그대로 유지됨
                )"
            }
        } else if (langCode == "PL") {
            return {
                tab1: "🚀 Szybki Start",
                tab2: "⚙️ Ustawienia Aplikacji",
                part1: "
                (
                        - Poniżej podano skróty domyślne. Jeśli je zmieniono, używaj skrótów widocznych na samej górze.`n**1. 📂 Otwórz Foldery w 1 Sekundę (Domyślny skrót: F1)**`n    - Naciśnij F1 w dowolnym miejscu, a natychmiast pojawi się menu Twoich folderów!`n    - Naciśnij Ctrl+F1 w Eksploratorze i zatwierdź nazwę, aby dodać bieżący folder do listy.`n**2. ⌨️ Magiczne Wpisywanie Tekstu (Domyślny skrót: Win + Numpad 0~9)**`n    - Przestań ręcznie wpisywać częste e-maile czy adresy.`n    - Przytrzymaj Win i naciśnij cyfrę na klawiaturze numerycznej; zapisany tekst zostanie wstawiony po puszczeniu Win.`n    - Trzymając Win, naciśnij krótko tę samą cyfrę ponownie, aby przejść do następnego tekstu w tym slocie. Naciśnij Esc lub puść Win na końcowej pozycji 'Nothing', aby niczego nie wstawiać.`n    - Nie pamiętasz numeru? Shift + Win + Spacja otwiera listę wszystkich tekstów.`n**3. ✨ Menu Symboli i Autozamiana (Skrót: Ctrl + Win + Spacja)**`n    - Koniec z szukaniem symboli; otwórz menu i wybierz!`n    - Wypróbuj 'Autozamianę'! Wpisz '_usd' i naciśnij Spację, aby otrzymać '$'.`n**4. 🔀 Zmień Klawisze (Mapowanie Klawiszy)**`n    - Zmień rzadko używane klawisze, takie jak 'Caps Lock', aby idealnie pasowały do Twoich rąk!
                )",
                part2: "
                (
                        - App Settings: Łatwe zarządzanie wszystkimi funkcjami`n**1. 📁 Zakładka [Folders], ⌨️ Zakładka [Prompts]**`n    - Organizuj swoje listy za pomocą przycisków [New], [Edit] i [Delete].`n    - Po nowej instalacji sloty 1-3 w [Prompts] zawierają przykłady; własne teksty najlepiej dodawać od pustego slotu 4.`n    - {Clipboard}, {Date} i {Time} w tekście zostaną zastąpione skopiowanym tekstem, dzisiejszą datą i bieżącą godziną.`n**2. ✏️ Zakładka [Hotstrings], 🔀 Zakładka [Key Remap]**`n    - Dodaj własne skróty tekstowe w [Hotstrings].`n    - Przypisz nowe funkcje nieużywanym klawiszom w [Key Remap].`n**3. ⚙️ Zakładka [General]**`n    - Zarządzaj w jednym miejscu skrótami, autostartem z Windows, folderem ustawień, kopią zapasową i przywracaniem.`n    - Nie masz klawiatury numerycznej? Zmień Numpad 0~9 na Standard 0~9 i kliknij [Save & Apply Hotkeys (Restarts)].`n**4. 💾 Zapisywanie i Przywracanie**`n    - Zmiany w Folders, Prompts, Hotstrings i Key Remap są zapisywane i stosowane od razu po zatwierdzeniu.`n    - Tylko General używa przycisku [Save & Apply Hotkeys (Restarts)], ponieważ skróty zmienia się tam razem.`n    - [Backup Saved] tworzy kopię ustawień zapisanych obecnie na dysku.`n**5. 📚 Udostępnianie Zespołowi: Przycisk [Catalog] u Góry**`n    - [Export mine]: wybierz sloty promptów i grupy skrótów tekstowych, a następnie kliknij [Save as file...]. Plik dla zespołu będzie zawierać całą ich zawartość.`n    - [Import] wczytuje otrzymany plik; zaznacz wybrane pozycje i kliknij [Add checked to mine]. Skróty tekstowe, które już masz, pozostaną bez zmian.
                )"
            }
        } else if (langCode == "FR") {
            return {
                tab1: "🚀 Démarrage Rapide",
                tab2: "⚙️ Paramètres",
                part1: "
                (
                        - Les raccourcis ci-dessous sont ceux par défaut. Si vous les avez modifiés, utilisez ceux affichés tout en haut.`n**1. 📂 Ouvrir les Dossiers en 1 Seconde (Raccourci : F1)**`n    - Appuyez sur F1 pour faire apparaître vos dossiers favoris !`n    - Appuyez sur Ctrl+F1 dans l'Explorateur et validez un nom pour ajouter le dossier actuel.`n**2. ⌨️ Saisie Magique (Raccourci : Win + Pavé Num. 0~9)**`n    - Ne tapez plus vos e-mails ou adresses manuellement.`n    - Maintenez Win et appuyez sur un chiffre du pavé numérique ; le texte enregistré est inséré quand vous relâchez Win.`n    - En maintenant Win, appuyez de nouveau brièvement sur le même chiffre pour passer au texte suivant de cet emplacement. Appuyez sur Échap (Esc), ou relâchez Win sur 'Nothing' à la fin, pour ne rien insérer.`n    - Numéro oublié ? Maj + Win + Espace ouvre la liste de tous les textes.`n**3. ✨ Menu Symboles & Remplacement Auto (Raccourci : Ctrl + Win + Espace)**`n    - Ne cherchez plus vos symboles ; ouvrez le menu et choisissez !`n    - Essayez le remplacement : tapez '_usd' puis Espace pour insérer '$'.`n**4. 🔀 Remappage Clavier (Key Mapping)**`n    - Changez les touches peu utiles, comme 'Verr. Maj' (Caps Lock), pour les adapter à vos besoins !
                )",
                part2: "
                (
                        - App Settings : Gérez facilement toutes vos fonctionnalités`n**1. 📁 Onglets [Folders] & ⌨️ [Prompts]**`n    - Organisez vos listes avec les boutons [New], [Edit] et [Delete].`n    - Après une nouvelle installation, les emplacements 1 à 3 de [Prompts] contiennent des exemples ; ajoutez vos textes à partir de l'emplacement 4, qui est vide.`n    - {Clipboard}, {Date} et {Time} dans un texte sont remplacés par le texte copié, la date du jour et l'heure actuelle.`n**2. ✏️ Onglets [Hotstrings] & 🔀 [Key Remap]**`n    - Ajoutez vos propres raccourcis texte dans [Hotstrings].`n    - Remappez les touches inutilisées dans [Key Remap].`n**3. ⚙️ Onglet [General]**`n    - Gérez au même endroit les raccourcis, le démarrage avec Windows, le dossier des paramètres, la sauvegarde et la restauration.`n    - Pas de pavé numérique ? Remplacez Numpad 0~9 par Standard 0~9, puis cliquez sur [Save & Apply Hotkeys (Restarts)].`n**4. 💾 Enregistrement et Restauration**`n    - Dans Folders, Prompts, Hotstrings et Key Remap, chaque action confirmée est enregistrée et appliquée aussitôt.`n    - Seul General utilise [Save & Apply Hotkeys (Restarts)], car ses raccourcis se modifient ensemble.`n    - [Backup Saved] sauvegarde les paramètres actuellement enregistrés sur le disque.`n**5. 📚 Partager avec l'Équipe : Bouton [Catalog] en Haut**`n    - [Export mine] : choisissez les emplacements de textes et les groupes de raccourcis texte, puis cliquez sur [Save as file...]. Le fichier à partager contient tout ce qu'ils renferment.`n    - [Import] charge un fichier reçu ; cochez les éléments voulus, puis cliquez sur [Add checked to mine]. Les raccourcis texte que vous avez déjà restent inchangés.
                )"
            }
        } else if (langCode == "DE") {
            return {
                tab1: "🚀 Schnellstart",
                tab2: "⚙️ Einstellungen",
                part1: "
                (
                        - Die folgenden Tastenkürzel sind die Standardwerte. Wenn Sie sie geändert haben, verwenden Sie die ganz oben angezeigten.`n**1. 📂 Ordner in 1 Sekunde öffnen (Standard: F1)**`n    - Drücken Sie überall F1, und Ihre Ordnerliste erscheint!`n    - Drücken Sie Strg+F1 im Explorer und bestätigen Sie einen Namen, um den aktuellen Ordner hinzuzufügen.`n**2. ⌨️ Magisches Auto-Tippen (Standard: Win + Numpad 0~9)**`n    - Tippen Sie häufige E-Mails nicht mehr von Hand.`n    - Halten Sie Win gedrückt und drücken Sie eine Ziffer auf dem Ziffernblock; beim Loslassen von Win wird der gespeicherte Text eingefügt.`n    - Tippen Sie bei gehaltener Win-Taste dieselbe Ziffer kurz erneut an, um zum nächsten Text dieses Slots zu wechseln. Mit Esc oder beim Loslassen auf dem letzten Eintrag 'Nothing' wird nichts eingefügt.`n    - Nummer vergessen? Umschalt + Win + Leertaste öffnet eine Liste aller Texte.`n**3. ✨ Symbol-Menü & Auto-Ersetzen (Standard: Strg + Win + Leertaste)**`n    - Suchen Sie nicht nach Symbolen; öffnen Sie das Menü und wählen Sie!`n    - Probieren Sie 'Auto-Ersetzen'! Tippen Sie '_usd' und drücken Sie die Leertaste, um '$' zu erhalten.`n**4. 🔀 Tastatur-Neubelegung (Key Mapping)**`n    - Ändern Sie selten genutzte Tasten wie die Feststelltaste (Caps Lock) nach Ihren Wünschen!
                )",
                part2: "
                (
                        - App Settings: Verwalten Sie alle Funktionen ganz einfach`n**1. 📁 [Folders]-Tab & ⌨️ [Prompts]-Tab**`n    - Organisieren Sie Ihre Listen mit den Schaltflächen [New], [Edit] und [Delete].`n    - Nach einer Neuinstallation enthalten die Slots 1 bis 3 in [Prompts] Beispiele; legen Sie eigene Texte am besten ab dem leeren Slot 4 an.`n    - {Clipboard}, {Date} und {Time} in einem Text werden durch den kopierten Text, das heutige Datum und die aktuelle Uhrzeit ersetzt.`n**2. ✏️ [Hotstrings]-Tab & 🔀 [Key Remap]-Tab**`n    - Fügen Sie in [Hotstrings] eigene Textkürzel hinzu.`n    - Weisen Sie ungenutzten Tasten in [Key Remap] neue Funktionen zu.`n**3. ⚙️ [General]-Tab**`n    - Verwalten Sie Hotkeys, Windows-Autostart, Einstellungsordner, Sicherung und Wiederherstellung an einem Ort.`n    - Kein Ziffernblock? Stellen Sie Numpad 0~9 auf Standard 0~9 um und klicken Sie auf [Save & Apply Hotkeys (Restarts)].`n**4. 💾 Speichern und Wiederherstellen**`n    - In Folders, Prompts, Hotstrings und Key Remap wird jede bestätigte Änderung sofort gespeichert und angewendet.`n    - Nur General verwendet [Save & Apply Hotkeys (Restarts)], weil die Hotkeys dort gemeinsam geändert werden.`n    - [Backup Saved] sichert die aktuell auf der Festplatte gespeicherten Einstellungen.`n**5. 📚 Mit dem Team teilen: Schaltfläche [Catalog] oben**`n    - [Export mine]: Wählen Sie Prompt-Slots und Textkürzel-Gruppen aus und klicken Sie auf [Save as file...]. Die Datei für Ihre Kollegen enthält deren gesamten Inhalt.`n    - [Import] lädt eine erhaltene Datei; markieren Sie die gewünschten Einträge und klicken Sie auf [Add checked to mine]. Textkürzel, die Sie bereits haben, bleiben unverändert.
                )"
            }
        } else if (langCode == "ES") {
            return {
                tab1: "🚀 Inicio Rápido",
                tab2: "⚙️ Configuración",
                part1: "
                (
                        - Los atajos siguientes son los predeterminados. Si los cambió, use los que aparecen arriba del todo.`n**1. 📂 Abrir Carpetas en 1 Segundo (Atajo: F1)**`n    - ¡Presione F1 en cualquier lugar y aparecerán sus carpetas guardadas!`n    - Presione Ctrl+F1 en el Explorador y confirme un nombre para agregar la carpeta actual.`n**2. ⌨️ Escritura Mágica (Atajo: Win + Numpad 0~9)**`n    - Deje de escribir correos frecuentes a mano.`n    - Mantenga presionada Win y pulse un número del teclado numérico; al soltar Win se inserta el texto guardado.`n    - Con Win presionada, pulse brevemente otra vez el mismo número para pasar al siguiente texto de esa ranura. Presione Esc, o suelte Win en 'Nothing' al final, para no insertar nada.`n    - ¿No recuerda el número? Mayús + Win + Espacio abre la lista de todos los textos.`n**3. ✨ Menú de Símbolos y Reemplazo Automático (Atajo: Ctrl + Win + Espacio)**`n    - ¡No busque símbolos complejos; abra el menú y seleccione!`n    - Pruebe el 'Reemplazo Automático': escriba '_usd' y presione Espacio para obtener '$'.`n**4. 🔀 Reasignación de Teclado (Key Mapping)**`n    - ¡Cambie teclas poco usadas, como 'Bloq Mayús' (Caps Lock), para adaptarlas a sus manos!
                )",
                part2: "
                (
                        - App Settings: Administre todas las funciones fácilmente`n**1. 📁 Pestaña [Folders], ⌨️ Pestaña [Prompts]**`n    - Organice sus listas con los botones [New], [Edit] y [Delete].`n    - En una instalación nueva, las ranuras 1 a 3 de [Prompts] contienen ejemplos; agregue sus textos a partir de la ranura 4, que está vacía.`n    - {Clipboard}, {Date} y {Time} dentro de un texto se sustituyen por el texto copiado, la fecha de hoy y la hora actual.`n**2. ✏️ Pestaña [Hotstrings], 🔀 Pestaña [Key Remap]**`n    - Agregue sus propios atajos de texto en [Hotstrings].`n    - Reasigne teclas no utilizadas en [Key Remap].`n**3. ⚙️ Pestaña [General]**`n    - Administre en un solo lugar los atajos, el inicio con Windows, la carpeta de configuración, la copia de seguridad y la restauración.`n    - ¿No tiene teclado numérico? Cambie Numpad 0~9 por Standard 0~9 y haga clic en [Save & Apply Hotkeys (Restarts)].`n**4. 💾 Guardar y Restaurar**`n    - En Folders, Prompts, Hotstrings y Key Remap, cada acción confirmada se guarda y se aplica de inmediato.`n    - Solo General usa [Save & Apply Hotkeys (Restarts)], porque sus atajos se modifican en conjunto.`n    - [Backup Saved] hace una copia de la configuración guardada actualmente en el disco.`n**5. 📚 Compartir con el Equipo: Botón [Catalog] Arriba**`n    - [Export mine]: elija las ranuras de prompts y los grupos de atajos de texto y haga clic en [Save as file...]. El archivo para compartir incluye todo su contenido.`n    - [Import] carga un archivo recibido; marque los elementos que quiera y haga clic en [Add checked to mine]. Los atajos de texto que ya tiene no cambian.
                )"
            }
        } else if (langCode == "IT") {
            return {
                tab1: "🚀 Avvio Rapido",
                tab2: "⚙️ Impostazioni",
                part1: "
                (
                        - Le scorciatoie seguenti sono quelle predefinite. Se le hai cambiate, usa quelle mostrate in cima.`n**1. 📂 Apri Cartelle in 1 Secondo (Scorciatoia: F1)**`n    - Premi F1 ovunque e appariranno le tue cartelle preferite!`n    - Premi Ctrl+F1 in Esplora file e conferma un nome per aggiungere la cartella corrente.`n**2. ⌨️ Digitazione Magica (Scorciatoia: Win + Tastierino 0~9)**`n    - Smetti di digitare a mano e-mail o messaggi frequenti.`n    - Tieni premuto Win e premi un numero sul tastierino numerico; il testo salvato viene inserito quando rilasci Win.`n    - Tenendo premuto Win, premi di nuovo brevemente lo stesso numero per passare al testo successivo di quello slot. Premi Esc, o rilascia Win su 'Nothing' alla fine, per non inserire nulla.`n    - Non ricordi il numero? Maiusc + Win + Spazio apre l'elenco di tutti i testi.`n**3. ✨ Menu Simboli & Sostituzione Automatica (Scorciatoia: Ctrl + Win + Spazio)**`n    - Non cercare simboli complessi; apri il menu e scegli!`n    - Prova la 'Sostituzione Automatica'! Digita '_usd' e premi Spazio per ottenere '$'.`n**4. 🔀 Rimappatura Tastiera (Key Mapping)**`n    - Cambia i tasti poco usati, come 'Bloc Maiusc' (Caps Lock), per adattarli alle tue esigenze!
                )",
                part2: "
                (
                        - App Settings: Gestisci tutte le funzionalità facilmente`n**1. 📁 Scheda [Folders], ⌨️ Scheda [Prompts]**`n    - Organizza le tue liste con i pulsanti [New], [Edit] e [Delete].`n    - In una nuova installazione gli slot da 1 a 3 di [Prompts] contengono esempi; aggiungi i tuoi testi a partire dallo slot 4, che è vuoto.`n    - {Clipboard}, {Date} e {Time} in un testo vengono sostituiti con il testo copiato, la data di oggi e l'ora attuale.`n**2. ✏️ Scheda [Hotstrings], 🔀 Scheda [Key Remap]**`n    - Aggiungi scorciatoie di testo in [Hotstrings].`n    - Assegna nuove funzioni ai tasti inutilizzati in [Key Remap].`n**3. ⚙️ Scheda [General]**`n    - Gestisci in un unico posto scorciatoie, avvio con Windows, cartella delle impostazioni, backup e ripristino.`n    - Non hai il tastierino numerico? Cambia Numpad 0~9 in Standard 0~9 e fai clic su [Save & Apply Hotkeys (Restarts)].`n**4. 💾 Salvataggio e Ripristino**`n    - In Folders, Prompts, Hotstrings e Key Remap ogni azione confermata viene salvata e applicata subito.`n    - Solo General usa [Save & Apply Hotkeys (Restarts)], perché le sue scorciatoie si modificano insieme.`n    - [Backup Saved] esegue il backup delle impostazioni attualmente salvate su disco.`n**5. 📚 Condividi con il Team: Pulsante [Catalog] in Alto**`n    - [Export mine]: scegli gli slot dei prompt e i gruppi di scorciatoie di testo e fai clic su [Save as file...]. Il file da condividere include tutto il loro contenuto.`n    - [Import] carica un file ricevuto; seleziona le voci che vuoi e fai clic su [Add checked to mine]. Le scorciatoie di testo che hai già restano invariate.
                )"
            }
        } else if (langCode == "GR") {
            return {
                tab1: "🚀 Γρήγορη Εκκίνηση",
                tab2: "⚙️ Ρυθμίσεις",
                part1: "
                (
                        - Οι παρακάτω συντομεύσεις είναι οι προεπιλεγμένες. Αν τις έχετε αλλάξει, χρησιμοποιήστε αυτές που εμφανίζονται στην κορυφή.`n**1. 📂 Άνοιγμα Φακέλων σε 1 Δευτερόλεπτο (Προεπιλογή: F1)**`n    - Πατήστε F1 οπουδήποτε για να εμφανιστούν οι φάκελοί σας!`n    - Πατήστε Ctrl+F1 στην Εξερεύνηση αρχείων και επιβεβαιώστε ένα όνομα για να προσθέσετε τον τρέχοντα φάκελο.`n**2. ⌨️ Μαγική Πληκτρολόγηση (Προεπιλογή: Win + Numpad 0~9)**`n    - Σταματήστε να πληκτρολογείτε συχνά email με το χέρι.`n    - Κρατήστε πατημένο το Win και πατήστε έναν αριθμό στο αριθμητικό πληκτρολόγιο. Το αποθηκευμένο κείμενο εισάγεται μόλις αφήσετε το Win.`n    - Κρατώντας το Win, πατήστε ξανά σύντομα τον ίδιο αριθμό για το επόμενο κείμενο της ίδιας θέσης. Πατήστε Esc ή αφήστε το Win στο τελευταίο 'Nothing' για να μην εισαχθεί τίποτα.`n    - Δεν θυμάστε τον αριθμό; Το Shift + Win + Space ανοίγει λίστα με όλα τα κείμενα.`n**3. ✨ Μενού Συμβόλων & Αυτόματη Αντικατάσταση (Ctrl + Win + Space)**`n    - Μην ψάχνετε σύμβολα. Ανοίξτε το μενού και επιλέξτε!`n    - Πληκτρολογήστε '_usd' και πατήστε Space για να μετατραπεί σε '$'.`n**4. 🔀 Αλλαγή Πλήκτρων (Key Mapping)**`n    - Αλλάξτε πλήκτρα όπως το 'Caps Lock' στα μέτρα σας!
                )",
                part2: "
                (
                        - App Settings: Εύκολη διαχείριση όλων των λειτουργιών`n**1. 📁 Καρτέλα [Folders], ⌨️ Καρτέλα [Prompts]**`n    - Οργανώστε τις λίστες σας με τα κουμπιά [New], [Edit] και [Delete].`n    - Σε νέα εγκατάσταση, οι θέσεις 1 έως 3 στο [Prompts] περιέχουν παραδείγματα. Προσθέστε τα δικά σας κείμενα από την κενή θέση 4 και μετά.`n    - Τα {Clipboard}, {Date} και {Time} μέσα σε ένα κείμενο αντικαθίστανται από το αντιγραμμένο κείμενο, τη σημερινή ημερομηνία και την τρέχουσα ώρα.`n**2. ✏️ Καρτέλα [Hotstrings], 🔀 Καρτέλα [Key Remap]**`n    - Προσθέστε δικές σας συντομεύσεις κειμένου στο [Hotstrings].`n    - Αλλάξτε λειτουργίες πλήκτρων στο [Key Remap].`n**3. ⚙️ Καρτέλα [General]**`n    - Διαχειριστείτε σε ένα σημείο τις συντομεύσεις, την εκκίνηση με τα Windows, τον φάκελο ρυθμίσεων, τα αντίγραφα ασφαλείας και την επαναφορά.`n    - Δεν έχετε αριθμητικό πληκτρολόγιο; Αλλάξτε το Numpad 0~9 σε Standard 0~9 και πατήστε [Save & Apply Hotkeys (Restarts)].`n**4. 💾 Αποθήκευση και Επαναφορά**`n    - Στα Folders, Prompts, Hotstrings και Key Remap, κάθε ενέργεια που επιβεβαιώνετε αποθηκεύεται και εφαρμόζεται αμέσως.`n    - Μόνο το General χρησιμοποιεί το [Save & Apply Hotkeys (Restarts)], επειδή οι συντομεύσεις του αλλάζουν μαζί.`n    - Το [Backup Saved] δημιουργεί αντίγραφο των ρυθμίσεων που είναι αποθηκευμένες στον δίσκο.`n**5. 📚 Κοινή Χρήση με την Ομάδα: Κουμπί [Catalog] Επάνω**`n    - [Export mine]: επιλέξτε θέσεις κειμένων και ομάδες συντομεύσεων κειμένου και πατήστε [Save as file...]. Το αρχείο για κοινή χρήση περιλαμβάνει όλο το περιεχόμενό τους.`n    - Το [Import] φορτώνει ένα αρχείο που λάβατε. Επιλέξτε τα στοιχεία που θέλετε και πατήστε [Add checked to mine]. Οι συντομεύσεις κειμένου που έχετε ήδη δεν αλλάζουν.
                )"
            }
        } else if (langCode == "PT") {
            return {
                tab1: "🚀 Início Rápido",
                tab2: "⚙️ Configurações",
                part1: "
                (
                        - Os atalhos abaixo são os padrões. Se você os mudou, use os que aparecem no topo.`n**1. 📂 Abrir Pastas em 1 Segundo (Atalho: F1)**`n    - Pressione F1 em qualquer lugar e suas pastas salvas aparecerão!`n    - Pressione Ctrl+F1 no Explorador de Arquivos e confirme um nome para adicionar a pasta atual.`n**2. ⌨️ Digitação Mágica (Atalho: Win + NumPad 0~9)**`n    - Pare de digitar e-mails frequentes manualmente.`n    - Mantenha Win pressionada e pressione um número do teclado numérico; o texto salvo é inserido quando você solta Win.`n    - Com Win pressionada, toque de novo no mesmo número para ir ao próximo texto desse slot. Pressione Esc, ou solte Win em 'Nothing' no final, para não inserir nada.`n    - Esqueceu o número? Shift + Win + Espaço abre a lista de todos os textos.`n**3. ✨ Menu de Símbolos e Substituição Automática (Atalho: Ctrl + Win + Espaço)**`n    - Não procure símbolos complexos; abra o menu e escolha!`n    - Digite '_usd' e pressione Espaço para obter '$'.`n**4. 🔀 Remapear Teclado (Key Mapping)**`n    - Mude teclas pouco usadas, como 'Caps Lock', para adaptá-las às suas mãos!
                )",
                part2: "
                (
                        - App Settings: Gerencie todos os recursos facilmente`n**1. 📁 Aba [Folders], ⌨️ Aba [Prompts]**`n    - Organize suas listas com os botões [New], [Edit] e [Delete].`n    - Em uma nova instalação, os slots 1 a 3 de [Prompts] contêm exemplos; adicione seus textos a partir do slot 4, que está vazio.`n    - {Clipboard}, {Date} e {Time} em um texto são substituídos pelo texto copiado, pela data de hoje e pela hora atual.`n**2. ✏️ Aba [Hotstrings], 🔀 Aba [Key Remap]**`n    - Adicione seus atalhos de texto na aba [Hotstrings].`n    - Remapeie teclas não usadas na aba [Key Remap].`n**3. ⚙️ Aba [General]**`n    - Gerencie em um só lugar os atalhos, a inicialização com o Windows, a pasta de configurações, o backup e a restauração.`n    - Não tem teclado numérico? Mude Numpad 0~9 para Standard 0~9 e clique em [Save & Apply Hotkeys (Restarts)].`n**4. 💾 Salvar e Restaurar**`n    - Em Folders, Prompts, Hotstrings e Key Remap, cada ação confirmada é salva e aplicada imediatamente.`n    - Somente General usa [Save & Apply Hotkeys (Restarts)], porque seus atalhos são alterados em conjunto.`n    - [Backup Saved] faz backup das configurações salvas atualmente no disco.`n**5. 📚 Compartilhar com a Equipe: Botão [Catalog] no Topo**`n    - [Export mine]: escolha os slots de prompts e os grupos de atalhos de texto e clique em [Save as file...]. O arquivo para compartilhar inclui todo o conteúdo deles.`n    - [Import] carrega um arquivo recebido; marque os itens desejados e clique em [Add checked to mine]. Os atalhos de texto que você já tem não mudam.
                )"
            }
        } else if (langCode == "CZ") {
            return {
                tab1: "🚀 Rychlý Start",
                tab2: "⚙️ Nastavení",
                part1: "
                (
                        - Níže uvedené zkratky jsou výchozí. Pokud jste je změnili, použijte ty, které jsou zobrazeny úplně nahoře.`n**1. 📂 Otevřete složky za 1 sekundu (Výchozí: F1)**`n    - Stiskněte F1 kdekoli a okamžitě se objeví menu složek!`n    - Stiskněte Ctrl+F1 v Průzkumníku souborů a potvrďte název; aktuální složka se přidá do seznamu.`n**2. ⌨️ Magické psaní (Výchozí: Win + Numpad 0~9)**`n    - Přestaňte ručně psát časté e-maily.`n    - Podržte Win a stiskněte číslo na numerické klávesnici; uložený text se vloží po uvolnění klávesy Win.`n    - Se stisknutou klávesou Win krátce stiskněte stejné číslo znovu a přejdete na další text v tomto slotu. Klávesou Esc nebo uvolněním Win na poslední položce 'Nothing' se nevloží nic.`n    - Nepamatujete si číslo? Shift + Win + Mezerník otevře seznam všech textů.`n**3. ✨ Menu symbolů a automatické nahrazení (Ctrl + Win + Mezerník)**`n    - Už žádné hledání symbolů; otevřete menu a vyberte!`n    - Napište '_usd', stiskněte mezerník a text se změní na '$'.`n**4. 🔀 Přemapování klávesnice (Key Mapping)**`n    - Změňte málo používané klávesy jako 'Caps Lock'!
                )",
                part2: "
                (
                        - App Settings: Snadná správa všech funkcí`n**1. 📁 Karta [Folders], ⌨️ Karta [Prompts]**`n    - Organizujte své seznamy pomocí tlačítek [New], [Edit] a [Delete].`n    - Po nové instalaci obsahují sloty 1 až 3 v [Prompts] ukázky; vlastní texty přidávejte od prázdného slotu 4.`n    - {Clipboard}, {Date} a {Time} v textu se nahradí zkopírovaným textem, dnešním datem a aktuálním časem.`n**2. ✏️ Karta [Hotstrings], 🔀 Karta [Key Remap]**`n    - Přidejte vlastní textové zkratky v [Hotstrings].`n    - Změňte nepoužívané klávesy v [Key Remap].`n**3. ⚙️ Karta [General]**`n    - Spravujte na jednom místě klávesové zkratky, spouštění s Windows, složku nastavení, zálohování a obnovení.`n    - Nemáte numerickou klávesnici? Změňte Numpad 0~9 na Standard 0~9 a klikněte na [Save & Apply Hotkeys (Restarts)].`n**4. 💾 Ukládání a obnovení**`n    - Ve Folders, Prompts, Hotstrings a Key Remap se každá potvrzená změna ihned uloží a použije.`n    - Pouze General používá [Save & Apply Hotkeys (Restarts)], protože se tam zkratky mění společně.`n    - [Backup Saved] zálohuje nastavení aktuálně uložené na disku.`n**5. 📚 Sdílení s týmem: tlačítko [Catalog] nahoře**`n    - [Export mine]: vyberte sloty promptů a skupiny textových zkratek a klikněte na [Save as file...]. Soubor ke sdílení bude obsahovat celý jejich obsah.`n    - [Import] načte přijatý soubor; zaškrtněte požadované položky a klikněte na [Add checked to mine]. Textové zkratky, které už máte, zůstanou beze změny.
                )"
            }
        } else if (langCode == "LV") {
            return {
                tab1: "🚀 Ātrais Starts",
                tab2: "⚙️ Iestatījumi",
                part1: "
                (
                        - Tālāk norādītie ir noklusējuma īsinājumtaustiņi. Ja tos mainījāt, izmantojiet pašā augšā redzamos.`n**1. 📂 Atvērt mapes 1 sekundē (Noklusējums: F1)**`n    - Nospiediet F1 jebkur, un parādīsies jūsu mapju izvēlne!`n    - Nospiediet Ctrl+F1 Failu pārlūkā un apstipriniet nosaukumu, lai pievienotu pašreizējo mapi.`n**2. ⌨️ Maģiskā rakstīšana (Noklusējums: Win + Numpad 0~9)**`n    - Beidziet manuāli rakstīt bieži lietotus e-pastus.`n    - Turiet nospiestu Win un nospiediet ciparu ciparu tastatūrā; saglabātais teksts tiks ievietots, kad atlaidīsiet Win.`n    - Turot Win, īsi nospiediet to pašu ciparu vēlreiz, lai pārietu uz nākamo tekstu šajā slotā. Nospiediet Esc vai atlaidiet Win pie pēdējā 'Nothing', lai neko neievietotu.`n    - Neatceraties ciparu? Shift + Win + Atstarpe atver visu tekstu sarakstu.`n**3. ✨ Simbolu izvēlne un automātiskā aizvietošana (Ctrl + Win + Atstarpe)**`n    - Nemeklējiet simbolus; atveriet izvēlni un izvēlieties!`n    - Ierakstiet '_usd' un nospiediet atstarpi, lai iegūtu '$'.`n**4. 🔀 Tastatūras pārveidošana (Key Mapping)**`n    - Mainiet reti izmantotos taustiņus kā 'Caps Lock'!
                )",
                part2: "
                (
                        - App Settings: Viegli pārvaldiet visas funkcijas`n**1. 📁 [Folders] cilne, ⌨️ [Prompts] cilne**`n    - Organizējiet sarakstus ar pogām [New], [Edit] un [Delete].`n    - Pēc jaunas instalēšanas [Prompts] 1.-3. slotā ir piemēri; savus tekstus pievienojiet, sākot ar tukšo 4. slotu.`n    - {Clipboard}, {Date} un {Time} tekstā tiek aizstāti ar nokopēto tekstu, šodienas datumu un pašreizējo laiku.`n**2. ✏️ [Hotstrings] cilne, 🔀 [Key Remap] cilne**`n    - Pievienojiet savus teksta saīsinājumus [Hotstrings].`n    - Mainiet neizmantotos taustiņus [Key Remap].`n**3. ⚙️ [General] cilne**`n    - Vienuviet pārvaldiet īsinājumtaustiņus, palaišanu kopā ar Windows, iestatījumu mapi, dublēšanu un atjaunošanu.`n    - Nav ciparu tastatūras? Nomainiet Numpad 0~9 uz Standard 0~9 un noklikšķiniet uz [Save & Apply Hotkeys (Restarts)].`n**4. 💾 Saglabāšana un atjaunošana**`n    - Cilnēs Folders, Prompts, Hotstrings un Key Remap katra apstiprinātā darbība tiek uzreiz saglabāta un lietota.`n    - Tikai General izmanto [Save & Apply Hotkeys (Restarts)], jo tur īsinājumtaustiņi tiek mainīti kopā.`n    - [Backup Saved] izveido diskā pašlaik saglabāto iestatījumu dublējumu.`n**5. 📚 Kopīgošana ar komandu: poga [Catalog] augšpusē**`n    - [Export mine]: izvēlieties tekstu slotus un teksta saīsinājumu grupas un noklikšķiniet uz [Save as file...]. Kopīgojamajā failā būs viss to saturs.`n    - [Import] ielādē saņemto failu; atzīmējiet vajadzīgos vienumus un noklikšķiniet uz [Add checked to mine]. Teksta saīsinājumi, kas jums jau ir, netiek mainīti.
                )"
            }
        } else if (langCode == "HU") {
            return {
                tab1: "🚀 Gyors Kezdés",
                tab2: "⚙️ Beállítások",
                part1: "
                (
                        - Az alábbi gyorsbillentyűk az alapértelmezettek. Ha módosította őket, használja a legfelül láthatókat.`n**1. 📂 Mappák megnyitása 1 másodperc alatt (Alapértelmezett: F1)**`n    - Nyomja meg az F1-et bárhol, és megjelenik a mappamenü!`n    - Nyomja meg a Ctrl+F1-et a Fájlkezelőben, és hagyjon jóvá egy nevet az aktuális mappa hozzáadásához.`n**2. ⌨️ Varázslatos gépelés (Alapértelmezett: Win + Numpad 0~9)**`n    - Ne gépelje be kézzel a gyakori e-maileket.`n    - Tartsa lenyomva a Win billentyűt, és nyomjon meg egy számot a számbillentyűzeten; a mentett szöveg a Win felengedésekor kerül beillesztésre.`n    - A Win nyomva tartása közben nyomja meg röviden újra ugyanazt a számot az adott hely következő szövegéhez. Ha megnyomja az Esc billentyűt, vagy az utolsó 'Nothing' elemnél engedi fel a Win billentyűt, semmi sem kerül beillesztésre.`n    - Nem emlékszik a számra? A Shift + Win + Szóköz megnyitja az összes szöveg listáját.`n**3. ✨ Szimbólummenü és Automatikus Csere (Ctrl + Win + Szóköz)**`n    - Ne keressen szimbólumokat; nyissa meg a menüt és válasszon!`n    - Próbálja ki az 'Automatikus cserét'! Írja be az '_usd' szöveget, majd nyomja meg a Szóközt, és '$' lesz belőle.`n**4. 🔀 Billentyűzet Átrendezése (Key Mapping)**`n    - Változtassa meg a ritkán használt billentyűket, mint a 'Caps Lock'!
                )",
                part2: "
                (
                        - App Settings: Kezeljen minden funkciót egyszerűen`n**1. 📁 [Folders] fül, ⌨️ [Prompts] fül**`n    - Rendszerezze listáit a [New], [Edit] és [Delete] gombokkal.`n    - Új telepítés után a [Prompts] 1-3. helyén példák vannak; a saját szövegeit az üres 4. helytől kezdve vegye fel.`n    - A szövegben lévő {Clipboard}, {Date} és {Time} helyére a másolt szöveg, a mai dátum és a pontos idő kerül.`n**2. ✏️ [Hotstrings] fül, 🔀 [Key Remap] fül**`n    - Adja hozzá saját szöveges rövidítéseit a [Hotstrings] fülön.`n    - Rendeljen új funkciót a nem használt billentyűkhöz a [Key Remap] fülön.`n**3. ⚙️ [General] fül**`n    - Egy helyen kezelheti a gyorsbillentyűket, a Windows-zal való indítást, a beállítások mappáját, a biztonsági mentést és a visszaállítást.`n    - Nincs számbillentyűzete? Állítsa át a Numpad 0~9 értéket Standard 0~9 értékre, majd kattintson a [Save & Apply Hotkeys (Restarts)] gombra.`n**4. 💾 Mentés és Visszaállítás**`n    - A Folders, Prompts, Hotstrings és Key Remap füleken minden jóváhagyott művelet azonnal mentésre és alkalmazásra kerül.`n    - Csak a General használja a [Save & Apply Hotkeys (Restarts)] gombot, mert ott a gyorsbillentyűk együtt módosíthatók.`n    - A [Backup Saved] a lemezen jelenleg tárolt beállításokról készít biztonsági mentést.`n**5. 📚 Megosztás a Csapattal: [Catalog] gomb felül**`n    - [Export mine]: válassza ki a prompthelyeket és a szövegesrövidítés-csoportokat, majd kattintson a [Save as file...] gombra. A megosztható fájl ezek teljes tartalmát tartalmazza.`n    - Az [Import] betölti a kapott fájlt; jelölje be a kívánt elemeket, majd kattintson az [Add checked to mine] gombra. A már meglévő szöveges rövidítései nem változnak.
                )"
            }
        } else if (langCode == "RO") {
            return {
                tab1: "🚀 Start Rapid",
                tab2: "⚙️ Setări",
                part1: "
                (
                        - Comenzile rapide de mai jos sunt cele implicite. Dacă le-ai schimbat, folosește-le pe cele afișate sus de tot.`n**1. 📂 Deschide Foldere în 1 Secundă (Comandă rapidă: F1)**`n    - Apasă F1 oriunde și va apărea meniul tău de foldere!`n    - Apasă Ctrl+F1 în Explorer și confirmă un nume pentru a adăuga folderul curent.`n**2. ⌨️ Tastare Magică (Comandă rapidă: Win + Numpad 0~9)**`n    - Nu mai tasta manual e-mailurile frecvente.`n    - Ține apăsat Win și apasă o cifră pe tastatura numerică; textul salvat este inserat când eliberezi Win.`n    - Ținând apăsat Win, apasă din nou scurt aceeași cifră pentru a trece la următorul text din acel slot. Apasă Esc sau eliberează Win pe ultima poziție, 'Nothing', pentru a nu insera nimic.`n    - Ai uitat numărul? Shift + Win + Spațiu deschide lista tuturor textelor.`n**3. ✨ Meniu Simboluri & Înlocuire Automată (Ctrl + Win + Spațiu)**`n    - Nu mai căuta simboluri; deschide meniul și selectează!`n    - Tastează '_usd' și apasă Spațiu pentru a obține '$'.`n**4. 🔀 Remapare Tastatură (Key Mapping)**`n    - Schimbă tastele rar folosite precum 'Caps Lock'!
                )",
                part2: "
                (
                        - App Settings: Gestionează toate funcțiile cu ușurință`n**1. 📁 Tab [Folders], ⌨️ Tab [Prompts]**`n    - Organizează listele cu butoanele [New], [Edit] și [Delete].`n    - La o instalare nouă, sloturile 1-3 din [Prompts] conțin exemple; adaugă textele tale începând cu slotul 4, care este gol.`n    - {Clipboard}, {Date} și {Time} dintr-un text sunt înlocuite cu textul copiat, data de azi și ora curentă.`n**2. ✏️ Tab [Hotstrings], 🔀 Tab [Key Remap]**`n    - Adaugă scurtături de text în tabul [Hotstrings].`n    - Remapează tastele nefolosite în tabul [Key Remap].`n**3. ⚙️ Tab [General]**`n    - Gestionează într-un singur loc comenzile rapide, pornirea cu Windows, folderul de setări, copia de rezervă și restaurarea.`n    - Nu ai tastatură numerică? Schimbă Numpad 0~9 în Standard 0~9 și apasă [Save & Apply Hotkeys (Restarts)].`n**4. 💾 Salvare și Restaurare**`n    - În Folders, Prompts, Hotstrings și Key Remap, fiecare acțiune confirmată este salvată și aplicată imediat.`n    - Doar General folosește [Save & Apply Hotkeys (Restarts)], deoarece comenzile rapide se modifică împreună.`n    - [Backup Saved] face o copie de rezervă a setărilor salvate în prezent pe disc.`n**5. 📚 Partajare cu Echipa: Butonul [Catalog] de Sus**`n    - [Export mine]: alege sloturile de prompturi și grupurile de scurtături de text, apoi apasă [Save as file...]. Fișierul de partajat include tot conținutul lor.`n    - [Import] încarcă un fișier primit; bifează elementele dorite și apasă [Add checked to mine]. Scurtăturile de text pe care le ai deja rămân neschimbate.
                )"
            }
        } else if (langCode == "NO") {
            return {
                tab1: "🚀 Hurtigstart",
                tab2: "⚙️ Innstillinger",
                part1: "
                (
                        - Hurtigtastene nedenfor er standardvalgene. Har du endret dem, bruker du dem som vises helt øverst.`n**1. 📂 Åpne mapper på 1 sekund (Standard: F1)**`n    - Trykk F1 hvor som helst for å åpne mappemenyen!`n    - Trykk Ctrl+F1 i Utforsker og bekreft et navn for å legge til gjeldende mappe.`n**2. ⌨️ Magisk automatisk skriving (Standard: Win + Numpad 0~9)**`n    - Slutt å skrive vanlige e-poster manuelt.`n    - Hold inne Win og trykk et tall på talltastaturet; den lagrede teksten settes inn når du slipper Win.`n    - Mens du holder Win, trykk kort på samme tall igjen for å gå til neste tekst på den plassen. Trykk Esc, eller slipp Win på 'Nothing' til slutt, for ikke å sette inn noe.`n    - Husker du ikke tallet? Shift + Win + Mellomrom åpner en liste over alle tekstene.`n**3. ✨ Symbolmeny & automatisk erstatning (Ctrl + Win + Mellomrom)**`n    - Ikke let etter symboler; åpne menyen og velg!`n    - Prøv 'automatisk erstatning'! Skriv '_usd' og trykk Mellomrom for å få '$'.`n**4. 🔀 Endre tastatur (Key Mapping)**`n    - Bytt ut lite brukte taster som 'Caps Lock'!
                )",
                part2: "
                (
                        - App Settings: Administrer alle funksjoner enkelt`n**1. 📁 [Folders]-fane, ⌨️ [Prompts]-fane**`n    - Organiser listene dine med knappene [New], [Edit] og [Delete].`n    - Etter en ny installasjon inneholder plass 1 til 3 i [Prompts] eksempler; legg inn egne tekster fra plass 4, som er tom.`n    - {Clipboard}, {Date} og {Time} i en tekst erstattes med den kopierte teksten, dagens dato og klokkeslettet.`n**2. ✏️ [Hotstrings]-fane, 🔀 [Key Remap]-fane**`n    - Legg til dine egne tekstsnarveier i [Hotstrings].`n    - Gi ubrukte taster nye funksjoner i [Key Remap].`n**3. ⚙️ [General]-fane**`n    - Administrer hurtigtaster, oppstart med Windows, innstillingsmappen, sikkerhetskopi og gjenoppretting på ett sted.`n    - Har du ikke talltastatur? Endre Numpad 0~9 til Standard 0~9 og klikk [Save & Apply Hotkeys (Restarts)].`n**4. 💾 Lagring og gjenoppretting**`n    - I Folders, Prompts, Hotstrings og Key Remap blir hver bekreftede endring lagret og tatt i bruk med en gang.`n    - Bare General bruker [Save & Apply Hotkeys (Restarts)], fordi hurtigtastene endres samlet der.`n    - [Backup Saved] sikkerhetskopierer innstillingene som er lagret på disken nå.`n**5. 📚 Del med teamet: [Catalog]-knappen øverst**`n    - [Export mine]: velg tekstplasser og grupper med tekstsnarveier, og klikk [Save as file...]. Filen du deler, inneholder alt innholdet i dem.`n    - [Import] laster inn en fil du har fått; huk av det du vil ha, og klikk [Add checked to mine]. Tekstsnarveier du allerede har, blir ikke endret.
                )"
            }
        } else { ; EN (default)
            return {
                tab1: "🚀 Quick Start",
                tab2: "⚙️ App Settings",
                part1: "
                (
                        - The hotkeys below are the defaults. If you changed them, use the ones shown at the very top.`n**1. 📂 Open Folders in 1 Second (Default Hotkey: F1)**`n    - Press F1 anywhere and your saved folders menu will instantly appear!`n    - Press Ctrl+F1 in Explorer and confirm a nickname to add the current folder to your list.`n**2. ⌨️ Magical Auto-Typing (Default Hotkey: Win + Numpad 0~9)**`n    - Stop typing your frequent emails, AI prompts, or addresses manually.`n    - Hold Win and press a number on the numpad; your saved text is typed when you release Win.`n    - While holding Win, tap the same number again to move to the next prompt in that slot. Press Esc, or release Win on 'Nothing' at the end, to type nothing.`n    - Forgot the number? Shift + Win + Space opens a list of all your prompts.`n**3. ✨ Symbol Menu & Auto-Replace (Hotkey: Ctrl + Win + Space)**`n    - No more searching for complex symbols; just open the menu and select!`n    - Try 'Auto-Replace'! For example, type '_usd' and press Space to get '$'.`n**4. 🔀 Remap Your Keyboard (Key Mapping)**`n    - Change rarely used keys like 'Caps Lock' to suit your hands perfectly!
                )",
                part2: "
                (
                        - App Settings: Manage all your features easily`n**1. 📁 [Folders] Tab, ⌨️ [Prompts] Tab**`n    - Organize your lists exactly as you want with the [New], [Edit], and [Delete] buttons.`n    - A new install has samples in slots 1 to 3 of [Prompts], so add your own prompts from the empty slot 4 onward.`n    - {Clipboard}, {Date}, and {Time} in a prompt are replaced with the copied text, today's date, and the current time.`n**2. ✏️ [Hotstrings] Tab, 🔀 [Key Remap] Tab**`n    - Add your custom text expansions in the [Hotstrings] tab.`n    - Remap unused keys to new functions in the [Key Remap] tab.`n**3. ⚙️ [General] Tab**`n    - Manage hotkeys, Windows startup, the settings folder, backup, and restore in one place.`n    - No numeric keypad? Change Numpad 0~9 to Standard 0~9 and click [Save & Apply Hotkeys (Restarts)].`n**4. 💾 Save and Recovery**`n    - Folders, Prompts, Hotstrings, and Key Remap save and apply each confirmed action immediately.`n    - Only General uses [Save & Apply Hotkeys (Restarts)] because its hotkey values are edited together.`n    - [Backup Saved] captures the configuration currently stored on disk.`n**5. 📚 Share with Your Team: [Catalog] Button at the Top**`n    - [Export mine]: choose the prompt slots and hotstring groups to share, then click [Save as file...]. The file includes everything in them.`n    - [Import] loads a file you received; check the items you want and click [Add checked to mine]. Hotstrings you already have stay as they are.
                )"
            }
        }
    }

    GetManualShortcutSummary(langCode) {
        settings := ConfigReadAppSettings()
        if (settings.PromptModifier == "") {
            promptRange := "Disabled"
        } else {
            promptPrefix := FormatHotkeyDisplay(settings.PromptModifier) . (settings.PromptUseNumpad ? "Num" : "")
            promptRange := promptPrefix . "0 ~ " . promptPrefix . "9"
        }
        heading := langCode == "KR" ? "현재 적용된 단축키" : "Current Shortcuts"
        return "**" . heading . "**`n"
            . "    - Favorites: " . FormatHotkeyDisplay(settings.MainHotkey) . " | Add Current Folder: " . FormatHotkeyDisplay(GetAddFolderHotkey(settings.MainHotkey)) . "`n"
            . "    - Quick Prompts: " . promptRange . " | Popup Menu: " . FormatHotkeyDisplay(GetPromptMenuHotkey()) . "`n"
            . "    - Emoji & Symbols: " . FormatHotkeyDisplay(settings.EmojiHotkey) . " | Exit: " . FormatHotkeyDisplay(settings.ExitHotkey)
    }

    BuildManualText(langCode, texts) {
        return GetManualShortcutSummary(langCode) . "`n`n"
            . texts.tab1 . "`n" . texts.part1 . "`n`n"
            . texts.tab2 . "`n" . texts.part2
    }

    ; The plain fallback cannot show bold, so drop the ** marks.
    BuildPlainText(langCode, texts) {
        return StrReplace(BuildManualText(langCode, texts), "**")
    }

    ; HTML conversion and blue highlight helper
    FormatTextToHtml(txt) {
        ; HTML special character encoding
        txt := StrReplace(txt, "&", "&amp;")
        txt := StrReplace(txt, "<", "&lt;")
        txt := StrReplace(txt, ">", "&gt;")

        ; Markdown bold (**text**) processing
        txt := RegExReplace(txt, "\*\*([^\*]+)\*\*", "<b>$1</b>")

        ; Newline handling
        txt := StrReplace(txt, "`r`n", "<br>")
        txt := StrReplace(txt, "`n", "<br>")
        txt := StrReplace(txt, "`r", "<br>")

        ; Indentation whitespace handling
        txt := StrReplace(txt, "    ", "&nbsp;&nbsp;&nbsp;&nbsp;")

        ; Style text inside parentheses with blue (#0056b3) and bold
        txt := RegExReplace(txt, "\(([^)]+)\)", "<span style='color:#0056b3; font-weight:bold;'>($1)</span>")

        htmlStr := "<!DOCTYPE html>`n<html>`n<head>`n<meta http-equiv='X-UA-Compatible' content='IE=edge'>`n"
        htmlStr .= "<style>`n"
        htmlStr .= "html, body { margin: 0; padding: 0; border: 0; background-color: #ffffff; overflow-y: auto; overflow-x: hidden; }`n"
        htmlStr .= "body { font-family: 'Segoe UI', 'Malgun Gothic', sans-serif; font-size: 11pt; color: #333333; line-height: 1.55; }`n"
        htmlStr .= "</style>`n</head>`n<body>`n" . txt . "`n</body>`n</html>"

        return htmlStr
    }

    ; Load initial text content
    texts := GetManualTexts(lang)

    initLayout := CalculateManualLayout(initSize.Width, initSize.Height)
    contentPos := "x" . initLayout.ContentX . " y" . initLayout.ContentY . " w" . initLayout.ContentW . " h" . initLayout.ContentH

    ; Create ActiveX HTMLFile control for rich text display. Some managed PCs
    ; block ActiveX by policy, and an unguarded failure here would take the whole
    ; manual window with it — so fall back to a plain read-only Edit.
    edtManual := ""
    plainManual := ""
    try {
        edtManual := mGui.Add("ActiveX", contentPos, "htmlfile")
    } catch {
        edtManual := ""
    }
    if (edtManual) {
        try {
            doc := edtManual.Value
            doc.write(FormatTextToHtml(BuildManualText(lang, texts)))
            doc.close()
        } catch {
            ; The control exists but cannot render. Hide it rather than stacking
            ; the fallback on top of a live control at the same coordinates.
            try edtManual.Visible := false
            edtManual := ""
        }
    }
    ; This window keeps the light system background, so the text must not take the
    ; dark theme's white font set above.
    if (!edtManual)
        plainManual := mGui.Add("Edit", contentPos . " ReadOnly Multi cBlack BackgroundWhite", BuildPlainText(lang, texts))

    ; --- Dynamic update on language change ---
    ddlLang.OnEvent("Change", OnLangChange)
    OnLangChange(*) {
        langMap := Map(1, "EN", 2, "KR", 3, "PL", 4, "FR", 5, "DE", 6, "ES", 7, "IT", 8, "GR", 9, "PT", 10, "CZ", 11, "LV", 12, "HU", 13, "RO", 14, "NO")
        newLang := langMap[ddlLang.Value]
        newTexts := GetManualTexts(newLang)
        SaveManualLanguage(newLang)

        ; The plain fallback still has to follow the language change, or the
        ; dropdown and the saved preference would move while the text did not.
        if (edtManual == "") {
            if (plainManual)
                plainManual.Value := BuildPlainText(newLang, newTexts)
            return
        }
        doc := edtManual.Value
        doc.open()
        doc.write(FormatTextToHtml(BuildManualText(newLang, newTexts)))
        doc.close()
    }

    CloseManual(*) {
        try mGui.Destroy()
        if (parentHwnd && WinExist("ahk_id " . parentHwnd)) {
            if (DllCall("IsWindowVisible", "ptr", parentHwnd, "int"))
                try WinActivate("ahk_id " . parentHwnd)
        }
    }
    mGui.OnEvent("Close", CloseManual)
    mGui.OnEvent("Escape", CloseManual)

    btnClose := mGui.Add("Button", "x" . initLayout.BtnX . " y" . initLayout.BtnY . " w" . initLayout.BtnW . " h" . initLayout.BtnH . " Default", "Close")
    btnClose.OnEvent("Click", CloseManual)

    OnManualSize(guiObj, minMax, width, height) {
        if (minMax == -1)
            return
        layout := CalculateManualLayout(width, height)
        if (edtManual)
            edtManual.Move(layout.ContentX, layout.ContentY, layout.ContentW, layout.ContentH)
        else if (plainManual)
            plainManual.Move(layout.ContentX, layout.ContentY, layout.ContentW, layout.ContentH)
        btnClose.Move(layout.BtnX, layout.BtnY, layout.BtnW, layout.BtnH)
    }
    mGui.OnEvent("Size", OnManualSize)

    ShowCenteredOnMouse(mGui, "w" . initSize.Width . " h" . initSize.Height)
}
