*Przeczytaj w innych językach: [English](README.md), [한국어](README.ko.md), [Polski](README.pl.md)*

# ⚡ SwiftDeck: Skróty klawiszowe, automatyzacja promptów i wsparcie raportowania

**[📘 Instrukcja na jednej stronie](#instrukcja-na-jednej-stronie)** · **[🎬 Pokaz (41 sekund)](#zobacz-jak-to-działa)** · **[⬇️ Pobierz instrukcję (PPT)](https://raw.githubusercontent.com/KwangBeomPark/02_SwiftDeck/main/docs/manual/SwiftDeck_Manual.pl.pptx)**

<p align="center">
  <img src="./assets/swiftdeck_infographic.svg" width="950" alt="SwiftDeck - Architektura techniczna i wydajność automatyzacji">
</p>

> **Zmiana klawiszy · Często używane prompty i fragmenty SQL · Wsparcie przygotowania raportów**

**SwiftDeck** to praktyczne narzędzie dla systemu Windows, które pomaga członkom zespołu sprawniej wykonywać codzienne zadania biurowe.

W codziennej pracy biurowej i przy raportowaniu pracownicy wielokrotnie przechodzą przez wiele poziomów folderów sieciowych, uruchamiają cykliczne zapytania SQL i ERP oraz wklejają powtarzalne teksty. Program udostępnia te czynności pod skrótami klawiszowymi, umożliwiając błyskawiczne otwieranie folderów roboczych i wstawianie szablonów raportowych bez zbędnych kliknięć myszą. `F1` otwiera menu folderów, a `Shift + Win + Spacja` menu promptów.

## Instrukcja na jednej stronie

<p align="center">
  <a href="https://raw.githubusercontent.com/KwangBeomPark/02_SwiftDeck/main/docs/manual/SwiftDeck_Manual.pl.pptx"><img src="./docs/manual/SwiftDeck_Manual.pl.png" width="926" alt="Instrukcja SwiftDeck na jednej stronie: menu folderów F1, zapisane prompty Win+Num 1, symbole v.v, zmiana klawiszy, trzy kroki na początek i pomoc w razie problemów"></a>
</p>

*Kliknij obraz, aby pobrać instrukcję PowerPoint z pokazem i pierwszą konfiguracją (3 slajdy, około 1,4 MB). Nagrania odtwarzają się w pokazie slajdów (F5). Inne języki:* [한국어](https://raw.githubusercontent.com/KwangBeomPark/02_SwiftDeck/main/docs/manual/SwiftDeck_Manual.ko.pptx) · [English](https://raw.githubusercontent.com/KwangBeomPark/02_SwiftDeck/main/docs/manual/SwiftDeck_Manual.en.pptx)

## Zobacz, jak to działa

<p align="center">
  <img src="./assets/swiftdeck-demo.pl.gif" width="926" alt="Demo SwiftDeck z polskimi napisami: otwieranie folderu z menu F1, wklejanie zapisanych promptów, wpisywanie symboli i używanie klawiszy o zmienionym działaniu">
</p>

*41 sekund, nagranie w Notatniku na przykładowych danych; czas oczekiwania wycięto. Zmiana klawiszy Caps Lock i F8 to przykład: żaden klawisz nie zmienia działania, dopóki tego nie ustawisz. Jak dodać własne foldery i prompty: [Pierwsza konfiguracja](#pierwsza-konfiguracja).*

## Główne funkcje

- **📂 Szybka nawigacja do folderów**: Otwieraj najczęściej używane foldery, foldery z plikami pobranymi z ERP, foldery dokumentacji miesięcznej i udostępnione dyski sieciowe z menu otwieranego skrótem klawiszowym. Obsługuje przeglądanie podfolderów do 2 poziomów z inteligentnym buforowaniem (cache). Wolny lub odłączony dysk sieciowy nie opóźnia otwarcia menu.
- **⌨️ Automatyzacja tekstu, promptów i SQL**: Wprowadzaj długie bloki tekstu, zapytania SQL, prompty AI lub sekwencje klawiszy sterujących, takie jak `{Enter}`, `{Tab}`, `{Wait:500}`, `{Ctrl+S}`. Przy uruchomieniu promptu `{Clipboard}`, `{Date}` i `{Time}` są zastępowane skopiowanym tekstem, dzisiejszą datą i bieżącą godziną.
- **📋 Podręczne menu promptów**: Naciśnij `Shift + Win + Spacja`, aby natychmiast wyświetlić wszystkie zapisane prompty w menu podręcznym przy kursorze myszy — bez konieczności pamiętania numerów slotów. Slotom można też nadawać nazwy.
- **✏️ Skróty tekstowe (Hotstrings)**: Rozwijaj krótkie zdefiniowane skróty w pełne szablony e-mail, formułki raportowe, symbole lub standardowe komunikaty natychmiast po naciśnięciu spacji lub klawisza Enter. Skrót można też ustawić tak, aby rozwijał się bezpośrednio po innych literach.
- **🔀 Zmiana klawiszy (Key Remap)**: Przypisz rzadko używanym klawiszom (np. CapsLock) praktyczne skróty, kliknięcia myszy lub czynności potrzebne w Twojej pracy.
- **📚 Katalogi ustawień**: Wyeksportuj swoje prompty i skróty tekstowe do jednego pliku `.swiftdeck`. Odbiorca może go przejrzeć i dodać tylko wybrane pozycje albo przełączyć się na cały zestaw.

---

## 🚀 Pobieranie i instalacja (Instalator One-Click)

**SwiftDeck** jest dystrybuowany jako standardowy instalator Windows dla bieżącego użytkownika (**`App02_SwiftDeck_Setup_vX.Y.Z.exe`**), który **nie wymaga uprawnień administratora (UAC)** i instaluje się bez problemu na komputerach firmowych.

### 📥 Instrukcja instalacji

1. Przejdź do zakładki **[Releases](https://github.com/KwangBeomPark/02_SwiftDeck/releases)** na GitHubie.
2. Pobierz najnowszy instalator **`App02_SwiftDeck_Setup_vX.Y.Z.exe`**.
3. Uruchom pobrany plik. Aplikacja zainstaluje się automatycznie w `%LOCALAPPDATA%\Programs\SwiftDeck`, bez pytania o zgodę UAC.
4. Stare skróty i wpisy autostartu w rejestrze zostaną usunięte, a Twoje ustawienia (folder `UserSetting`) pozostaną nienaruszone podczas aktualizacji i po odinstalowaniu.
5. Uruchom SwiftDeck z menu Start, skrótu na pulpicie lub zasobnika systemowego.

### 🛡️ Co pokaże Windows

**Od wersji 1.4.0 wydania SwiftDeck są podpisane cyfrowo.** Pliki wykonywalne mają podpis Authenticode (SHA-256, ze znacznikiem czasu) złożony certyfikatem Certum dla deweloperów open source, wystawionym na autora. Dzięki temu Windows może pokazać, kto opublikował plik, i potwierdzić, że od tamtej pory nikt go nie zmienił.

Czego się spodziewać:

| Zabezpieczenie | Co się stanie |
| --- | --- |
| **Inteligentna kontrola aplikacji (Smart App Control)** | Aplikacja **działa**. Sprawdzono to na komputerze, na którym funkcja ta aktywnie blokowała programy: podpisana wersja 1.4.0 uruchomiła się normalnie, a niepodpisana kompilacja tej samej aplikacji była całkowicie blokowana. |
| **SmartScreen** | Przy pierwszych pobraniach może się jeszcze pojawić okno „System Windows ochronił ten komputer” (Windows protected your PC). Certyfikat jest nowy, a SmartScreen buduje zaufanie do certyfikatu stopniowo, wraz z liczbą pobrań. Kliknij **Więcej informacji** (More info), sprawdź, czy wydawcą jest **Open Source Developer KWANG BEOM PARK**, a potem kliknij **Uruchom mimo to** (Run anyway). |
| **Antywirus lub zasady firmy** | Nadal mogą zablokować plik lub przenieść go do kwarantanny według własnych reguł. Poproś dział IT o zezwolenie. |

**Sprawdź wydawcę przed uruchomieniem.** Kliknij plik `.exe` prawym przyciskiem myszy → **Właściwości** (Properties) → **Podpisy cyfrowe** (Digital Signatures). W kolumnie z nazwą podpisującego (Name of signer) powinno być `Open Source Developer KWANG BEOM PARK`. Zaznacz podpis → **Szczegóły** (Details) → **Wyświetl certyfikat** (View Certificate). Karta **Ogólne** (General) powinna pokazywać te dane (tu w angielskim Windows):

```text
Issued to:  Open Source Developer KWANG BEOM PARK
Issued by:  Certum Code Signing 2021 CA
```

Jeśli nie ma karty **Podpisy cyfrowe** albo nazwa jest inna, to nie jest plik opublikowany tutaj — usuń go.

**Jeśli komputer nadal blokuje aplikację**, pomoże właśnie podpis: poproś dział IT o dopuszczenie SwiftDeck według wydawcy. Na podstawie powyższego certyfikatu IT może dokładnie potwierdzić, kto podpisał plik, czego przy niepodpisanym pliku nie da się zrobić.

W wielu środowiskach można też uruchomić aplikację z kodu źródłowego: zainstaluj [AutoHotkey v2](https://www.autohotkey.com/) i uruchom `src/SwiftDeck.ahk`. Ma to jednak ograniczenia. Interpreter AutoHotkey jest rozpowszechniany **bez podpisu**, więc ten sposób działa tam, gdzie Windows już ufa temu popularnemu programowi, ale nie ominie ścisłej listy dozwolonych wydawców WDAC lub AppLocker. Przy takich regułach blokowany jest właśnie niepodpisany interpreter, dlatego lepiej poprosić o dopuszczenie podpisanego pliku SwiftDeck.

W żadnym przypadku nie wyłączaj inteligentnej kontroli aplikacji, aby obejść blokadę: wyłącza to ochronę na całym komputerze, a nie tylko dla tej aplikacji. W niedawno zaktualizowanym Windows 11 można ją ponownie włączyć w Zabezpieczeniach Windows, ale starsze wersje wymagają zresetowania komputera lub ponownej instalacji Windows ([Microsoft: często zadawane pytania](https://support.microsoft.com/pl-pl/windows/security/threat-malware-protection/smart-app-control-frequently-asked-questions)).

### 🔍 Sprawdzanie pobranego pliku

Podpis instalatora i suma SHA-256 to dwa osobne sprawdzenia. Każde nowe wydanie zawiera pliki `SHA256SUMS.txt` i `build-manifest.json`:

```powershell
Get-FileHash .\App02_SwiftDeck_Setup_v1.5.2.exe -Algorithm SHA256
```

Wyświetlona suma musi być taka sama jak w wierszu z nazwą tego pliku w `SHA256SUMS.txt`. Jeśli jest inna, usuń plik i pobierz go ponownie.

### 🔄 Automatyczne aktualizacje

SwiftDeck raz dziennie przy uruchomieniu sprawdza, czy jest nowa wersja. Aby sprawdzić od razu, wybierz **Check for Updates** w menu zasobnika systemowego.

Przed aktualizacją program sprawdza produkt, wersję, nazwę instalatora, rozmiar i sumę SHA-256 z `build-manifest.json`. SwiftDeck uruchamia instalator tylko wtedy, gdy plik ma ważny podpis ze znacznikiem czasu, złożony tym samym certyfikatem wydawcy, którym podpisano działającą aplikację. Twoje ustawienia w `UserSetting` pozostają bez zmian.

Pobierz instalator z [Releases](https://github.com/KwangBeomPark/02_SwiftDeck/releases) i uruchom go samodzielnie, gdy:

- aktualizujesz po raz pierwszy z wersji 1.4.1 lub starszej
- uruchamiasz program z kodu źródłowego albo znajduje się on w miejscu tylko do odczytu
- zmienił się certyfikat wydawcy albo zasady firmy blokują sprawdzanie podpisu

### 🛠️ Dla zaawansowanych i programistów (własna kompilacja)

1. Zainstaluj [AutoHotkey v2](https://www.autohotkey.com/).
2. Sklonuj to repozytorium.
3. Dostosuj `src/SwiftDeck.ahk` do swoich potrzeb.
4. Uruchom `scripts/build.ps1`, aby skompilować program, przygotować instalator i zapisać manifest aktualizacji.

Aby utworzyć podpisaną kompilację, zaimportuj swój certyfikat do podpisywania kodu do osobistego magazynu certyfikatów i podaj jego odcisk palca (thumbprint):

```powershell
.\scripts\build.ps1 -CertificateThumbprint <thumbprint>
```

Podpis jest składany przed zapisaniem sumy SHA-256 w `build-manifest.json`, więc mechanizm aktualizacji może zweryfikować podpisaną kompilację. Bez tego parametru kompilacja jest niepodpisana.

Kroki oficjalnego wydania w tym repozytorium opisuje [procedura wydania](RELEASE_CHECKLIST.md) (po koreańsku).

### Struktura repozytorium

```text
src/      Plik startowy i biblioteki AutoHotkey
tests/    Testy; scripts/build.ps1 uruchamia wszystkie tests/*Tests.ahk i przerywa kompilację przy każdym błędzie
scripts/  Kompilacja, pakowanie, podpisywanie i opcjonalna publikacja wydania
installer/ Definicja instalatora (Inno Setup)
docs/     Przewodniki dla programistów i instrukcja kopii zapasowej ustawień; wcześniejsze przeglądy są w docs/history/
assets/   Publiczne obrazy, ikony i materiały do README
dist/     Lokalny wynik kompilacji, poza Gitem
release/  Jeden podpisany instalator App02, SHA256SUMS.txt i build-manifest.json; poza Gitem
```

Pliki binarne wydań należy przesyłać do GitHub Releases, a nie zapisywać w repozytorium.

---

## 💼 Praktyczne zastosowania w FinOps i biurze

- **Foldery zamknięcia miesiąca**: Naciśnij `F1`, aby otworzyć menu z folderami zamknięcia miesiąca, plikami pobranymi z ERP, dokumentacją i dyskami sieciowymi — wszystko w zasięgu jednego kliknięcia.
- **Prompty SQL i AI**: Naciśnij przypisany skrót lub otwórz podręczne menu promptów (`Shift + Win + Spacja`), aby automatycznie wpisać zapisany prompt AI lub zapytanie SQL.
- **Standardowe szablony e-mail**: Zarejestruj krótki skrót tekstowy, np. `;t1`, a po jego wpisaniu pojawi się pełna treść wiadomości z raportem, wnioskiem budżetowym lub codzienną informacją o stanie gotówki.
- **Podręczne menu promptów**: Przeglądaj prompty slot po slocie i uruchamiaj je z menu przy kursorze myszy — wygodne, gdy masz wiele zestawów promptów AI.
- **Mniejsze zmęczenie**: Przypisz powtarzalne czynności klawiatury lub myszy innym klawiszom, aby odciążyć nadgarstki podczas długiej pracy w Excelu, ERP lub przy kopiowaniu i wklejaniu.
- **Wspólny standard w zespole**: Jedna osoba udostępnia swoje prompty i skróty tekstowe jako plik katalogu, a pozostali dodają potrzebne pozycje, zachowując własne ustawienia.

---

## 📖 Instrukcja obsługi

### Pierwsza konfiguracja

1. **Folder**: Otwórz folder w Eksploratorze plików, naciśnij `Ctrl + F1`, sprawdź nazwę i kliknij **OK**. Folder pojawi się w menu `F1`.
2. **Prompt**: Naciśnij `F1` → **App Settings** → karta **Prompts** → **New**, wpisz tytuł i tekst, a potem kliknij **Add Prompt**. Po nowej instalacji sloty 1–3 zawierają już przykładowe prompty, więc w polu **Slot** wybierz pusty slot 4; wtedy od razu wkleisz prompt skrótem `Win + Numpad 4`. Na nagraniu poniżej slot 1 jest pusty.

<p align="center">
  <img src="./assets/swiftdeck-setup.pl.gif" width="926" alt="32-sekundowa instrukcja z polskimi napisami: dodanie folderu skrótem Ctrl+F1 w Eksploratorze, a potem dodanie promptu w oknie ustawień i wklejenie go skrótem Win+Num 1">
</p>

### Co jest na kartach ustawień

✔ **Folders**: Zarządzaj ścieżkami często używanych folderów i szybko do nich przechodź. Podfoldery można przeglądać do 2 poziomów w głąb. Folder sieciowy w menu `F1` pokazuje najpierw **Load subfolders (network)…**; wybierz tę pozycję, aby wczytać podfoldery. Gdy później się zmienią, wybierz **Refresh subfolders**.<br>
✔ **Prompts**: Wstawiaj powtarzalne teksty i uruchamiaj makra z poleceniami takimi jak `{Wait:500}` (czekaj pół sekundy) oraz klawiszami, np. `{Enter}` i `{Tab}`. Obsługuje `{Ctrl+S}`, `{Alt+Tab}` i inne kombinacje klawiszy oraz `{Clipboard}`, `{Date}` i `{Time}` dla wartości, które się zmieniają.<br>
✔ **Hotstrings**: Zapisuj skróty tekstowe, które rozwijają się od razu po naciśnięciu spacji lub klawisza Enter.<br>
✔ **Key Remap**: Przypisuj klawiszom fizycznym bardziej przydatne skróty lub kliknięcia myszy.<br>
✔ **📚 Catalog**: Przycisk u góry okna ustawień. Eksportuj prompty i skróty tekstowe do pliku albo wybierz pozycje z otrzymanego pliku.<br>
✔ **General**: Skróty klawiszowe, automatyczne uruchamianie wraz z systemem Windows, folder ustawień, kopie zapasowe zapisanych ustawień, przywracanie i reset do ustawień fabrycznych.<br>
✔ Zmiany w **Folders**, **Prompts**, **Hotstrings** i **Key Remap** są zapisywane i stosowane od razu po każdej zatwierdzonej czynności. Skróty na karcie **General** zmienia się razem, więc zapisz je przyciskiem **Save & Apply Hotkeys (Restarts)**; SwiftDeck uruchamia się wtedy ponownie. Jeśli zamkniesz okno lub program z niezapisanymi zmianami w General, możesz wybrać **Save All**, **Discard** albo **Keep Editing**.

> Wbudowaną instrukcję otworzysz przez **App Settings → Manual**. Lista skrótów w instrukcji powstaje na podstawie ustawień aktywnych na Twoim komputerze, a przy ponownym otwarciu instrukcja wyświetla się w ostatnio wybranym języku.

---

## ⌨️ Najważniejsze skróty i sterowanie

| Skrót | Funkcja |
| :--- | :--- |
| `F1` (domyślnie) | Otwórz menu ulubionych folderów z dowolnego miejsca |
| `Win + Numpad (0–9)` (domyślnie) | Uruchom prompt z danego slotu. Kolejne naciśnięcia cyfry przy wciśniętym `Win` wybierają następny prompt w slocie; puszczenie `Win` uruchamia go, a `Esc` anuluje |
| `Shift + Win + Spacja` | Wyświetl **podręczne menu promptów** przy kursorze myszy |
| `Ctrl + Win + Spacja` (domyślnie) | Otwórz menu emoji i symboli |
| `Ctrl + F1` (domyślnie) | Dodaj bieżący folder Eksploratora do ulubionych. Jeśli zmienisz skrót ulubionych, SwiftDeck dobierze i pokaże pokrewny skrót, który z niczym nie koliduje |
| Skrót tekstowy, a potem `Spacja`, np. `_br` | Rozwiń skrót w pełny tekst, tutaj `Best regards,`. Własne skróty mogą zawierać długi tekst lub szablon e-mail |
| `Ctrl + Win + Esc` (domyślnie) | Zamknij SwiftDeck |
| `Menu zasobnika systemowego` | Otwórz App Settings i powiązane menu |

---

## ⚙️ Plik ustawień i wdrożenie w zespole

SwiftDeck przechowuje aktywne ustawienia w folderze `UserSetting` obok pliku programu lub pliku startowego kodu źródłowego: `config.ini` z ogólnymi skrótami oraz cztery pliki INI poszczególnych funkcji. Istniejące ustawienia z folderu Roaming są kopiowane jednorazowo i sprawdzane; pierwszeństwo mają ustawienia w miejscu docelowym, a oryginały pozostają. Dawne wartości z rejestru są kopiowane tylko wtedy, gdy danego ustawienia brakuje w plikach.

Folder ustawień otworzysz tak:

```text
Menu zasobnika systemowego → Open Settings Folder
```

Te same czynności są dostępne w **App Settings → General → Data, Startup & Recovery**:

- **Open Folder** otwiera lokalny folder ustawień.
- **Backup Saved** tworzy kopię zapasową pięciu plików INI zapisanych obecnie na dysku. Zaimportowane katalogi nie są w niej uwzględniane. Jeśli karta General ma niezapisane zmiany, najpierw je zastosuj.
- **Restore** prosi o potwierdzenie, zastępuje bieżącą konfigurację i ponownie uruchamia SwiftDeck. Ze starszych kopii z czterema plikami przywracane są też ogólne skróty do `config.ini`.
- **Factory Reset** zachowuje kopie zapasowe, ale po potwierdzeniu zastępuje aktywne ustawienia domyślnymi.

**Gdy Restore nie wystarczy.** SwiftDeck odświeża `Backups\<plik>.bak` przy każdym uruchomieniu, więc jeśli zauważysz problem dopiero po ponownym uruchomieniu, ta kopia już go zawiera. Przed nadpisaniem poprzedni plik `.bak` jest zachowywany jako `Backups\<plik>.bak.YYYYMMDD`: jeden na dzień, łącznie z pięciu dni. **Restore** używa tylko zwykłego pliku `.bak`. Aby cofnąć się dalej, otwórz folder ustawień, zamknij SwiftDeck i zastąp odpowiedni plik `.ini` kopią wybranego pliku z datą, zachowując nazwę pliku `.ini`. Potem uruchom program ponownie.

### Udostępnianie zespołowi

**Udostępniaj prompty i skróty tekstowe jako katalog.** W oknie ustawień otwórz `📚 Catalog` i użyj `📤 Export mine`, aby utworzyć plik `.swiftdeck`. Odbiorca klika `📥 Import`, a potem wybiera jedną z opcji:

- `➕ Add checked to mine` dodaje do jego ustawień tylko zaznaczone pozycje.
- `🔄 Switch to this catalog` zastępuje wszystkie jego prompty, nazwy slotów i skróty tekstowe. Ustawienia sprzed przełączenia są zapisywane jako katalog, więc można do nich wrócić.

Katalogi nie zawierają ulubionych folderów, zmian klawiszy ani ustawień ogólnych. Aby wszyscy mieli te same ścieżki folderów, udostępnij odpowiedni plik `.ini`: odbiorca zamyka SwiftDeck i umieszcza plik w `UserSetting`, co **nadpisuje całą dotychczasową zawartość tego pliku**.

---

## 🔐 Bezpieczeństwo i prywatność

- SwiftDeck działa lokalnie w Windows. Ustawienia są przechowywane na komputerze użytkownika, a aplikacja ich nie synchronizuje.
- Gdy w oknie edycji promptu klikniesz **Translate**, cała treść z pola tekstowego jest wysyłana do publicznej usługi tłumaczenia Google. Do tłumaczenia nic nie jest wysyłane, dopóki nie klikniesz tego przycisku.
- Jeśli brakuje dołączonych obrazów, aplikacja może pobrać publiczne elementy interfejsu, takie jak przycisk Buy Me a Coffee lub ikona GitHub.
- Aplikacja raz dziennie pyta GitHub o nową wersję i pobiera z niego instalator, gdy wybierzesz aktualizację. Twoje ustawienia i prompty nie są wysyłane.
- Ścieżki folderów, prompty, skróty tekstowe i zmiany klawiszy są zapisywane tylko w lokalnych plikach `.ini`. Katalogi też pozostają na Twoim komputerze, w `UserSetting\Catalog`, i opuszczają go tylko wtedy, gdy sam wyślesz plik.
- **Ścieżki folderów są sprawdzane przed otwarciem**: SwiftDeck sprawdza, czy cel istnieje i jest folderem, a następnie przekazuje go jako argument w cudzysłowie. Nie używa przy tym powłoki poleceń, więc znaki takie jak `&`, `|`, `>` i `<` w nazwie folderu nie mogą dołączyć innych poleceń. Dlatego też zwykły folder, np. `Sales & Marketing`, otwiera się poprawnie, zamiast zostać odrzucony.
- **Wydania są podpisane cyfrowo** od wersji 1.4.0 certyfikatem Certum dla deweloperów open source, a każde zawiera plik `SHA256SUMS.txt` do sprawdzenia pobranego pliku. Zobacz [Co pokaże Windows](#%EF%B8%8F-co-pokaże-windows).
- Nie zapisuj haseł, kluczy API, danych logowania ani ściśle poufnych informacji w promptach i skrótach tekstowych.
- Przed przekazaniem katalogów i plików `.ini` innym osobom dokładnie sprawdź ich zawartość.

---

## 👨‍💼 O projekcie

**Nie jestem zawodowym programistą, tylko menedżerem finansowym, który chciał własnoręcznie ograniczyć powtarzalną pracę swojego zespołu.**

Widziałem, jak codzienne czynności — złożone zapytania w ERP, szukanie rozproszonych folderów zamknięcia miesiąca i pisanie rutynowych e-maili — pochłaniają cenny czas zespołu. Projekt zaczął się więc od praktycznego pytania: **jak usunąć nieefektywne czynności i pomóc całemu zespołowi skupić się na ważniejszej pracy?**

Dzięki analizie rzeczywistych problemów i wąskich gardeł **SwiftDeck** rozwinął się z osobistego makra w praktyczny zestaw narzędzi klasy korporacyjnej do automatyzacji pracy biurowej, który pomaga ujednolicić sposób pracy i zwiększyć wydajność zespołu.

---

## 💻 Środowisko i licencja

- **Środowisko**: Windows 10 / 11; program działa w środowisku AutoHotkey v2 albo jako samodzielny, skompilowany plik
- **Licencja**: MIT ([LICENSE](LICENSE)). SwiftDeck jest projektem open source, który można swobodnie modyfikować i rozpowszechniać.

---

## 📚 Dokumentacja

Te dokumenty są w języku koreańskim.

- [Lista zmian](CHANGELOG.md)
- [Kopia zapasowa i przywracanie ustawień](docs/USER_DATA.md): jak używać [skryptu zarządzającego](scripts/Manage-UserData.ps1), który zapisuje cały folder `UserSetting` do pliku ZIP i przywraca go do nowego folderu
- [Mapa kodu](docs/CODE_MAP.md) i [przewodnik dodawania funkcji](docs/ADDING_FEATURES.md)
- [Procedura wydania](RELEASE_CHECKLIST.md): od zmiany wersji przez testy, kontrolę na GitHubie i podpisanie po publikację
- [Wspólne standardy sześciu aplikacji](docs/SUITE_STANDARDIZATION.md) i [wcześniejsze przeglądy](docs/history/)
