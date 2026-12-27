*Przeczytaj w innych językach: [English](README.md), [한국어](README.ko.md), [Polski](README.pl.md)*

# ⚡ SwiftDeck: Skróty klawiszowe, automatyzacja promptów i wsparcie raportowania

**[📘 Instrukcja na jednej stronie](#instrukcja-na-jednej-stronie)** · **[🎬 Pokaz (41 sekund)](#zobacz-jak-to-działa)** · **[⬇️ Pobierz instrukcję (PPT)](./docs/manual/SwiftDeck_Manual.pl.pptx?raw=true)**

<p align="center">
  <img src="./assets/swiftdeck_infographic.svg" width="950" alt="SwiftDeck - Architektura techniczna i wydajność automatyzacji">
</p>

> **Mapowanie skrótów · Często używane prompty i SQL · Wsparcie przygotowania raportów**

**SwiftDeck** to praktyczne narzędzie desktopowe ułatwiające codzienną pracę biurową i przygotowywanie raportów w zespołach operacyjnych.

W codziennych zadaniach pracownicy wielokrotnie przeszukują te same foldery sieciowe, wprowadzają cykliczne zapytania SQL oraz wklejają powtarzalne teksty. Program udostępnia te czynności pod skrótami klawiszowymi, umożliwiając błyskawiczne otwieranie folderów roboczych i wstawianie szablonów raportowych bez zbędnych kliknięć myszą. `F1` otwiera menu folderów, a `Shift + Win + Spacja` menu promptów.

## Instrukcja na jednej stronie

<p align="center">
  <a href="./docs/manual/SwiftDeck_Manual.pl.pptx?raw=true"><img src="./docs/manual/SwiftDeck_Manual.pl.png" width="926" alt="Instrukcja SwiftDeck na jednej stronie: menu folderów F1, zapisane prompty Win+Num 1, symbole v.v, zmiana klawiszy, trzy kroki na początek i pomoc w razie problemów"></a>
</p>

*Kliknij obraz, aby pobrać instrukcję PowerPoint z pokazem i pierwszą konfiguracją (3 slajdy, około 1,4 MB). Nagrania odtwarzają się w pokazie slajdów (F5). Inne języki:* [한국어](./docs/manual/SwiftDeck_Manual.ko.pptx?raw=true) · [English](./docs/manual/SwiftDeck_Manual.en.pptx?raw=true)

## Zobacz, jak to działa

<p align="center">
  <img src="./assets/swiftdeck-demo.pl.gif" width="926" alt="Demo SwiftDeck z polskimi napisami: otwieranie folderu z menu F1, wklejanie zapisanych promptów, wpisywanie symboli i zmienione klawisze">
</p>

*41 sekund, nagranie w Notatniku na przykładowych danych; czas oczekiwania wycięto. Zmiana klawiszy Caps Lock i F8 to przykład: żaden klawisz nie zmienia działania, dopóki tego nie ustawisz. Jak dodać własne foldery i prompty: [Pierwsza konfiguracja](#pierwsza-konfiguracja).*

## Główne funkcje

- **📂 Szybka nawigacja do folderów**: Otwieraj najczęściej używane foldery, ścieżki pobierania ERP, foldery dokumentacji miesięcznej i dyski sieciowe za pomocą menu skrótów. Obsługuje przeglądanie podfolderów do 2 poziomów z inteligentnym buforowaniem (cache).
- **⌨️ Automatyzacja tekstu, promptów i SQL**: Wprowadzaj długie bloki tekstu, zapytania SQL, prompty AI lub sekwencje klawiszy sterujących, takie jak `{Enter}`, `{Tab}`, `{Wait:500}`, `{Ctrl+S}`. `{Clipboard}`, `{Date}` i `{Time}` są zastępowane skopiowanym tekstem, dzisiejszą datą i bieżącą godziną.
- **📋 Podręczne menu promptów**: Naciśnij `Shift + Win + Spacja`, aby natychmiast wyświetlić wszystkie zarejestrowane szablony w menu podręcznym przy kursorze myszy — bez konieczności pamiętania numerów skrótów.
- **✏️ Skróty tekstowe (Hotstrings)**: Rozwijaj krótkie zdefiniowane skróty w pełne szablony e-mail, formułki raportowe, symbole lub standardowe komunikaty natychmiast po naciśnięciu spacji lub Enter.
- **🔀 Remapowanie klawiszy**: Przypisz rzadko używane klawisze (np. CapsLock) do praktycznych skrótów, kliknięć myszy lub określonych akcji w pracy.
- **📚 Katalogi ustawień**: Wyeksportuj swoje prompty i skróty tekstowe do jednego pliku `.swiftdeck`. Odbiorca może go przejrzeć i dodać tylko wybrane pozycje albo przełączyć się na cały zestaw.

---

## 🚀 Pobieranie i instalacja (Instalator One-Click)

**SwiftDeck** jest dystrybuowany jako standardowy instalator użytkownika Windows (**`App02_SwiftDeck_Setup_vX.Y.Z.exe`**), który **nie wymaga uprawnień administratora (UAC)** i instaluje się bez problemu na komputerach firmowych.

### 📥 Instrukcja instalacji

1. Przejdź do zakładki **[Releases](https://github.com/KwangBeomPark/02_SwiftDeck/releases)** na GitHubie.
2. Pobierz najnowszy instalator **`App02_SwiftDeck_Setup_vX.Y.Z.exe`** (oraz towarzyszące pliki manifestu JSON i sum kontrolnych SHA-256).
3. Uruchom pobrany plik. Aplikacja zainstaluje się automatycznie w `%LOCALAPPDATA%\Programs\SwiftDeck`.
4. Ustawienia użytkownika (folder `UserSetting`) są w pełni zachowywane podczas aktualizacji i ponownej instalacji.
5. Uruchom SwiftDeck z menu Start, skrótu na pulpicie lub zasobnika systemowego.

### 🛡️ Informacje o podpisie cyfrowym

Wydania SwiftDeck są opatrzone podpisem cyfrowym Authenticode (SHA-256 ze znacznikiem czasu RFC 3161):
- Wydawca: `Open Source Developer KWANG BEOM PARK`
- Urząd certyfikacji: `Certum Code Signing 2021 CA`

---

## Pierwsza konfiguracja

1. **Folder**: Otwórz folder w Eksploratorze plików, naciśnij `Ctrl + F1`, sprawdź nazwę i kliknij **OK**. Folder pojawi się w menu `F1`.
2. **Prompt**: Naciśnij `F1` → **App Settings** → karta **Prompts** → **New**, wpisz tytuł i tekst, a potem kliknij **Add Prompt**. Po nowej instalacji sloty 1–3 zawierają już przykładowe prompty, więc w polu **Slot** wybierz pusty slot 4; wtedy od razu wkleisz prompt skrótem `Win + Numpad 4`. Na nagraniu poniżej slot 1 jest pusty.

<p align="center">
  <img src="./assets/swiftdeck-setup.pl.gif" width="926" alt="32-sekundowa instrukcja z polskimi napisami: dodanie folderu skrótem Ctrl+F1 w Eksploratorze, a potem dodanie promptu w oknie ustawień i wklejenie go skrótem Win+Num 1">
</p>

---

## ⌨️ Domyślne skróty klawiszowe

| Skrót | Funkcja |
| :--- | :--- |
| `F1` | Otwórz menu ulubionych folderów |
| `Ctrl + F1` | Dodaj bieżący folder Eksploratora do ulubionych |
| `Shift + Win + Spacja` | Wyświetl podręczne menu promptów przy kursorze myszy |
| `Win + Numpad (0–9)` | Uruchom prompt z danego slotu. Kolejne naciśnięcia cyfry przy wciśniętym `Win` wybierają następny prompt w slocie; puszczenie `Win` uruchamia go, a `Esc` anuluje |
| `Ctrl + Win + Spacja` | Otwórz menu emoji i symboli |
| `Ctrl + Win + Esc` | Zamknij SwiftDeck |

---

## 📄 Licencja

Projekt jest objęty licencją MIT. Szczegóły w pliku [LICENSE](LICENSE).
