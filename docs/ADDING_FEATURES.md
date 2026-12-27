# SwiftDeck 기능 추가·변경 가이드

이 문서는 SwiftDeck에 새 기능, 설정 탭, 또는 설정 항목을 추가할 때 지켜야 하는 모듈 경계와 계약 체크리스트를 정리합니다.

## 1. 모듈 경계

- **진입점 (`src/SwiftDeck.ahk`)**: 전역 상태(`g_appVersion`, `g_targetFolder`, `g_registeredHotstrings`, `g_registeredKeyRemaps`), `#Include` 순서, 시작 초기화, 단축키/트레이 메뉴 등록을 담당합니다.
- **설정 영속 계층**:
  - `src/SettingsManager.ahk` + `src/AtomicSettings.ahk`: `config.ini` 경로 계산(`SettingsSetStoragePaths`), 섹션 분류(`GetSettingSection`), 레지스트리 1회 이관(`EnsureSettingsMigration`), 임시 파일 검증 및 `ReplaceFileW` 원자 교체(`SettingsWriteIniValues`).
  - `src/lib/Config.ahk` (배럴 `#Include`):
    - `ConfigFiles.ahk`: 5개 관리 대상 INI(`ConfigGetManagedFiles()`), 초기화·백업·복원·초기화·단축키 읽기/쓰기.
    - `ConfigStore.ahk`: 엄격한 스냅샷 읽기(`ConfigReadStrict`, `ConfigReadParsed`), 저장 전 지문 비교(`ConfigReadForSave`, `ConfigCheckUnchanged`), `GetConfigPath`, 공통 `IniText` 읽기 래퍼.
    - `ConfigFolders.ahk` / `ConfigPrompts.ahk` / `ConfigHotstrings.ahk` / `ConfigKeyRemaps.ahk`: 각 도메인 코덱 전용. 직접 `IniRead`/`IniWrite`/`IniDelete`/`FileRead`/`FileExist`를 호출하지 않고 반드시 `ConfigStore`와 `SettingsWriteIniValues`를 거칩니다.
    - `ConfigDefaults.ahk`: 초기 기본 데이터 템플릿.
- **런타임 vs UI 분리**:
  - 실행 엔진은 `*Runtime.ahk`(`HotstringRuntime.ahk`, `KeyRemapRuntime.ahk`, `PromptRuntime.ahk`) 및 `*Menu.ahk`(`FolderMenu.ahk`, `PromptMenu.ahk`, `EmojiPicker.ahk`)에 둡니다.
  - 대시보드 탭 UI는 `DashboardManager.ahk`가 호스팅하는 `*Manager.ahk`(`FolderManager.ahk`, `PromptManager.ahk`, `HotstringManager.ahk`, `KeyRemapManager.ahk`, `PreferencesManager.ahk`)에 둡니다.

## 2. 새 설정 항목 추가 규칙

1. **단순 앱 설정(`config.ini`)**:
   - `SettingsManager.ahk`의 `GetSettingSection(key)`에 섹션 분류를 추가하고 `TryReadLocalSetting` / `SafeWriteLocalSetting`으로 읽고 씁니다.
2. **새 관리 파일 또는 기존 4대 INI 확장**:
   - 파일명은 반드시 `src/lib/ConfigFiles.ahk`의 `ConfigGetManagedFiles()` 한 곳에만 선언합니다(`scripts/static-check.ps1`이 중복 선언을 차단함).
   - 목록형 저장은 `ConfigReadForSave` 지문 검사와 `ConfigCheckUnchanged`를 유지해 외부 수정 덮어쓰기를 방지합니다.
   - `ConfigGetFallbackAppSettings()` 또는 `ConfigDefaults.ahk`의 기본값·UTF-16/인코딩 계약을 깨뜨리지 않습니다.

## 3. 대시보드 탭·팝업 추가 규칙

- 모든 설정 탭은 `DashboardManager` 내부 탭(`x35 y110` 기준, 높이 `y490` 이내)으로 구현하며 단독 `Show()` 창을 만들지 않습니다.
- 탭 클래스는 `IsDirty()`를 구현하고, 편집 창이 열린 상태에서 디스크 재읽기로 행 번호가 밀리지 않도록 `isEditingPopup`을 유지합니다.
- 모달 팝업 소유권 잠금은 `Utils.ahk`의 `PopupLockOwner(ownerHwnd)` / `PopupUnlockOwner(ownerHwnd)`와 `try / catch` 정리 패턴을 사용해 예외 발생 시에도 부모 창이 비활성 상태로 남지 않게 합니다.

## 4. 테스트 및 검증 게이트

- 모든 테스트는 `tests\_TestEnv.ahk`의 `TestInitSettingsEnv(prefix)`를 통해 `A_Temp`와 테스트 전용 레지스트리 경로로 격리하고, `SetTimer(Run_, -200)`을 쓰는 경우 반드시 `TestInitSettingsEnv()` 뒤에 등록합니다.
- 테스트 끝에는 `TestsPassed(이름)`을 부릅니다. `TestInitSettingsEnv`가 만든 임시 폴더는 통과하면 여기서 지워지고, 실패하면 살펴볼 수 있게 남습니다. 폴더를 직접 정했다면 통과한 뒤 `TestFinishDirectory(폴더)`로 지웁니다.
- 변경 후 아래 검증을 모두 통과해야 합니다:
  1. `powershell -ExecutionPolicy Bypass -File scripts\normalize-eol.ps1`
  2. `powershell -ExecutionPolicy Bypass -File scripts\static-check.ps1` (PS AST, EOL, 계약 가드, `#Include` 도달성, AutoHotkey `/Validate`)
  3. `tests\*Tests.ahk` 전체 회귀 테스트 실행 및 종료 코드 `0` 확인
  4. `powershell -ExecutionPolicy Bypass -File scripts\build.ps1` 전체 빌드/테스트 게이트

## 5. 문서

- 사용자에게 보이는 동작을 바꿨으면 `CHANGELOG.md`와 함께 README 세 개(`README.md`, `README.ko.md`, `README.pl.md`), 앱 안 매뉴얼(`src/lib/Manual.ahk`, 14개 언어를 함께 고칩니다. 줄 수와 꼭 들어갈 이름이 다르면 `static-check.ps1`이 멈춥니다), 소개 그림(`assets/swiftdeck_infographic.svg`), 한국어·영어·폴란드어로 하나씩 있는 한 장 매뉴얼(`docs/manual/`)과 자막 GIF(`assets/swiftdeck-*.gif`)에 틀린 설명이 생기지 않았는지 봅니다. 기본 단축키는 `ConfigFiles.ahk`의 `ConfigGetFallbackAppSettings()`가 기준입니다.
- `src/lib/`에 파일을 더하거나 역할을 옮겼으면 [코드 지도](CODE_MAP.md)를 고칩니다.
