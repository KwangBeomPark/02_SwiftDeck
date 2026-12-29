# Changelog

## 1.5.2 — 2026-12-29

### 사내 PC 반응성과 창 사용성 개선

- `ℹ️ App Info` 창을 열 때 GitHub·후원 이미지를 먼저 다운로드하지 않고 즉시 열리도록 바꿨습니다. 사내 프록시나 오프라인 환경에서도 창이 멈추지 않고 로컬 버튼으로 바로 표시됩니다.
- `F1` 즐겨찾기 폴더 메뉴를 열 때 네트워크 드라이브(`Z:\`, `\\서버\공유`)나 연결이 끊긴 드라이브를 미리 탐색하지 않도록 분리했습니다. 로컬 폴더는 그대로 2단계 하위 메뉴가 즉시 열리고, 네트워크 폴더는 바로 열거나 필요할 때만 하위 폴더를 불러올 수 있습니다.
- `📘 Manual` 창 크기를 드래그해 자유롭게 조절할 수 있고, 720p 화면에서도 `Close` 버튼이 잘리지 않도록 초기 크기를 화면 작업 영역에 맞췄습니다.
- 설정 창, 카탈로그, 매뉴얼, App Info 및 편집 팝업에서 상시 "항상 위(`AlwaysOnTop`)" 고정을 없애, 다른 업무 창(Excel, Teams 등)으로 자유롭게 오갈 수 있습니다.
- Folders·Prompts·Hotstrings·Key Remap 4개 탭 아래에 시각이 함께 표시되는 인라인 상태 표시줄을 넣어, 툴팁이 사라진 뒤에도 최근 저장·활성화 경고 결과를 확인할 수 있습니다.
- 업데이트 확인과 프롬프트 번역 요청을 비차단 폴링 방식으로 바꿔, 사내 프록시 지연 중에도 창이 응답 없음으로 멈추지 않으며 번역 중 `Cancel`/`Esc`로 취소할 수 있습니다. 업데이트 중복 실행도 차단했습니다.

### 안전성·키보드·가독성 정비

- 카탈로그 추가·내보내기 목록에서 컬럼 머리글을 클릭해 정렬한 뒤 체크하면 엉뚱한 항목이 선택되던 버그를 고쳤습니다(`NoSortHdr` 적용).
- 즐겨찾기에서 찾을 수 없는 폴더 항목(`Folder unavailable`)을 클릭할 때 인수 개수 오류로 경고창 대신 오류창이 뜨던 문제를 고쳤습니다.
- 4개 편집 팝업과 그룹 관리·App Info·매뉴얼 창에 `Esc` 닫기, 직전 컨트롤로 포커스 복원, `Ctrl+Enter` 저장(반복 입력 차단 및 전역 단축키 우선 적용 포함), 대화상자 소유권(`+OwnDialogs`)을 통일했습니다.
- 저대비 강조색(`#007ACC` → `#4DA6FF`)과 8pt 미리보기·그룹 안내 문구를 9pt 고대비로 올렸습니다.
- General 탭 저장 버튼(`Save & Apply Hotkeys (Restarts)`)과 자동 시작 문구, Key Remap 그룹 라벨을 이해하기 쉽게 다듬고, 트레이·폴더·이모지 메뉴의 단축키 힌트를 탭 문자로 오른쪽 정렬했습니다.

### 앱 안 설명서

- 설정 창의 `📘 Manual` 설명서를 14개 언어 모두 같은 내용으로 맞추고, 빠져 있던 설명을 넣었습니다. 같은 번호를 또 눌러 다음 프롬프트로 넘기기, 손을 떼면 입력되고 `Esc`로 취소하기, `Shift+Win+Space` 목록, 예시가 든 1~3번 슬롯 대신 4번부터 쓰기, `{Clipboard}`·`{Date}`·`{Time}`, 숫자 키패드가 없을 때, `📚 Catalog`로 나누기입니다. `Ctrl+F1`을 누르면 별명을 먼저 확인한다는 점처럼 실제와 달랐던 문장과 번역 오류도 바로잡았습니다.
- 회사 정책으로 ActiveX가 막힌 PC에서 설명서가 연회색 바탕에 흰 글자로 나와 읽을 수 없던 문제를 고쳤습니다.
- App Info 창의 개발자 소개를 README와 같은 재무 관리자(finance manager)로 맞췄습니다.
- App Info 창에서 단축어의 `(Auto / Menu)` 개수가 `Key Remaps` 줄에 가려지던 문제를 고쳤습니다.

## 1.5.1 — 2026-12-25

### 마우스 버튼 한 번으로 프롬프트 실행

- Logi Options+ 같은 마우스 프로그램에서 버튼에 프롬프트 단축키(예: `Alt+Numpad4`)를 넣으면, 버튼을 한 번 누를 때 그 슬롯의 첫 번째 프롬프트가 실행됩니다. 예전에는 단축키는 작동해도 아무것도 실행되지 않았습니다. SwiftDeck이 손으로 누른 키만 인정해서, 프로그램이 대신 보낸 키로는 프롬프트가 골라지지 않았기 때문입니다.
- 버튼을 길게 누르고 있어도 첫 번째 프롬프트에 머물고, 버튼을 뗀 뒤에 붙여 넣습니다. 키보드로 여러 번 눌러 고르는 방식은 그대로입니다.
- 키보드로 아주 빠르게 눌렀다 떼면 가끔 실행되지 않던 것도 함께 고쳤습니다.
- 프롬프트를 고르는 동안 `Esc`를 짧게 눌러도 놓치지 않고 취소합니다.
- 수정키를 누른 채 다른 슬롯 번호를 이어서 누르면 나중 슬롯의 프롬프트가 두 번 붙던 문제와, 나중 슬롯이 비어 있을 때 처음 번호를 다시 누르면 오류가 나던 문제를 고쳤습니다. 이제 나중에 누른 슬롯만 한 번 실행됩니다.
- 손을 뗐는데도 Windows가 수정키를 계속 눌린 것으로 보는 상태가 몇 초 이어지면, 나중에 엉뚱한 창에 붙지 않도록 취소하고 알려 줍니다.

### 저장하는 순간 겹친 변경을 잃지 않게

- 설정을 저장하는 바로 그 순간에 동기화 프로그램 같은 다른 프로그램이 같은 파일을 바꾸면, 덮어쓴 파일을 지우지 않고 사본으로 남기고 위치를 알려 줍니다.
- 프롬프트 슬롯 이름을 바꿀 때와 카탈로그를 추가·전환할 때도, 읽은 뒤 바깥에서 바뀐 설정을 덮어쓰지 않습니다.
- 저장할 임시 파일을 다시 읽어 내용이 맞는지 대조한 뒤에만 바꿔 넣습니다. 옛 형식(ANSI)으로 된 설정 파일은 저장할 때 UTF-16으로 바꿉니다.
- 카탈로그를 가져올 때는 복사본을 먼저 검사하고, 통과한 그 복사본만 보관합니다. Hotstring이 5,000개나 999그룹을 넘으면 카탈로그로 저장하지 않고 알려 줍니다.

## 1.5.0 — 2026-11-23

### 설정 창이 열린 동안 바뀐 파일을 덮어쓰지 않게

- 설정 창은 한 번 만들어 두고 숨겼다 보이므로, 창이 열린 동안 바깥에서 설정 파일이 바뀌면(App Info의 파일 열기로 메모장에서 고침, 동기화 프로그램이 다른 PC의 변경을 가져옴) 예전에는 탭의 다음 저장이 그 변경을 오래된 목록으로 덮어썼습니다.
- 이제 저장 직전에 그 저장이 다시 쓰는 부분(프롬프트 슬롯, 즐겨찾기 목록, Hotstring 그룹, 키 리매핑 목록)이 탭이 읽었을 때와 같은지 확인합니다. 다르면 저장하지 않고 목록을 새로 읽어 보여 주며 다시 해 달라고 안내합니다. 파일이 그사이 사라졌어도 새로 만들지 않습니다.
- 슬롯 이름, 매뉴얼 언어처럼 그 저장이 건드리지 않는 부분만 바뀐 경우는 막지 않습니다.
- 편집 창(즐겨찾기·Hotstring·키 리매핑)은 이 이유로 거부되면 닫힙니다. 목록이 바뀌어 편집하던 줄이 다른 항목을 가리킬 수 있기 때문입니다. 프롬프트 편집 창은 저장 직전 최신 목록에 합치는 방식을 그대로 씁니다.

### 설정 파일을 읽지 못했을 때 지워지지 않게

- 다른 프로그램(동기화·백업·백신)이 설정 파일을 잠깐 잡고 있거나, 파일이 교체되는 순간이거나, 한 슬롯이 Windows가 읽을 수 있는 크기를 넘으면, 예전에는 아무 경고 없이 "빈 목록"으로 읽혔습니다. 그 상태로 무엇이든 저장하면 나머지 항목이 지워졌습니다.
- 이제 저장과 관련된 읽기는 파일 원문을 한 번에 읽어 Windows와 같은 규칙으로 해석하고, 읽지 못하면 그렇다고 알립니다. 해석 결과는 시험으로 Windows의 읽기와 하나하나 대조합니다.
- 설정 창을 열 때 파일을 읽지 못하면 한 번 안내하고, 그 탭은 마지막으로 읽은 목록을 보여 주되 저장하지 않습니다. 저장을 시도하면 변경을 되돌리고 안내합니다. 설정 창을 닫았다 다시 열면 정상으로 돌아옵니다.
- Hotstring과 키 리매핑은 파일을 먼저 읽고, 성공했을 때만 실행 중인 등록을 바꿉니다. 읽지 못하면 쓰던 것이 그대로 동작합니다.
- 카탈로그 추가·전환·내보내기·자동 저장과 시작 시 Hotstring 형식 변환도 같은 읽기를 씁니다. 너무 큰 슬롯은 통째로 읽히고, 저장할 때 크기 제한으로 거절되므로 조용히 비워지지 않습니다.

### 설정 카탈로그 (팀원과 프롬프트·Hotstring 공유)

- 설정 창 위쪽 `📚 Catalog` 버튼으로 카탈로그 창을 엽니다. 카탈로그는 누군가 내보낸 프롬프트와 Hotstring 묶음(`.swiftdeck` 파일 하나)입니다. 즐겨찾기 폴더 경로·키 리매핑·일반 설정은 들어가지 않습니다.
- `📥 Import`로 받은 파일을 고르면 `UserSetting\Catalog\`에 복사되고 목록에 나타납니다. 카탈로그를 고르면 담긴 프롬프트와 Hotstring이 모두 보이며, `{Enter}`처럼 키를 보내는 프롬프트에는 `⚠ sends keys`가 붙습니다.
- `➕ Add checked to mine`: 체크한 항목만 내 설정에 추가합니다. 프롬프트는 원래 슬롯이나 고른 슬롯의 끝에 붙고, Hotstring은 같은 이름의 그룹에 들어갑니다. 내가 이미 쓰는 트리거는 건너뛰고 내 것을 유지합니다.
- `🔄 Switch to this catalog`: 내 프롬프트·슬롯 이름·Hotstring 전체를 카탈로그 것으로 바꿉니다. 바꾸기 직전 지금 설정을 `My settings 날짜` 카탈로그로 자동 저장하므로 언제든 되돌릴 수 있습니다.
- `📤 Export mine`: 공유할 슬롯과 그룹을 체크해 파일로 저장합니다. 올리기 전에 프롬프트에 이름이나 회사 정보가 없는지 확인하세요. `🗑 Delete`는 카탈로그를 휴지통으로 옮깁니다.

### 중간점과 단어에 붙여 쓰는 Hotstring

- 중간점 `·`을 `m.m`으로 입력할 수 있습니다. 단어 바로 뒤에서도 바뀌고 Space는 남지 않아, `서울m.m` + Space → `서울·`이 되고 이어서 `부산`을 치면 `서울·부산`입니다. 앞을 띄우면 `A m.m` + Space → `A ·`입니다.
- Hotstring 편집 창에 `Also expand right after other letters (in-word)` 체크박스를 추가했습니다. 켠 항목은 다른 글자 바로 뒤에서도 바뀌고, 입력을 끝낸 글자(Space·Enter·Tab·구두점)를 지웁니다. 목록에는 `(in-word)`로 표시됩니다. 트리거 뒤에 그런 글자가 와야 바뀌므로 `team.mp4` 같은 파일 이름 중간에서는 바뀌지 않습니다.
- 이 설정은 `ItemNNNMode=InWord`로 저장되고, 켜지 않은 항목은 파일 내용이 그대로입니다. 이전 버전에서 열면 일반 항목처럼 동작하고, 이전 버전에서 저장하면 이 설정이 지워집니다.
- `m.m`은 새 설치·Hotstrings 초기화 때만 기본값에 들어갑니다. 이미 쓰던 설정에는 Hotstrings → Marks_Checks에서 `m.m` → `·`을 추가하고 체크박스를 켜면 됩니다.

### 저장 안정성

- 프롬프트와 Hotstring 저장이 파일을 한 번에 바꿉니다. 이전에는 섹션마다 따로 써서(프롬프트는 11번, Hotstring은 기존 섹션을 지운 뒤 다시 쓰기), 동기화 프로그램이나 백신이 파일을 잡고 있으면 일부만 바뀐 파일이 남을 수 있었습니다. 이제 저장이 실패하면 파일이 그대로입니다.
- 이전의 "복구 사본으로 되돌리기"를 없앴습니다. 되돌리기 실패를 그냥 넘긴 채 사본을 지워 정상 사본이 사라질 수 있었고, 저장 도중 동기화로 들어온 더 새로운 설정을 옛 사본으로 덮어쓸 수도 있었습니다.
- 모든 설정 저장은 파일을 바꾸는 동안 기존 파일을 백업 이름으로 보관합니다. Windows가 교체를 끝내지 못해 기존 파일이 제자리에 없으면 다시 옮겨 놓고, 그것도 안 되면 오류 창에 보관 위치를 알려 줍니다.
- 설정 파일을 처음 만드는 도중(첫 실행의 기본값 생성 포함)에 같은 파일이 생기면(예: 동기화 복원) 덮어쓰지 않고 그 파일을 그대로 둡니다.
- Hotstring 저장이 지울 섹션 목록을 원본 대신 저장용 임시 사본에서 읽습니다. 원본을 읽는 순간 잠겨 있으면 목록이 비어, 지운 그룹이 남을 수 있었습니다.

### 안정성 및 표시 보강

- `{Enter}`, `{Tab}`, `{Wait:...}` 등 특수키가 포함된 프롬프트를 실행한 뒤에도 원래 클립보드 내용이 복원됩니다(단, 프롬프트 자체에 `{Ctrl+c}` 또는 `{Ctrl+x}`가 포함된 경우 새 복사 내용을 덮어쓰지 않습니다).
- `App Information` 창이 175% 이상 고배율 화면에서도 하단 `Close` 버튼이 잘리지 않도록 DPI 맞춤 옵션을 적용했습니다.
- 설정 창을 닫았다가 다시 열 때 `General` 탭의 설정·단축키 미리보기와 `Folders`·`Prompts` 탭의 단축키 안내 문구가 최신 설정을 반영합니다(미저장 변경이 있는 `General` 편집 내용은 유지).
- 즐겨찾기 폴더를 추가·수정·삭제·순서 변경한 직후 폴더 메뉴 캐시를 비워, 별칭이나 경로 변경이 `F1` 메뉴에 즉시 반영됩니다.
- 프롬프트를 붙여넣은 직후(원래 클립보드로 돌아가기 전) 다른 프롬프트를 실행해도 `{Clipboard}`에는 직전 프롬프트가 아니라 사용자가 복사한 내용이 들어갑니다. `{Wait:...}`가 있는 프롬프트가 도는 동안 새로 복사한 내용은 실행이 끝난 뒤에도 클립보드에 남습니다.
- 프롬프트 추가/수정 창을 연 동안 설정 파일이 바뀌어도(다른 PC에서 동기화, 메모장으로 직접 수정 등) 저장할 때 다른 슬롯의 변경을 덮어쓰지 않습니다. 편집 중이던 프롬프트 자체가 바뀌었으면 저장하지 않고 다시 열도록 안내합니다.
- `{Wait:...}`, `{Enter}` 같은 태그가 있는 프롬프트가 실행되는 동안 다른 프롬프트를 실행하면, 두 프롬프트의 글자와 키가 섞이지 않도록 실행하지 않고 `⏳ A prompt is still running` 안내만 표시합니다. 끝난 뒤 다시 실행하면 됩니다.

### 사용자 편의 및 UX 개선

- 프롬프트 팝업 메뉴(`Shift+Win+Space`) 하단에 `⚙️ Manage Prompts...`, 이모지·기호 메뉴(`Ctrl+Win+Space`) 하단에 `⚙️ Manage Hotstrings...` 바로가기를 추가해 해당 설정 탭으로 바로 이동할 수 있습니다.
- `Win + Num`으로 빠른 프롬프트를 순환하는 중 `Esc` 키를 누르면 `Nothing`까지 이동하지 않고 즉시 취소됩니다.
- 프롬프트 본문과 `Insert Key ▼ → Dynamic Text` 메뉴에 `{Clipboard}`, `{Date}`(`yyyy-MM-dd`), `{Time}`(`HH:mm`) 동적 태그를 추가해 복사해 둔 텍스트나 현재 날짜·시간을 한 번에 삽입할 수 있습니다.
- `Hotstrings` 탭의 그룹 선택 드롭다운에 항목 개수를 함께 표시합니다(예: `Arrows (7)`).
- 프롬프트 추가/수정 팝업에서 `Slot:`을 선택해 다른 번호 패드 슬롯으로 바로 이동하거나 저장할 수 있습니다.

## 1.4.3 — 2026-10-30

### 설정 창 크기 및 UX

- 설정 창(App Settings)의 설계 높이를 665px에서 550px로 줄였습니다. 기존 크기는 1080p 화면 150% 배율에서 작업 영역(1008px) 중 998px를 차지해 화면을 꽉 채웠고, 크기 조절 테두리가 없어 줄일 수도 없었습니다. 이제 같은 환경에서 약 825px이며, 175% 배율에서도 DPI 축소 없이 화면 안에 들어갑니다.
- 모든 탭이 같은 높이를 공유하도록 목록·미리보기 높이를 조정해 탭 하단의 빈 공간을 없앴고, General 탭의 중복 설명 줄(`Modifiers & ...`)을 제거했습니다.
- 모든 탭의 왼쪽 여백과 오른쪽 버튼 열 위치를 통일해 탭을 전환해도 레이아웃이 좌우로 흔들리지 않습니다.
- Folders 탭 안내 문구가 기본값(`F1`) 대신 실제로 설정된 즐겨찾기 단축키를 표시합니다.
- `Esc` 키로 설정 창을 닫을 수 있습니다. 닫기 버튼과 같은 미저장 변경 확인을 거칩니다.

### 창 위치 및 실수 방지

- 창을 마우스가 있는 화면 가운데에 놓을 때, 배율 적용 전 크기로 계산하던 버그를 고쳤습니다. 150% 배율에서는 실제 창이 1.5배 커서 아래쪽이 화면 밖으로 밀렸습니다(1080p 기준 이전 665px 창은 약 161px, 550px 창도 약 46px). 이제 실제 픽셀 크기로 계산하며, 같은 함수를 쓰는 App Info·편집 팝업 등 모든 창에 적용됩니다.
- 트레이 메뉴의 `Reload App`도 `Exit App`처럼 General 탭의 미저장 변경을 먼저 확인합니다.
- 백업 복원(Restore) 확인창의 기본 버튼을 `No`로 바꿔, Enter 한 번에 현재 설정이 덮어써지지 않습니다.
- 프롬프트 편집 창의 `Insert Key`가 태그를 본문 끝이 아니라 커서 위치에 넣습니다. 본문을 클릭하지 않았거나 번역 직후라면 기존처럼 끝에 붙고, 선택된 글자를 지우지 않으며, `Ctrl+Z`로 되돌릴 수 있습니다.

### 목록 화면과 저장 결과 안내

- Hotstrings·Key Remap에서 저장은 됐지만 일부 항목을 실제로 켜지 못했을 때, 더 이상 "✅ saved and applied"라고 표시하지 않습니다. 어떤 항목이 켜지지 않았는지 경고로 알려줍니다. Key Remap은 이전에는 실패를 아무 표시 없이 넘겼습니다.
- 빈 목록에는 흰 상자 대신 "No key mappings yet. Click ➕ New." 같은 안내가 회색으로 표시됩니다.
- 목록에서 항목을 고르기 전에는 Edit·Delete·Up·Down 버튼이 비활성화됩니다.
- 목록에 포커스가 있을 때 `Delete` 키로 삭제(확인창 거침), `Enter` 키로 수정 창을 엽니다.

### Hotstring 기본값과 기호 메뉴 정리

- 새 설치·초기화 시 기본 기호 트리거를 처음 정했던 `+-` `!=` `>=` `<=` `>>` `<<`로 되돌렸습니다(1.4.0에서 바뀌었던 `_pm` `_ne` `_ge` `_le` `_ar` `_al` 제거). 이 트리거들은 SQL·엑셀 수식에서 입력 뒤 Space를 치면 기호로 바뀌니, 필요하면 Hotstrings 탭에서 조정하세요.
- 원문자 숫자 ①~⑩을 추가했습니다. `1..` ~ `10..`을 입력하고 Space/Enter를 치면 바뀝니다. `1..10`이나 `x1..`처럼 다른 글자에 붙어 있으면 바뀌지 않습니다.
- 기본 Hotstring 그룹을 기호 메뉴와 같은 분류로 재편성했습니다: Arrows, Math, Marks_Checks(기존 Bullets_Indicators), Numbers, Currency, For_Email. 트리거·기호 중복은 없습니다.
- Emoji & Symbols 메뉴(`Ctrl+Win+Space`)에서 내장 기호 세트와 Hotstring 그룹이 따로 나열돼 "Arrows"·"Math"가 두 번, → ± ≠ ★ ✓ $ € 등이 두 곳에 나오던 중복을 없앴습니다. 이제 분류마다 한 번씩, 트리거가 있는 기호는 `→   Right  [>>]`처럼 트리거와 함께 먼저 나오고 나머지 내장 기호가 이어집니다. "Marks & Bullets"와 "Checks"는 "Marks & Checks"로 합쳤고, 직접 만든 그룹은 기존처럼 아래에 따로 나옵니다.
- 이미 쓰던 설정 파일은 바뀌지 않습니다. 기호 메뉴는 기존 그룹 이름(Bullets_Indicators 포함)도 같은 분류로 합쳐 보여주고 ①~⑩도 메뉴에서 고를 수 있지만, `1..` 트리거는 Hotstrings 탭에서 추가하거나 Reset해야 생깁니다.

### 프롬프트 슬롯 이름

- 프롬프트 슬롯에 이름을 붙일 수 있습니다. Prompts 탭에서 슬롯을 고른 뒤 `🏷️ Name Slot`을 누르면 됩니다(최대 20자, 비우면 이름 삭제).
- 이름은 설정 드롭다운(`Numpad 1 · Outlook`), 프롬프트 메뉴 `Shift+Win+Space`(`⌨️ Win+Num1  ·  Outlook`), 단축키 연타 툴팁(`Win+Numpad1 · Outlook (2/4)`)과 빈 슬롯 안내에 함께 표시됩니다. 단축키 표시는 그대로입니다.
- 새 설치·Prompts 초기화 시 기본 이름은 1 Outlook, 2 Edge, 3 AI Writing입니다. 이미 쓰던 설정 파일에는 이름이 자동으로 들어가지 않으며, 이름은 별도 `[SlotNames]` 섹션에 저장돼 이전 버전에서도 그대로 열립니다.

## 1.4.1 — 2026-10-06

### PL Suite 표준화 및 배포 파이프라인 정비 (Packaging & Architecture Modernization)

- **PL Suite 표준 디렉터리 구조 일치**: `01_ClipOCR-Pro`와 동일한 `docs/`(표준 릴리즈 문서), `tools/`(로컬 도구/테스트 인증서 격리 보관소), `.github/workflows/`(CI 자동 빌드) 체계를 적용했습니다.
- **결정적 빌드 및 줄바꿈 보장**: `.gitattributes`를 도입하여 모든 체크아웃에서 LF 줄바꿈을 강제하고 이미지/바이너리 자산을 명시하여 CI와 로컬 빌드 간 해시 일치를 보장합니다.
- **인스톨러 동적 매크로 주입**: Inno Setup 스크립트(`installer/setup.iss`)에 `#ifndef MyAppExeSource`를 적용하여 빌드 환경에 따라 실행 파일 소스를 유연하게 주입할 수 있도록 개선했습니다.
- **빌드 및 배포 파이프라인 분리**: `scripts/build.ps1`의 아티팩트 중복 생성을 제거하고, GitHub Release 배포 자동화를 전용 스크립트인 `scripts/publish.ps1`로 분리했습니다.
- **공식 릴리즈 아티팩트 단일화**: 임시 워킹 디렉터리(`dist/`)와 배포 디렉터리(`release/`) 간의 중복을 해소하고 최신 4종 세트(인스톨러 2종, 포터블 실행/압축 2종, 체크섬, 매니페스트)로 일원화했습니다.

## 1.4.0 — 2026-09-09

### Release summary (English)

A hardening release, plus the first code-signed build. Most of it fixes things that failed quietly — settings that vanished with no error, and states the app could not be closed from. The detailed notes below are in Korean; this is what changed.

**Settings that were being lost.** Several kinds of ordinary input were discarded without any error message, and in each case the loss became permanent on the next save:

- A favourite or prompt named starting with `[` or `;` deleted the entries after it, because Windows reads those as settings-file syntax. Measured: naming the second of four favourites `[Draft] Reply` silently dropped three of them.
- A hotstring replacement wrapped in quotes — `"As discussed"`, `'확인'` — came back without them, because Windows strips a surrounding quote pair when reading a settings value. A replacement of `''` lost the entry entirely.
- A hotstring replacement longer than about 32,000 stored characters made the entry vanish outright rather than being truncated.
- A prompt slot larger than Windows can read back returned empty, discarding every prompt in it.
- Deleting one line from the hotstring settings file — the `SchemaVersion` marker — made the app discard every registered hotstring on the next start, silently. Measured: 37 shipped entries down to 0, with no error and no warning, and the startup backup then copied the emptied file over the only recovery point. The migration now refuses to rewrite anything it could not read, and the backup runs before it rather than after.
- A single corrupted `.bak` used to be the only backup, so one restart after a problem overwrote the copy that could have fixed it. Releases now keep five dated generations.

**Errors that reached the user raw.** `Ctrl+F1` in Explorer raised a COM error; an unhandled error showed an AutoHotkey dialog with source paths in it; a failure while loading settings could leave the app running with no tray icon, so it could not even be closed. Startup now degrades a feature at a time and always installs the tray icon.

**Things that did not display or open correctly.** Folders with `&` in the name showed as `RD` instead of `R&D` and were refused outright by a shell-injection check that could never have applied. Two favourites with the same name collapsed into one. Settings and manual windows were cut off below the screen edge at high display scaling, putting Factory Reset and Backup permanently out of reach.

**Additions.** A built-in symbol set for the Emoji menu (arrows, currency, maths, marks, checks, brackets), editable Emoji and Exit hotkeys in the General tab, and version-stamped release assets (`SwiftDeck.v1.4.0.exe`).

**Verifying this release.** From this version the executables are code-signed with a Certum open-source developer certificate, SHA-256 and timestamped, so Windows names the publisher and can tell that the file has not been altered since it was built. Measured on a machine with Smart App Control in enforcing mode: the signed build runs, where the unsigned build of the same app had been blocked outright. SmartScreen may still prompt on early downloads, since reputation is earned per certificate. Every release also publishes `SHA256SUMS.txt` with a digest for each downloadable binary — see [What Windows Will Say](README.md#%EF%B8%8F-what-windows-will-say).


### Add Current Folder 오류 수정

- Explorer에서 `Ctrl+F1`을 눌렀을 때 `Shell.Application` 조회가 실패하면 오류 창이 뜨던 문제를 수정했습니다.
- 단축키 조건식은 이제 활성 창 클래스만 확인합니다. 키보드 훅이 대기하는 동안 explorer.exe로 프로세스 간 COM 호출을 하지 않습니다.
- 폴더 경로 조회는 단축키 동작 안에서 수행합니다. `내 PC`처럼 경로가 없는 창에서는 모달 창 대신 잠깐 뜨는 툴팁으로 알려, Explorer로 가야 할 단축키를 가로채지 않습니다.
- 바탕화면에서도 `Ctrl+F1`이 동작합니다. 바탕화면은 `Shell.Application` 목록에 없어 이전에는 항상 비활성이었습니다.
- `내 PC`, 제어판처럼 실제 폴더가 아닌 창에서 CLSID 경로가 즐겨찾기에 등록되던 문제를 막았습니다.
- App Settings를 한 번 연 뒤 닫으면 `Add Folder` 입력창이 숨겨진 창에 종속되어 뒤에 가려지던 문제를 수정했습니다.
- 즐겨찾기 메뉴를 열 때마다 수행하던 COM 조회를 제거해 메인 단축키 반응 속도를 개선했습니다.

### 메뉴 표시 깨짐 수정

- 이름에 `&`가 들어간 폴더가 메뉴에서 잘못 표시되던 문제를 수정했습니다. Win32 메뉴는 `&`를 단축키 접두사로 해석하므로 `R&D`가 `RD`(D에 밑줄)로 보였습니다.
- 즐겨찾기 별칭, 디스크 폴더명, 프롬프트 제목, Hotstring 문구 등 사용자·디스크에서 오는 모든 메뉴 라벨에 공통 정규화(`SafeMenuLabel`)를 적용했습니다. 줄바꿈·탭도 함께 정리합니다.
- **이름이 같은 항목이 메뉴에서 사라지던 문제를 수정했습니다.** Win32 메뉴는 같은 이름을 추가하면 새 항목을 만들지 않고 기존 항목을 덮어쓰므로, 별칭이 겹치는 즐겨찾기 중 하나가 조용히 없어졌습니다. 이제 `이름 (2)`처럼 구분해 표시합니다.
- Emoji 메뉴 그룹 번호의 키캡 이모지(`1️⃣`)를 일반 번호로 바꿨습니다. Win32 메뉴에서 두부(□)로 표시될 위험이 가장 큰 형태였습니다.
- 긴 라벨을 줄일 때 이모지가 반으로 잘려 깨진 글자로 보이던 문제를 막았습니다. 이모지는 UTF-16 두 칸을 차지합니다.

### 에러 방지

- **`&`가 들어간 폴더가 아예 열리지 않던 문제를 수정했습니다.** `Sales & Marketing` 같은 정상 폴더가 "보안 경고"와 함께 차단됐습니다. `Run()`은 셸을 거치지 않아 `&`로 명령을 이어붙일 수 없으므로, 문자 차단 대신 경로 검증 방식으로 바꿨습니다.
- 폴더 열기 명령을 한 곳(`BuildQuotedCommand`)에서 만들도록 정리했습니다. 각 호출부가 따옴표를 직접 붙이던 코드를 없앴습니다.
- 처리되지 않은 오류에 전역 안전망(`OnError`)을 추가했습니다. 소스 경로가 그대로 노출되던 원시 오류창 대신 안내 메시지를 표시하고, 상세 내용은 `%AppData%\SwiftDeck\SwiftDeck-error.log`에 기록합니다.
- **시작 중 한 기능이 실패해도 트레이 아이콘은 항상 표시됩니다.** 이전에는 설정 파일 하나가 손상되면 트레이 아이콘 없이 앱이 남아 종료조차 할 수 없었습니다. 실패한 기능만 건너뛰고 시작 알림에 어떤 항목이 빠졌는지 표시합니다.
- 설정 파일을 읽지 못하면 기본 단축키로 계속 진행합니다.
- 설정 파일 열기(`📂 Open Folder`)와 설정 파일 편집 버튼이 대상 존재 여부를 먼저 확인합니다.

### 설정 손실 방지

- **이름이 `[`나 `;`로 시작하는 즐겨찾기·프롬프트가 항목을 사라지게 하던 문제를 막았습니다.** Windows는 설정 파일에서 `[`를 섹션 머리글, `;`를 주석으로 읽습니다. `[`는 그 아래 항목까지 함께 날아갑니다 — 실측으로 4개 중 2번째를 `[Draft] Reply`로 지정하니 **3개가 사라졌습니다.** `;`는 해당 항목 하나만 사라집니다. 둘 다 다음 저장 때 그대로 확정됐습니다. 이제 저장 전에 막고 이유를 안내합니다.
- **설정값 하나가 깨져도 앱 전체가 잠기지 않습니다.** `PromptUseNumpad`에 숫자가 아닌 값이 들어가면 `ConfigReadAppSettings()`가 예외를 던져 F1, 프롬프트 메뉴, 단축키 요약, 매뉴얼, App Settings 창까지 모두 막혔습니다(= 초기화 수단도 접근 불가). 숫자 변환 실패 시 기본값으로 되돌립니다.
- `BackupConfigs()`가 백업 폴더 생성 실패를 자기 안에서 처리합니다. 이전에는 `📥 Backup Saved` 버튼에서 안내 메시지 대신 오류가 그대로 노출될 수 있었습니다.
- 시작 경고를 `SwiftDeck-error.log`에도 남깁니다. 알림 배너는 길이 제한이 있고 집중 지원 모드에서는 아예 표시되지 않습니다.
- 오류 안내가 로그 저장에 실패한 경우 저장됐다고 말하지 않습니다.
- **백업을 날짜별로 5세대까지 보관합니다.** 이전에는 `.bak` 하나뿐이라 설정이 손상된 채 한 번만 재시작하면 복구본까지 손상본으로 덮여 되돌릴 방법이 없었습니다. 하루 1세대만 남겨 재시작이 잦아도 늘어나지 않습니다.
- **Hotstring 설정 파일에서 `SchemaVersion` 줄이 사라지면 등록된 문구가 전부 지워지던 문제를 고쳤습니다.** 손으로 편집하다 이 줄을 지우거나(App Info의 파일 열기 버튼이 바로 이 파일을 엽니다) 다른 PC에서 받은 파일의 앞부분이 잘려 있으면, 이전 형식 리더가 한 항목도 읽지 못한 채 파일 전체를 빈 기본 그룹으로 덮어썼습니다 — 실측으로 기본 문구 **37개가 0개**가 되었고, 오류창도 시작 경고도 없었습니다. 이제 읽지 못한 내용은 덮어쓰지 않습니다. 파일이 실제로 현재 형식이면 표시만 복원하고, 어느 리더도 이해하지 못하면 그대로 둔 채 알립니다.
- **설정 백업을 마이그레이션보다 먼저 수행합니다.** 이전에는 순서가 반대라, 마이그레이션이 파일을 잘못 다시 쓰면 그 결과가 곧바로 유일한 복구본 위에 복사됐습니다.
- **Hotstring 그룹 선택을 목록 선택 전용으로 바꿨습니다.** 콤보박스에 그룹명을 직접 입력하면 그 그룹이 저장 대상 목록에 없어 항목이 기록되지 않는데도 "추가 완료"가 표시됐습니다. 그룹 생성은 `⚙️ Groups`에서 합니다.
- **따옴표로 감싼 Hotstring 문구에서 따옴표가 사라지던 문제를 수정했습니다.** `"확인했습니다"`나 `'확인'`처럼 앞뒤가 따옴표인 문구를 저장하면 다음에 읽을 때 따옴표가 빠진 채로 들어왔고, 그 상태로 다시 저장되면서 영구히 없어졌습니다. Windows가 설정값을 하나씩 읽을 때 감싼 따옴표 한 쌍을 큰따옴표·작은따옴표 모두 벗겨내기 때문입니다(`it's fine`처럼 문장 중간의 따옴표는 무관). 그룹 이름도 같은 경로를 씁니다. 문구가 `''`뿐이면 항목 자체가 사라졌습니다.
- **너무 긴 Hotstring 치환문을 저장 전에 막습니다.** 저장 형태로 32,767자를 넘으면 Windows가 값을 잘라내는 게 아니라 **항목을 통째로 없애거나**(실측: 32,768자 → 소멸, 33,000자 → 232자) 앞부분만 남겼고, 다음 저장 때 그대로 확정됐습니다. 줄바꿈은 저장할 때 6자를 차지하므로 붙여넣은 긴 문서는 보이는 길이보다 빨리 한계에 닿습니다. (치환문 1개 30,000자)
- **설정 저장이 실패할 때 임시 파일이 쌓이던 문제를 고쳤습니다.** 동기화 클라이언트나 백신이 설정 파일을 잡고 있으면 저장을 3회 재시도하는데, 재시도마다 새 롤백 사본을 만들고 마지막 하나만 지워 저장 실패 1회당 파일 2개가 설정 폴더에 영구히 남았습니다.
- **App Settings를 다시 열면 Folders·Prompts·Hotstrings·Key Remap 탭이 설정 파일을 다시 읽습니다.** 창을 한 번 연 뒤 계속 떠 있으면 처음 읽은 내용으로 고정돼, 그 사이 파일을 직접 편집한 내용이 다음 저장 때 덮어써졌습니다. (App Info의 파일 열기 버튼이 바로 그 편집을 유도합니다) General 탭은 저장하지 않은 편집 내용을 들고 있을 수 있어 다시 읽지 않습니다. `[Settings]`의 단축키 값을 파일에서 직접 고쳤다면 앱을 다시 시작한 뒤 General 탭을 사용하세요.
- **프롬프트 길이 제한을 검사합니다.** Windows는 설정값 하나가 약 32,000자를 넘으면 조용히 잘라내고, 슬롯 하나가 약 65,000자를 넘으면 **섹션을 통째로 빈 값으로 반환**합니다. 그 상태로 저장하면 해당 슬롯의 프롬프트가 전부 사라졌습니다. 이제 저장 전에 막고 이유를 안내합니다. (프롬프트 1개 30,000자 / 슬롯 1개 60,000자)

### 기능 추가

- **Emoji & Symbols 메뉴에 내장 기호 세트를 추가했습니다.** 화살표, 통화·단위, 수학, 표시·불릿, 체크, 괄호, 자주 쓰는 이모지 7개 그룹입니다. 이전에는 사용자 Hotstring이 하나도 없으면 메뉴가 비어 단축키를 눌러도 아무 반응이 없었습니다. 등록해 둔 Hotstring 그룹은 그 아래에 그대로 유지됩니다.
- **General 탭에서 Emoji와 Exit 단축키를 바꿀 수 있습니다.** 두 값은 설정 파일에는 있었지만 편집 UI가 없어 INI를 직접 고쳐야 했습니다. 저장 시 기존 충돌 검사를 함께 수행하며, 두 단축키는 오타로 실행되지 않도록 모디파이어를 최소 하나 요구합니다.
- 위 그룹을 넣기 위해 설정 창 높이를 늘렸습니다.

### 충돌·멈춤 방지

- **Key Remap이 앱 자체 단축키를 무력화하던 문제를 막았습니다.** F1처럼 SwiftDeck이 쓰는 키를 리매핑하면 둘이 같은 단축키를 서로 덮어썼고, 그 리매핑을 나중에 삭제하면 `Hotkey(키, "Off")`가 앱 단축키를 꺼버려 **F1이 아무 반응 없이 죽었습니다.** 이제 등록을 막고 어떤 기능과 겹치는지 알려줍니다. 기존 설정에 남아 있는 충돌 항목은 로드하지 않고 목록에 `[inactive]`로 표시합니다.
- **즐겨찾기 단축키에 마우스 버튼이나 타이핑 키를 단독으로 지정할 수 없게 했습니다.** `LButton`을 모디파이어 없이 걸면 Windows 전체의 왼쪽 클릭이 SwiftDeck으로 넘어가, 트레이 아이콘도 방금 열린 메뉴도 되돌릴 설정 창의 저장 버튼도 누를 수 없게 됐습니다. `Space`·`Enter`·`Tab`과 글자·숫자 키는 같은 일을 키보드에 합니다. 이제 이런 키에는 Ctrl·Shift·Win·Alt 중 하나를 요구합니다. **F1 같은 기능 키는 그대로 단독 사용할 수 있습니다.** 설정 파일에 이미 그런 값이 들어 있으면(직접 편집했거나 다른 PC에서 받은 경우) 시작할 때 F1로 대체하고 알림으로 알려줍니다.
- **클립보드가 사용 중일 때 프롬프트 붙여넣기가 오류창을 띄우지 않습니다.** 클립보드 관리자·RDP·Office가 클립보드를 잠시 점유하면 예외가 그대로 노출됐습니다. 재시도 시간을 150ms에서 480ms로 늘리고, 서식 복사가 실패하면 일반 텍스트로 대체하며, 그래도 안 되면 툴팁으로 안내합니다. `{Enter}` 같은 키 조합이 섞인 프롬프트도 같은 경로를 쓰므로, 시퀀스 도중에 오류창이 뜨는 일이 없습니다.
- **번역이 무한히 멈추지 않습니다.** 비동기 요청에 타임아웃이 없어 팝업이 비활성 상태로 계속 멈춰 있을 수 있었습니다. 타임아웃을 걸고, 실패 시 원문을 그대로 반환하던 것을 고쳐 실패 안내가 실제로 표시되도록 했습니다.
- **App Information이 한 번 실패하면 계속 안 열리던 문제를 고쳤습니다.** 사내망 로그인 페이지 등이 `.png`로 저장되면 이미지 컨트롤 생성이 실패해 창 전체가 열리지 않았고, 파일을 손으로 지우기 전까지 반복됐습니다. 이제 잘못된 파일을 지우고 다음에 다시 받습니다.
- **40자를 넘는 Hotstring 약어를 저장 전에 막습니다.** AutoHotkey 한계가 40자(UTF-16 단위, 이모지는 2로 계산)라 저장은 되지만 등록되지 않았고, 실패 안내 툴팁이 성공 메시지에 곧바로 덮여 보이지 않았습니다.

### 마무리 정리

- **손으로 아주 길게 편집한 단축키가 트레이 메뉴를 통째로 날리던 문제를 막았습니다.** 메뉴 항목 이름에는 길이 한계가 있어, 초과하면 `A_TrayMenu.Delete()` 직후에 예외가 나 **Exit·App Settings 항목이 하나도 없는 트레이**가 남고 이후 시작 과정도 중단됐습니다. 메뉴에 들어가는 단축키 표기를 잘라내고 `&`도 이스케이프합니다.
- **설정 저장이 전부 되거나 전부 안 되도록 바꿨습니다.** 단축키 5개를 따로 기록해서, 중간에 실패하면 "전체를 함께 검증한 조합"의 절반만 저장될 수 있었습니다. 저장 전에 롤백 사본을 만들어 실패 시 되돌립니다. 저장 실패는 일반 오류창 대신 "저장 실패"로 안내합니다.
- **단축키 기본 키에 `^ + # ! &` 를 넣을 수 없게 했습니다.** 저장은 됐지만 다시 열면 수식 키로 해석돼 기본 키가 사라졌습니다.
- Key Remap 소스 키에도 설정 파일 안전성 검사를 적용했습니다.
- **끊긴 네트워크 즐겨찾기가 F1을 지연시키지 않습니다.** 연결이 끊긴 공유 폴더는 존재 확인만으로 SMB 타임아웃만큼 멈추는데, 이를 즐겨찾기마다 매번 반복했습니다. 실패한 경로는 1분간 건너뛰고, 이후 자동으로 다시 시도합니다.
- **오래된 ANSI 설정 파일이 깨지던 문제를 고쳤습니다.** BOM이 없는 파일을 무조건 UTF-8로 읽어 한글이 깨진 채로 다시 저장됐고, 되돌릴 수 없었습니다. 이제 실제 UTF-8인지 확인하고 아니면 시스템 코드페이지로 읽습니다.
- 매뉴얼 창이 ActiveX가 정책으로 차단된 PC에서도 열립니다. 일반 텍스트로 대체 표시합니다.

### 고배율 디스플레이

- **화면 배율이 높을 때 설정 창과 매뉴얼 창의 아래쪽이 잘려 접근 불가능하던 문제를 고쳤습니다.** 창 크기는 배율에 비례해 커지지만 작업 영역은 그렇지 않아서, 1920x1080 화면에서 175% 배율이면 설정 창이 168px, 200%면 346px 만큼 화면 밖으로 나갔습니다. 제목 표시줄은 화면 위로 끌 수 없으므로 잘린 부분(Factory Reset·백업·복원)에 **영구히 접근할 수 없었습니다.**
- 배율을 적용하면 창이 작업 영역을 넘어서는 경우에만 해당 창의 배율 적용을 해제합니다. 창이 작게 표시되는 대신 모든 컨트롤에 접근할 수 있습니다.
- 4K 화면의 200% 등 일반적인 고배율 환경은 화면도 함께 커지므로 영향이 없습니다.

### 릴리스 자산 이름

- 릴리스 실행 파일과 ZIP에 버전을 표기합니다. `SwiftDeck.v1.4.0.exe`, `SwiftDeck.v1.4.0.zip`
- 자동 업데이트 호환을 위해 같은 내용의 `SwiftDeck.exe`도 함께 올립니다. v1.3.1 이하 설치본은 이 파일로 계속 업데이트됩니다.
- `SwiftDeck.update.ini`에 `AssetVersioned` 항목을 추가했습니다. v1.4.0 이상은 버전 표기 파일을 우선 내려받고, 없으면 `SwiftDeck.exe`로 자동 대체합니다.
- 파일별 SHA-256을 담은 `SHA256SUMS.txt`를 릴리스 자산으로 함께 올리고, 릴리스 본문에도 같은 내용을 적습니다.

### 코드 서명

- **이번 버전부터 실행 파일에 코드 서명이 들어갑니다.** Certum 오픈소스 개발자 인증서로 SHA-256 서명하고 타임스탬프를 찍었습니다. 타임스탬프가 있으므로 인증서가 만료된 뒤에도 서명은 유효하게 남습니다. 파일 속성 → 디지털 서명에서 게시자를 확인할 수 있습니다.
- **Smart App Control이 더 이상 차단하지 않습니다.** 강제 모드가 켜진 PC에서 실측했습니다 — 같은 앱의 미서명 빌드는 차단됐지만(이벤트 3077), 서명된 v1.4.0은 그대로 실행됐습니다.
- SmartScreen 경고는 초기에 남을 수 있습니다. 평판은 인증서 단위로 다운로드가 쌓이며 생깁니다.

## 1.3.1 — 2026-08-23

### Settings UX

- Folders, Prompts, Hotstrings, Key Remap의 별도 `Save & Apply` 버튼을 제거했습니다.
- 항목 추가·수정·삭제·순서 변경과 Hotstring 그룹 변경을 성공 즉시 안전 저장하고 런타임에 적용합니다.
- 파일 저장이 실패하면 디스크의 마지막 정상 상태를 다시 불러오고 변경이 적용되지 않았음을 안내합니다.
- 여러 단축키 값을 함께 조정하는 General 탭만 미저장 상태와 `Save & Apply` 흐름을 유지합니다.

### Update visibility

- 새 릴리스가 감지되면 App Settings 헤더에 `New version vX available`을 바로 표시합니다.
- 헤더에 `App Info`와 별도의 `Update` 버튼을 표시해, 정보 접근은 유지하면서 다운로드·검증·재시작을 바로 시작할 수 있습니다.

### Layout & Manual

- 각 설정 탭의 상단 여백과 우측 액션 버튼 폭을 통일해 `Reset` 등의 문구가 잘리지 않도록 조정했습니다.
- 상단의 Manual/App Info는 기존 정렬을 유지하고, 업데이트가 있을 때만 둘 아래에 전용 `Update to vX` 버튼을 표시합니다.
- 내장 매뉴얼은 마지막으로 선택한 언어를 저장하고 다음에 그 언어로 열립니다.

## 1.3.0 — 2026-08-23

### Automatic updates

- GitHub Releases의 최신 정식 버전을 시작 후 지연 확인하고, 마지막 성공 확인 결과를 24시간 캐시합니다.
- App Information과 트레이 메뉴에서 현재 버전과 GitHub 최신 버전을 직접 확인할 수 있습니다.
- 새 버전이 있으면 `Update & Restart`로 현재 실행 파일과 같은 경로에 다운로드하고 SHA-256을 검증합니다.
- 실행 중인 파일을 직접 덮어쓰지 않고 임시 자기 복사본이 종료·교체·재실행을 처리합니다.
- 새 버전이 정상 시작하지 못하면 기존 실행 파일을 자동 복구하고 다시 실행합니다.
- 소스 실행 모드와 읽기 전용 폴더에서는 자동 교체를 차단하고 수동 다운로드 경로를 안내합니다.

### Reliability

- 트레이에서 App Information을 열 때 `+Owner0`이 전달되어 발생하던 오류를 수정했습니다.
- 공개 릴리스 자산을 `SwiftDeck.exe`, `SwiftDeck.zip`, `SwiftDeck.update.ini`로 표준화했습니다.
- 공개된 릴리스와 태그를 삭제·재생성하지 않는 opt-in 릴리스 파이프라인으로 변경했습니다.

## 1.2.0 — 2026-08-22

### UX/UI

- 클릭 가능한 `Text` 컨트롤을 표준 `Button`으로 교체해 키보드 포커스와 Windows 접근성 트리 인식을 개선했습니다.
- Folders, Prompts, Hotstrings, Key Remap, General의 저장 버튼에 미저장 상태를 표시합니다.
- 설정 창을 닫거나 앱을 종료할 때 미저장 변경이 있으면 Save All, Discard, Keep Editing을 선택할 수 있습니다.
- 각 탭 Reset, Restore, Factory Reset도 다른 탭의 미저장 변경을 버리기 전에 추가 경고를 표시합니다.
- 대시보드 높이를 약 583px로 줄이고 모든 탭의 주요 목록·미리보기·저장 버튼을 작은 화면에서도 보이도록 재배치했습니다.
- General의 `Data, Startup & Recovery`에 자동 시작, 설정 폴더, 저장 설정 백업, 복원, 초기화를 통합했습니다.
- App Info는 버전, 사용 통계, 설정 경로, 지원 정보에 집중하도록 단순화했습니다.

### Hotkeys and reliability

- Favorites 단축키를 바꿔도 Explorer의 현재 폴더 추가 단축키가 겹치지 않도록 첫 번째 미사용 수정키를 파생합니다.
- Favorites, Add Current Folder, Quick Prompts, Prompt Popup, Emoji, Exit 단축키의 충돌을 저장 전에 검사합니다.
- Prompt 슬롯 라벨은 Numpad/Standard 설정과 동일하게 표시하며 1~9, 0 순서를 유지합니다.
- Prompt Popup 단축키 정의를 `GetPromptMenuHotkey()`로 중앙화했습니다.
- 자동 시작 바로가기는 임시 파일을 검증한 뒤 교체하며, 실패하면 체크박스를 실제 파일 상태로 되돌립니다.
- 멀티 모니터의 음수 좌표와 작업 영역 경계를 처리하고, 화면보다 큰 창은 작업 영역 좌측/상단에 배치합니다.

### Documentation and verification

- 내장 매뉴얼 상단에 현재 적용된 단축키를 동적으로 표시하고 영어/한국어 저장·복구 안내를 갱신했습니다.
- 영어/한국어 README의 General, 백업/복원, 미저장 보호, Explorer 폴더 추가 단축키 설명을 현재 동작과 맞췄습니다.
- 오래된 버전 정보를 담은 정적 매뉴얼 이미지는 README에서 제거하고, 현재 설정을 반영하는 내장 Manual 경로를 안내합니다.
- `tests/UtilsTests.ahk`를 추가해 단축키 파생/충돌 검사와 멀티 모니터 위치 계산을 회귀 검증합니다.
- AutoHotkey v2 문법 검사, 유틸리티 테스트, Windows 실제 UI 확인, 단계별 Claude Code CLI 독립 리뷰를 수행했습니다.
