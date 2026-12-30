*다른 언어로 읽기: [English](README.md), [한국어](README.ko.md), [Polski](README.pl.md)*

# ⚡ SwiftDeck: 단축키 맵핑, 업무 프롬프트 및 리포트 작성 지원 도구

**[📘 사용법 한 장으로 보기](#한-장-사용법)** · **[🎬 41초 영상 보기](#사용-모습-보기)** · **[⬇️ 매뉴얼 PPT 받기](https://raw.githubusercontent.com/KwangBeomPark/02_SwiftDeck/main/docs/manual/SwiftDeck_Manual.ko.pptx)**

<p align="center">
  <img src="./assets/swiftdeck_infographic.svg" width="950" alt="SwiftDeck 아키텍처 및 핵심 성능 파이프라인 인포그래픽">
</p>

> **단축키 맵핑 · 자주 쓰는 프롬프트 & SQL 관리 · 리포트 작성 보조**

**SwiftDeck**은 팀원들이 일상적인 오퍼레이션과 리포팅 업무를 보다 수월하고 효율적으로 수행할 수 있도록 돕는 실무 지원 도구입니다.

반복되는 업무 환경에서 자주 찾는 공유 폴더 이동, 자주 사용하는 업무 프롬프트 및 SQL 쿼리 입력, 정형화된 리포트 작성 보조 문구 등을 단축키로 손쉽게 호출할 수 있도록 정리했습니다. 폴더 메뉴는 `F1`, 프롬프트 메뉴는 `Shift + Win + Space`로 엽니다. 복잡한 설치 없이 가볍게 실행되어 팀원들의 불필요한 마우스 이동과 반복 타이핑 부담을 덜어줍니다.

## 한 장 사용법

<p align="center">
  <a href="https://raw.githubusercontent.com/KwangBeomPark/02_SwiftDeck/main/docs/manual/SwiftDeck_Manual.ko.pptx"><img src="./docs/manual/SwiftDeck_Manual.ko.png" width="926" alt="SwiftDeck 한 장 사용법: F1 폴더 메뉴, Win+Num 1 저장한 문구, v.v 부호, 키 바꿔 쓰기, 처음 한 번만 할 일 세 가지와 막힐 때 볼 것"></a>
</p>

*그림을 누르면 사용 영상과 처음 등록하는 방법까지 담은 3장짜리 PowerPoint 파일(약 1.4MB)을 받습니다. 영상은 슬라이드 쇼(F5)에서 움직입니다. 다른 언어:* [English](https://raw.githubusercontent.com/KwangBeomPark/02_SwiftDeck/main/docs/manual/SwiftDeck_Manual.en.pptx) · [Polski](https://raw.githubusercontent.com/KwangBeomPark/02_SwiftDeck/main/docs/manual/SwiftDeck_Manual.pl.pptx)

## 사용 모습 보기

<p align="center">
  <img src="./assets/swiftdeck-demo.ko.gif" width="926" alt="자막이 있는 SwiftDeck 데모: F1 메뉴로 폴더 열기, 저장한 프롬프트 붙여넣기, 부호 입력, 키 리매핑">
</p>

*메모장에서 예시 자료로 녹화한 41초 영상이며, 기다리는 시간은 잘라냈습니다. Caps Lock과 F8 리매핑은 예시이고, 직접 설정하기 전에는 어떤 키도 바뀌지 않습니다. 내 폴더와 프롬프트를 넣는 방법은 [처음 등록하기](#처음-등록하기)에 있습니다.*

## 핵심 기능 요약

- **📂 폴더 원클릭 이동**: 자주 쓰는 폴더, ERP 다운로드 경로, 월별 증빙 폴더, 공유 네트워크 드라이브를 단축키 메뉴로 즉시 엽니다. 2단계 하위 폴더 탐색과 지능형 캐시를 지원합니다. 느리거나 연결이 끊긴 네트워크 드라이브가 있어도 메뉴는 바로 열립니다.
- **⌨️ 프롬프트 및 SQL 텍스트 자동화**: 긴 텍스트, SQL 쿼리, AI 프롬프트, `{Enter}` · `{Tab}` · `{Wait:500}` · `{Ctrl+S}` 같은 제어키 시퀀스를 실행합니다. `{Clipboard}` · `{Date}` · `{Time}`은 실행할 때 복사해 둔 텍스트, 오늘 날짜, 현재 시간으로 바뀝니다.
- **📋 프롬프트 팝업 메뉴**: `Shift + Win + Space`를 누르면 마우스 커서 위치에 등록된 모든 프롬프트가 팝업 메뉴로 표시됩니다. 슬롯 번호를 외우지 않아도 클릭 한 번으로 즉시 실행할 수 있고, 슬롯마다 이름을 붙일 수 있습니다.
- **✏️ 단축어 자동완성**: 짧은 지정어를 이메일 템플릿, 보고 문구, 특수기호, 표준 메시지로 즉시 확장합니다. Space 또는 Enter 입력 후 자동 치환되며, 다른 글자 바로 뒤에서도 바뀌게 정할 수 있습니다.
- **🔀 키 리매핑**: CapsLock처럼 거의 쓰지 않는 키를 실무용 단축키, 마우스 클릭, 반복 동작으로 변경합니다.
- **📚 설정 공유(카탈로그)**: 내 프롬프트와 단축어 묶음을 `.swiftdeck` 파일 하나로 내보냅니다. 받은 사람은 내용을 보고 필요한 항목만 골라 추가하거나 통째로 바꿀 수 있습니다.

---

## 🚀 다운로드 및 설치 방법 (원클릭 인스톨러)

**SwiftDeck**은 UAC 관리자 권한 승인 없이 일반 사내 PC에서도 즉시 설치할 수 있는 **표준 사용자 설치 프로그램(`App02_SwiftDeck_Setup_vX.Y.Z.exe`)**으로 단일 배포됩니다.

### 📥 원클릭 설치 가이드

1. GitHub 화면 우측의 **[Releases](https://github.com/KwangBeomPark/02_SwiftDeck/releases)** 탭으로 이동합니다.
2. 최신 릴리즈의 설치 파일 **`App02_SwiftDeck_Setup_vX.Y.Z.exe`**를 다운로드합니다.
3. 내려받은 설치 파일을 실행하면 관리자 권한 팝업 없이 `%LOCALAPPDATA%\Programs\SwiftDeck`에 즉시 자동 설치됩니다.
4. 구버전 바로가기와 자동 시작 등록은 자동으로 정리되며, 사용자 설정(`UserSetting` 폴더)은 업데이트 및 삭제 시에도 안전하게 보존됩니다.
5. 설치 완료 후 시작 메뉴, 바탕화면 바로가기 또는 시스템 트레이 아이콘을 통해 즉시 사용할 수 있습니다.

### 🛡️ Windows가 띄우는 경고

**v1.4.0부터 SwiftDeck 릴리즈에는 코드 서명이 들어갑니다.** 제작자 명의로 발급된 Certum 오픈소스 개발자 인증서로 SHA-256 서명하고 타임스탬프를 찍었습니다. 누가 배포했는지 Windows가 확인할 수 있고, 배포 이후 파일이 변조되지 않았음도 검증됩니다.

그래서 예상되는 반응이 달라집니다.

| 보호 기능 | 증상 |
| --- | --- |
| **Smart App Control** | **정상 실행됩니다.** 강제 모드가 켜진 PC에서 실측했습니다 — 같은 앱의 미서명 빌드는 차단됐지만, 서명된 v1.4.0은 그대로 실행됐습니다. |
| **SmartScreen** | 초기에는 "Windows의 PC 보호" 창이 뜰 수 있습니다. 인증서가 새것이고 SmartScreen 평판은 인증서 단위로 다운로드가 쌓이며 생깁니다. **추가 정보**를 누르고 게시자가 **Open Source Developer KWANG BEOM PARK**인지 확인한 뒤 **실행**을 누르세요. |
| **백신 · 사내 정책** | 자체 규칙으로 격리하거나 차단할 수 있습니다. 전산 담당자에게 허용을 요청하세요. |

**실행 전에 게시자를 확인하세요.** `.exe`를 우클릭 → **속성** → **디지털 서명**. 목록의 **서명자 이름**이 `Open Source Developer KWANG BEOM PARK`여야 합니다. 서명을 선택하고 **자세히** → **인증서 보기**를 누르면 **일반** 탭에 이렇게 나옵니다.

```text
받는 사람:  Open Source Developer KWANG BEOM PARK
발급자:     Certum Code Signing 2021 CA
```

**디지털 서명** 탭 자체가 없거나 이름이 다르면 여기서 배포한 파일이 아닙니다. 삭제하세요.

**그래도 차단된다면** 서명이 있다는 점이 해결의 열쇠입니다. 전산 담당자에게 **게시자 기준으로 SwiftDeck을 허용해 달라고 요청하세요.** 위 인증서로 누가 서명했는지 확인할 수 있으며, 서명 없는 파일로는 불가능한 방법입니다.

소스로 실행하는 방법도 많은 환경에서 통합니다. [AutoHotkey v2](https://www.autohotkey.com/)를 설치하고 `src/SwiftDeck.ahk`를 실행하면 됩니다. 다만 한계를 알고 쓰세요 — **AutoHotkey는 실행기를 서명 없이 배포합니다.** 널리 쓰이는 프로그램이라 Windows가 이미 신뢰하는 환경에서는 동작하지만, WDAC나 AppLocker로 게시자 허용 목록을 운영하는 곳에서는 통하지 않습니다. 그런 정책에서는 서명 없는 실행기야말로 차단 대상이고, 서명된 SwiftDeck 실행 파일을 허용해 달라고 요청하는 편이 맞습니다.

어느 쪽이든 차단을 피하려고 Smart App Control을 끄지는 마세요. 이 앱뿐 아니라 PC 전체의 보호가 꺼집니다. 최근 업데이트된 Windows 11에서는 Windows 보안에서 다시 켤 수 있지만, 그 전 버전에서는 PC를 초기화하거나 Windows를 다시 설치해야 합니다([Microsoft 안내](https://support.microsoft.com/en-us/windows/security/threat-malware-protection/smart-app-control-frequently-asked-questions)).

### 🔍 내려받은 파일 확인

서명과 SHA-256은 별도 검사입니다. 새 릴리즈에는 설치 파일 한 개와 SHA256SUMS.txt·build-manifest.json을 함께 게시합니다:

```powershell
Get-FileHash .\App02_SwiftDeck_Setup_v1.5.2.exe -Algorithm SHA256
```

출력된 해시가 `SHA256SUMS.txt`의 해당 파일 줄과 같아야 합니다. 다르면 파일을 지우고 다시 내려받으세요.

### 🔄 자동 업데이트

SwiftDeck은 시작할 때 하루에 한 번 새 버전을 확인합니다. 바로 확인하려면 트레이 메뉴의 **Check for Updates**를 누르세요.

업데이트 전에 `build-manifest.json`의 제품·버전·설치 파일명·크기·SHA-256을 검사하고, 타임스탬프가 있는 유효한 서명과 현재 앱과 같은 게시자 인증서를 확인한 뒤에만 설치 프로그램을 실행합니다. `UserSetting`의 설정은 그대로 남습니다.

아래 경우에는 [Releases](https://github.com/KwangBeomPark/02_SwiftDeck/releases)에서 설치 파일을 받아 직접 설치하세요.

- 1.4.1 이하 버전에서 처음 올라올 때
- 소스로 실행하거나, 앱이 쓰기 금지된 위치에 있을 때
- 게시자 인증서가 바뀌었거나, 사내 정책이 서명 검사를 막을 때

### 🛠️ 파워 유저 및 개발자용 커스텀 빌드

1. [AutoHotkey v2](https://www.autohotkey.com/)를 설치합니다.
2. 이 저장소를 Clone합니다.
3. `src/SwiftDeck.ahk` 소스 코드를 필요에 맞게 수정합니다.
4. `scripts/build.ps1`을 실행하면 컴파일·패키징·업데이트 매니페스트 작성이 한 번에 진행됩니다.

서명된 빌드를 만들려면 코드 서명 인증서를 개인 인증서 저장소에 등록한 뒤 지문을 넘깁니다.

```powershell
.\scripts\build.ps1 -CertificateThumbprint <thumbprint>
```

서명은 `build-manifest.json`에 SHA-256이 기록되기 **전에** 수행되므로, 서명된 빌드도
업데이터가 그대로 검증할 수 있습니다. 인증서를 넘기지 않으면 서명 없이 빌드됩니다.

이 저장소의 공식 릴리스를 만드는 순서는 [릴리스 절차](RELEASE_CHECKLIST.md)에 있습니다.

### 저장소 구조

```text
src/      앱 진입점과 AutoHotkey 라이브러리 소스
tests/    테스트 모음. scripts/build.ps1이 tests/*Tests.ahk를 모두 실행하고 하나라도 실패하면 빌드를 중단
scripts/  빌드, 패키징, 서명, 선택적 릴리즈 배포
installer/ 설치 프로그램 정의(Inno Setup)
docs/     개발·설정 백업 안내, docs/history/에 지난 검수 기록
assets/   공개 이미지, 아이콘, README 미디어
dist/     로컬 빌드 산출물, Git 제외
release/  서명한 App02 설치 파일 한 개, SHA256SUMS.txt와 build-manifest.json; Git 제외
```

배포용 바이너리는 저장소 본문에 커밋하지 않고 GitHub Releases에 업로드합니다.

---

## 💼 재무/FinOps 실무 활용 예시

- **월말 결산 폴더 접근**: `F1`을 눌러 월말 결산 폴더, ERP 다운로드 폴더, 증빙 파일, 공유 드라이브 메뉴를 한 번에 엽니다.
- **SQL / AI 프롬프트 실행**: 단축키를 누르거나 프롬프트 팝업 메뉴(`Shift + Win + Space`)를 열어 긴 SQL 쿼리나 자주 쓰는 AI 프롬프트를 자동 입력합니다.
- **표준 이메일 템플릿 입력**: `;t1` 같은 지정어를 등록해 두면, 입력하는 즉시 자금 일보, 예산 실적 조정 요청, 보고 문구로 자동 확장됩니다.
- **프롬프트 팝업 활용**: 슬롯별로 정리된 AI 프롬프트 라이브러리를 마우스 위치에서 팝업으로 탐색하고 실행합니다. 번호를 외울 필요가 없습니다.
- **입력 피로도 완화**: Excel, ERP, 복사/붙여넣기 업무에서 반복되는 키보드·마우스 작업을 줄여 손목 부담을 낮춥니다.
- **팀 업무 표준화**: 한 사람이 정리한 프롬프트와 단축어를 카탈로그 파일로 나누면, 팀원은 자기 설정을 유지한 채 필요한 항목만 더할 수 있습니다.

---

## 📖 사용자 매뉴얼

### 처음 등록하기

1. **폴더**: 탐색기에서 넣을 폴더를 열고 `Ctrl + F1`을 누른 뒤, 이름을 확인하고 **OK**를 누릅니다. 이제 `F1` 메뉴에 나옵니다.
2. **프롬프트**: `F1` → **App Settings** → **Prompts** 탭 → **New**를 누르고, 제목과 문구를 적은 뒤 **Add Prompt**를 누릅니다. 새로 설치하면 1~3번 슬롯에 예시 프롬프트가 들어 있으니 빈 4번 슬롯(**Slot**)을 고르세요. 그러면 `Win + Numpad 4`로 바로 붙여넣습니다. 아래 화면은 1번 슬롯이 비어 있을 때의 예입니다.

<p align="center">
  <img src="./assets/swiftdeck-setup.ko.gif" width="926" alt="자막이 있는 32초 안내: 탐색기에서 Ctrl+F1로 폴더를 추가하고, 설정 창에서 프롬프트를 추가해 Win+Num 1로 붙여넣기">
</p>

### 설정 탭별 기능

✔ **Folders**: 자주 찾는 폴더 경로 관리 및 단축 이동. 2단계 하위 폴더 탐색 지원. 네트워크 폴더는 처음에 `F1` 메뉴에서 그 폴더의 **Load subfolders (network)…** 를 누르면 하위 폴더가 나오고, 나중에 폴더가 바뀌면 **Refresh subfolders**를 누릅니다.  
✔ **Prompts**: 반복 텍스트 및 `{Wait:500}`(0.5초 대기) · `{Enter}` · `{Tab}` 같은 특수 제어키 매크로 수행. `{Ctrl+S}` · `{Alt+Tab}` 같은 단축키 조합도 실행 가능. `{Clipboard}` · `{Date}` · `{Time}`으로 그때그때 바뀌는 값 삽입.  
✔ **Hotstrings**: 단축 텍스트 지정어 등록 및 Space · Enter 입력 후 즉각적인 자동완성.  
✔ **Key Remap**: 물리적 키를 더 유용한 단축키 또는 마우스 클릭으로 매핑.  
✔ **📚 Catalog**: 설정 창 위쪽 버튼. 프롬프트와 단축어 묶음을 파일로 내보내고, 받은 파일에서 골라 추가.  
✔ **General**: 단축키, Windows 자동 시작, 설정 폴더, 저장된 설정 백업, 복원, 초기화를 한곳에서 관리.<br>
✔ **Folders**, **Prompts**, **Hotstrings**, **Key Remap**의 변경은 각 작업을 확인하는 즉시 저장·적용됩니다. **General**의 단축키만 여러 값을 함께 바꾸므로 **Save & Apply Hotkeys (Restarts)** 로 저장하며, SwiftDeck이 다시 시작되면서 적용됩니다. 미저장 General 변경이 있으면 닫기나 종료 시 **모두 저장**, **변경 버리기**, **계속 편집** 중에서 선택할 수 있습니다.

> **App Settings → Manual**에서 내장 안내서를 열 수 있습니다. 상단 단축키 요약은 현재 PC에 적용된 설정을 기준으로 자동 생성되며, 마지막으로 선택한 매뉴얼 언어를 다음에 다시 불러옵니다.

---

## ⌨️ 주요 단축키 및 컨트롤

| 단축키 | 기능 |
|--------|------|
| `F1` 기본값 | 어디서나 즐겨찾기 폴더 팝업 메뉴 열기 |
| `Win + Numpad (0~9)` 기본값 | 슬롯의 프롬프트 실행. `Win`을 누른 채 번호를 다시 누르면 같은 슬롯의 다음 프롬프트로 넘어가고, `Win`에서 손을 떼면 실행됩니다. `Esc`로 취소 |
| `Shift + Win + Space` | **프롬프트 팝업 메뉴**를 마우스 위치에서 열기 |
| `Ctrl + Win + Space` 기본값 | 이모지 및 특수기호 선택기 열기 |
| `Ctrl + F1` 기본값 | 현재 Explorer 창 폴더를 즐겨찾기에 추가. 즐겨찾기 단축키를 바꾸면 SwiftDeck이 충돌하지 않는 연관 단축키를 계산해 표시합니다. |
| 지정어 입력 후 `Space` 예: `_br` | 지정어를 등록된 문구(이 예는 `Best regards,`)로 확장. 긴 텍스트나 이메일 템플릿도 직접 등록 가능 |
| `Ctrl + Win + Esc` 기본값 | SwiftDeck 종료 |
| `시스템 트레이 메뉴` | 앱 설정 및 관리 메뉴 열기 |

---

## ⚙️ 설정 파일 및 팀 배포 방식

설정은 실행 파일(소스 실행이면 소스 진입점) 옆 `UserSetting` 폴더에 저장합니다. 일반 단축키는 `config.ini`, 즐겨찾기·프롬프트·단축어·키 리매핑은 각각의 INI 파일입니다. 예전 `%APPDATA%\SwiftDeck`이나 레지스트리에 있던 설정은 한 번 복사하며, 새 위치의 값이 우선하고 원본은 지우지 않습니다.

설정 파일 위치는 아래 메뉴에서 열 수 있습니다.

```text
시스템 트레이 메뉴 → Open Settings Folder
```

같은 기능은 **App Settings → General → Data, Startup & Recovery**에서도 사용할 수 있습니다.

- **Open Folder**: 로컬 설정 폴더를 엽니다.
- **Backup Saved**: 현재 디스크에 저장된 다섯 개 INI 파일을 백업합니다. 가져온 카탈로그는 들어가지 않습니다. General에 미저장 표시가 있다면 먼저 적용하세요.
- **Restore**: 현재 설정을 교체하기 전에 확인한 뒤 SwiftDeck을 다시 로드합니다.
- **Factory Reset**: 백업은 보존하고, 확인 후 활성 설정을 기본값으로 교체합니다.

**Restore로 부족할 때.** SwiftDeck은 시작할 때마다 `Backups\<파일>.bak`을 갱신합니다. 그래서 문제를 재시작 후에 알아차렸다면 그 사본에는 이미 문제가 반영돼 있습니다. 덮어쓰기 전의 `.bak`은 `Backups\<파일>.bak.YYYYMMDD`로 보관하며, 하루 1개씩 최대 5일치를 남깁니다. **Restore** 버튼은 확장자가 `.bak`인 파일만 사용하므로, 더 이전으로 돌아가려면 SwiftDeck을 종료한 뒤 설정 폴더에서 원하는 날짜 파일을 해당 `.ini` 위에 복사하고 다시 실행하세요.

### 팀원과 나누기

**프롬프트와 단축어는 카탈로그로 나눕니다.** 설정 창 위쪽 `📚 Catalog`에서 `📤 Export mine`으로 `.swiftdeck` 파일을 만들어 보내세요. 받은 사람은 `📥 Import`로 불러온 뒤 둘 중 하나를 고릅니다.

- `➕ Add checked to mine`: 체크한 항목만 내 설정에 추가합니다.
- `🔄 Switch to this catalog`: 내 프롬프트, 슬롯 이름, 단축어를 통째로 바꿉니다. 바꾸기 직전 설정은 카탈로그로 자동 저장되어 되돌릴 수 있습니다.

카탈로그에는 즐겨찾기 폴더, 키 리매핑, 일반 설정이 들어가지 않습니다. 폴더 경로까지 똑같이 맞추려면 해당 `.ini` 파일을 공유하세요. 받은 사람이 SwiftDeck을 종료하고 `UserSetting`에 넣으면 되지만, **그 파일에 있던 기존 설정은 덮어쓰입니다.**

---

## 🔐 보안 및 개인정보

- SwiftDeck은 Windows 로컬 환경에서 실행되며, 설정값은 사용자 PC에 저장되고 앱이 자동 동기화하지 않습니다.
- 프롬프트 편집 창에서 **Translate**를 누르면 내용 칸에 있는 글 전체가 Google 공개 번역 서비스로 전송됩니다. 누르기 전에는 번역을 위해 아무것도 보내지 않습니다.
- 번들된 지원 이미지가 없는 경우 Buy Me a Coffee 버튼, GitHub favicon 같은 공개 UI 자산을 다운로드할 수 있습니다.
- 새 버전이 있는지 하루에 한 번 GitHub에 확인하며, 업데이트를 선택하면 설치 파일을 GitHub에서 내려받습니다. 이때 설정이나 프롬프트 내용은 보내지 않습니다.
- 폴더 경로, 프롬프트, 단축어, 키 리매핑 설정은 로컬 `.ini` 파일에만 저장됩니다. 카탈로그도 내 PC의 `UserSetting\Catalog`에 저장되며, 직접 파일을 보내기 전에는 밖으로 나가지 않습니다.
- **폴더 경로는 열기 전에 검증합니다.** 대상이 실제로 존재하는 폴더인지 확인한 뒤 따옴표로 감싼 인자로 전달합니다. 명령 셸을 거치지 않으므로 폴더 이름에 `&` · `|` · `>` · `<`가 들어 있어도 명령을 이어붙일 수 없습니다. 같은 이유로 `Sales & Marketing` 같은 정상 폴더도 차단되지 않고 정상적으로 열립니다.
- **릴리즈는 v1.4.0부터 Certum 오픈소스 개발자 인증서로 코드 서명됩니다.** 릴리즈마다 `SHA256SUMS.txt`도 함께 올려 내려받은 파일을 확인할 수 있게 합니다. [Windows가 띄우는 경고](#%EF%B8%8F-windows가-띄우는-경고) 항목을 참고하세요.
- 비밀번호, API Key, 개인 인증정보, 고도의 기밀정보는 Prompt 또는 Hotstring 설정에 저장하지 않는 것을 권장합니다.
- 팀원에게 카탈로그나 `.ini` 파일을 공유하기 전에는 포함된 경로와 문구를 반드시 검토하세요.

---

## 👨‍💼 개발 배경

저는 **전문 개발자가 아니라, 팀의 반복 업무를 직접 줄이고 싶었던 재무 책임자**입니다.

복잡한 ERP 조회, 월말 결산 폴더 탐색, 반복 이메일 작성처럼 매일 반복되는 단순 업무가 팀의 시간을 소모하는 것을 보며, **어떻게 하면 팀 전체가 더 가치 있는 업무에 집중할 수 있을까**라는 실무적 고민에서 이 프로젝트를 시작했습니다.

실무진의 애로사항과 업무 병목 지점을 직접 분석하며 발전시킨 **SwiftDeck**은 개인용 매크로 스크립트에서 출발해, 반복 업무를 줄이고 팀 업무 방식을 표준화하는 엔터프라이즈급 실무형 오피스 자동화 도구로 확장되었습니다.

---

## 💻 환경 및 라이선스

- **지원 환경**: Windows 10 / 11, AutoHotkey v2 실행 환경 또는 컴파일된 단독 실행 파일
- **라이선스**: MIT License. SwiftDeck은 오픈소스이며 자유롭게 수정 및 배포할 수 있습니다.

---

## 📚 문서

- [변경 기록](CHANGELOG.md)
- [설정 백업·검증·복원](docs/USER_DATA.md): `UserSetting` 전체를 ZIP으로 백업하고 새 폴더에 복원하는 [관리 도구](scripts/Manage-UserData.ps1) 사용법
- [코드 지도](docs/CODE_MAP.md), [기능 추가·변경 가이드](docs/ADDING_FEATURES.md)
- [릴리스 절차](RELEASE_CHECKLIST.md): 버전 올리기부터 시험, GitHub 검사, 서명, 게시까지
- [6개 앱 공통 정비 기준](docs/SUITE_STANDARDIZATION.md), [지난 검수 기록](docs/history/)
