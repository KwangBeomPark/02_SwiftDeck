# SwiftDeck 릴리스 절차

어느 버전이든 이 순서로 합니다. `<버전>`은 이번 버전, `<지난 버전>`은 GitHub에 올라가 있는 최신 버전입니다. 1.4.2를 준비할 때의 상세 기록은 [당시 체크리스트](docs/history/RELEASE_CHECKLIST_20261009.md)에 있습니다.

## 1. 버전 올리기

- [ ] 버전 번호를 고칩니다: `src/SwiftDeck.ahk` 두 곳(`SetVersion`, `g_appVersion`), `installer/setup.iss`, `README.md`·`README.ko.md`의 해시 확인 명령.
- [ ] `CHANGELOG.md` 맨 위에 `## <버전> — <날짜>`를 쓰고, 지난 릴리스 뒤의 커밋이 빠지지 않았는지 대조합니다.
- [ ] 사용자에게 보이는 변경이 있으면 README 세 개, 앱 안 매뉴얼, 소개 그림의 설명도 맞는지 봅니다.

```powershell
git log --oneline v<지난 버전>..HEAD
```

버전 번호를 한 곳이라도 빠뜨리거나 문서 링크가 깨지면 2단계의 검사가 알려 줍니다. 변경 기록은 검사하지 않으니 직접 봅니다.

## 2. 시험하고 직접 써 보기

- [ ] 전체 시험과 빌드를 돌립니다. 하나라도 실패하면 빌드가 멈춥니다.

```powershell
.\scripts\build.ps1 -OutputDirectory build\unsigned-v<버전>
```

- [ ] 바뀐 기능을 소스로 실행해 직접 써 봅니다. 시험 통과가 실제 동작을 보장하지는 않습니다. 서명 없는 실행 파일은 Windows 보안 정책에 막힐 수 있으며, 정책을 끄거나 우회하지 않습니다.
- [ ] `publish.ps1`이나 `ReleaseSafety.ps1`을 바꿨다면 빌드에 들어 있지 않은 `tests/Test-PublishOrchestration.ps1`도 돌립니다. 모의 GitHub로만 시험하며 실제로 게시하지 않습니다.
- [ ] 저장 방식을 바꿨다면 먼저 실제 `UserSetting`을 [백업](docs/USER_DATA.md)합니다.
- [ ] 설치나 업데이트를 바꿨다면 [설치·업그레이드 검수](docs/INSTALL_UPGRADE_ACCEPTANCE.md)의 합격 조건을 확인합니다. 옛 업데이트 방식은 보관한 구버전 EXE와 빈 작업 폴더로 `tests/Test-UpdateWorker.ps1`, `tests/Test-UpdateRollback.ps1`을 돌립니다.

## 3. 커밋하고 GitHub 검사 보기

- [ ] `main`에 커밋하고 올립니다. 서명과 게시 스크립트는 커밋하지 않은 변경이 있으면 멈추고, 커밋이나 push를 대신 하지 않습니다.
- [ ] GitHub의 `Build and health check`가 그 커밋에서 통과했는지 봅니다. 서명한 뒤에 커밋이 하나라도 생기면 다시 서명해야 하므로, 서명 전에 확인합니다.

## 4. 서명하기

- [ ] SimplySign에 로그인합니다. 로그인과 PIN·OTP 입력은 인증서 주인이 직접 합니다.
- [ ] 2단계에서 만든 설치 파일의 사본 하나로 서명이 되는지 먼저 시험합니다. 몇 초면 끝나고, 로그인이 풀린 것을 빌드 전에 알 수 있습니다.
- [ ] 서명 빌드를 돌립니다. 시험, 앱 서명, 설치 파일 만들기, 설치 파일 서명, 검증까지 한 번에 하고 `release/`에 세 파일을 둡니다. 2단계의 서명 없는 파일은 쓰지 않습니다.

```powershell
.\scripts\sign.ps1 -SignToolPath '<signtool.exe 전체 경로>'
```

- [ ] `release/`의 설치 파일을 설치해 실행해 봅니다. 자동 시험은 설치를 확인하지 않습니다.

## 5. 게시하기

- [ ] 게시합니다. 비공개 초안에 올려 해시를 대조한 뒤 공개하고, 공개된 상태를 다시 확인합니다.

```powershell
.\scripts\publish.ps1 -OutputDirectory release
```

- [ ] 공개 주소의 파일이 서명한 파일과 같은지, 최신 릴리스와 태그가 이번 커밋을 가리키는지 확인합니다.

## 문제가 생기면

- **서명 실패:** 만들던 파일은 `build/release-stage-*`에 남습니다. 새 파일로 바꾸는 단계에서 멈췄다면 경고에 적힌 복원 상태를 보고 `release/`를 확인합니다.
- **초안까지만 올라감:** 같은 커밋과 같은 서명 파일로 `publish.ps1 -OutputDirectory release -Resume`을 돌리면 빠진 파일만 올리고 이어서 공개합니다.
- **게시한 뒤 문제 발견:** 올린 파일이나 태그를 바꾸지 않습니다. 버전을 올려 새로 냅니다.

## 지우지 않는 것

- `release/`와 `build/release-history/`: 서명된 현재·이전 설치 파일입니다. 다시 만들어도 같은 파일이 되지 않습니다.
- `UserSetting`과 `%APPDATA%\SwiftDeck`: 실제 설정과 옛 백업입니다.

시험은 통과하면 자기 폴더를 치웁니다. `build/`나 임시 폴더에 `settings-tests-*`, `backup-test-*`, `swiftdeck-*-tests-*`가 남아 있으면 실패하거나 중간에 멈춘 시험의 흔적입니다. 일부러 남기려면 AHK 시험에는 `--keep-fixtures`, PowerShell 시험에는 `-KeepFixtures`를 붙입니다.
