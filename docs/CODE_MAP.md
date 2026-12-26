# SwiftDeck 공개 코드 지도

이 문서는 공개 저장소에서 공유하는 구조·대표 흐름입니다. 개인 작업 환경을 담은 로컬 `AI_CODE_MAP.md`는 별도로 유지합니다.

| 역할 | 위치와 대표 흐름 |
|---|---|
| 시작·단축키 | `src/SwiftDeck.ahk`: 설정 이관 → 파일 초기화 → 메뉴·단축키 등록 |
| 설정 저장 | `src/SettingsManager.ahk`, `src/AtomicSettings.ahk`: 새 설정 우선 → 누락된 레지스트리 설정 1회 복사 → 임시 파일 검증·원자적 교체(프롬프트·Hotstring 저장은 `SettingsWriteIniValues`로 파일 전체를 한 번에 교체) |
| 설정·복구 | `src/lib/Config.ahk` (배럴 `#Include`), `ConfigFiles.ahk`, `ConfigDefaults.ahk`: 기존 Roaming INI 원본 보존·검증 복사, 다섯 INI 단일 출처(`ConfigGetManagedFiles()`), 저장·백업·복원·기본 템플릿 |
| 엄격한 설정 읽기 | `src/lib/IniText.ahk`(Windows와 같은 규칙의 INI 해석), `ConfigStore.ahk`의 `ConfigReadStrict`: 원문을 한 번 읽어 해석 → `ConfigReadParsed()` 스냅샷 경유 읽기 → 파일 잠김·없음은 `ConfigReadError`. 저장에 쓰는 읽기와 `*Runtime.ahk` 재등록이 사용하고, 설정 탭은 읽지 못하면 저장하지 않음 |
| 오래된 목록 저장 방지 | `ConfigStore.ahk`의 `ConfigReadForSave`(데이터 + 그 저장이 다시 쓰는 섹션의 지문), `ConfigCheckUnchanged` → `SettingsWriteIniValues`의 `verifyBase`가 복사본과 교체 직전 원본을 지문과 비교 → 다르거나 파일이 사라졌으면 `ConfigChangedError`로 거부, 탭은 다시 읽어 안내 |
| 도메인 코덱 | `ConfigFolders.ahk`, `ConfigPrompts.ahk`, `ConfigHotstrings.ahk`, `ConfigKeyRemaps.ahk`: 직접 INI/파일 I/O 없이 `ConfigStore`와 `SettingsWriteIniValues`만 사용 |
| 앱 설정 | `src/lib/PreferencesManager.ahk`, `DashboardManager.ahk`: General 변경 → Apply → 단일 `config.ini` 저장 (`DashboardManager` 탭 전용) |
| 즐겨찾기·프롬프트 | `FolderManager.ahk`, `PromptManager.ahk`, `PromptRuntime.ahk`, `PromptMenu.ahk`, `FolderMenu.ahk`: 메뉴·시퀀스 실행은 런타임, 탭 편집은 `*Manager.ahk` + `PopupLockOwner`/`PopupUnlockOwner` |
| 텍스트 확장·키 리매핑 | `HotstringManager.ahk`, `HotstringRuntime.ahk`, `KeyRemapManager.ahk`, `KeyRemapRuntime.ahk`: 편집 → INI 저장 → 런타임 재등록 |
| 설정 공유(카탈로그) | `src/lib/Catalog.ahk`(읽기·쓰기·검증·추가 계획, `ConfigReadParsed` 격리), `CatalogManager.ahk`(창): 설정 창 `📚 Catalog` → `.swiftdeck` 가져오기(검증 후 `UserSetting\Catalog\`에 복사) → 체크한 항목 추가 또는 통째 전환(전환 직전 현재 설정을 카탈로그로 자동 저장) / 내 설정 내보내기 |
| 자동 업데이트 | `src/lib/UpdateManager.ahk`: 릴리스 확인 → ReleaseJson으로 설치 장부 검증 → 해시·서명 게시자 확인(`scripts/Verify-UpdateInstaller.ps1`) → 설치 프로그램 실행 (구형 INI/worker 호환 경로 유지) |
| 빌드·배포 | `scripts/build.ps1`, `sign.ps1`, `ReleaseSafety.ps1`, `publish.ps1`; `installer/setup.iss`; [릴리스 절차](../RELEASE_CHECKLIST.md) |
| 붙여넣기·공용 | `src/lib/Clipboard.ahk`(붙여넣기와 원래 클립보드 복원), `Utils.ahk`(메뉴 문구·단축키 표시·창 위치·안내 툴팁), `Theme.ahk`(색) |
| 안내 창·기호 메뉴 | `EmojiPicker.ahk`(기호 메뉴), `Manual.ahk`(앱 안 매뉴얼), `AppInfo.ahk`(앱 정보) |
| 옛 설정 변환 | `Migration.ahk`: 시작할 때 옛 형식(프롬프트 조합키, Hotstring 구조, 파일 인코딩)을 지금 형식으로 바꿈 |
| 검증·가이드 | `tests/*Tests.ahk` (`_TestEnv.ahk` 공유 격리), `scripts/static-check.ps1`, `scripts/test_user_data_backup.ps1`; [기능 추가 가이드](ADDING_FEATURES.md) |

활성 설정은 실행 파일 또는 소스 진입점 옆 `UserSetting`입니다. 일반 단축키는 `config.ini`, 즐겨찾기·프롬프트·텍스트 확장·키 리매핑은 기존 이름의 네 INI에 저장합니다. 이전 `%APPDATA%/SwiftDeck`과 `AHK_FolderHotKey` 사본은 이동·삭제하지 않습니다. 업데이트 확인 캐시는 `%APPDATA%/SwiftDeck/UpdateState.ini`에 남으며 백업 필수 설정에 포함되지 않습니다.

설정 위치·전체 백업·새 폴더 복원은 [사용자 자료 안내](USER_DATA.md)와 [관리 도구](../scripts/Manage-UserData.ps1)를 참고하세요. UI의 **Backup Saved**는 디스크에 저장된 다섯 INI를 보관합니다. **Restore**는 기존 네 INI만 있는 구버전 백업도 읽으며, 일반 단축키를 새 config.ini에 반영합니다. UI 기능은 전체 UserSetting ZIP 백업과 범위가 다릅니다. `UserSetting\Catalog\`의 카탈로그는 UI 백업에는 들어가지 않고 전체 UserSetting ZIP 백업에는 들어갑니다.

배포 보호와 실제 설치 검수 경계는 [2단계 검수](history/STANDARDIZATION_PHASE2_REVIEW.md), 설정 통합 검수는 [3~5단계 검수](history/STANDARDIZATION_PHASE3_5_REVIEW.md)에 기록합니다. 1.4.2에서 설치 파일 하나로 배포하게 바꾼 과정은 [준비 검수](history/RELEASE_PREPARATION_20261009.md)에 있습니다. 앱 이름·설치 식별자·기본 단축키는 유지합니다.
