# 🧪 Week 05: 상태 기능과 작업 컨텍스트

* **제출자:** 2023136068 강명진
* **저장소:** https://github.com/2023136068-ai/gwaje (`week5/`)
* **제출물:** 완료·취소 상태 기능, `STATE_CONTEXT_MAP.md`, `CONTEXT_PACKET.md`, `PROMPT_COMPARISON.md`, 화면 증거 3장, `flutter analyze` 결과

## 1. 이번 주차에 만든 것

| 파일 | 내용 |
|---|---|
| `lib/main.dart` | `starter_main.dart`의 `TODO(AC1)`~`TODO(AC3)`를 채운 “나의 할 일” 화면. 할 일 두 개의 완료·취소가 카드 표시와 상단 남은 수에 함께 반영된다. |
| `STATE_CONTEXT_MAP.md` | 원본 상태(`_done`)와 계산값(`_remaining`)을 나눈 상태 계약, 이벤트→상태→UI 흐름도, 파일·화면·상태·데이터 지도 |
| `CONTEXT_PACKET.md` | 목표·현재 코드·근거 자료·변경/금지 범위·AC·검증 계획·인계 |
| `PROMPT_COMPARISON.md` | 같은 기능을 요청 A(맥락 없음)/B(컨텍스트 제공)로 비교한 기록 — 두 응답 원문 발췌, 5개 기준 평가표, 관찰 결과, 다음 자료 조정. 2026-12-09 Pickle(돕는 비서), 모델 표시명 미표기. 두 응답 모두 analyze/test를 실행하지 않아 실행 결과는 미검증 |
| `test/golden_test.dart` | 실제 앱 위젯(`TaskPage`)을 폰 크기로 띄워 AC1→AC2→AC2 역동작 화면을 PNG로 캡처하고, 상단 숫자·버튼 문구·아이콘을 expect로 검사하는 위젯 테스트 |
| `evidence/ac1-initial.png`, `evidence/ac2-done.png`, `evidence/ac2-undone.png` | 위 테스트가 렌더링해 만든 화면 증거 3장(1080 x 2001 px). **에뮬레이터·실기기 캡처가 아니라 위젯 테스트 렌더링 캡처**다. |
| `assets/fonts/NotoSansKR.ttf`, `assets/fonts/MaterialIcons-Regular.otf` | 캡처에서 한글과 아이콘이 네모로 그려지지 않게 하려고 테스트가 `FontLoader`/`loadFontFromList`로 읽는 폰트 자산. 앱 실행 시의 기본 폰트는 바꾸지 않는다. |
| 플랫폼 골격 | `android/`, `ios/`, `web/`, `windows/`, `linux/`, `macos/`, `.metadata`, `analysis_options.yaml`, `.gitignore`, `pubspec.lock` — 4주차 프로젝트 구조를 복사하고 이름을 `week05_state_lab`으로 맞춤. |

## 2. 실행 방법

Flutter SDK가 설치된 PC의 명령 프롬프트에서:

```bat
cd week5
flutter pub get
flutter analyze
flutter run
```

화면 증거를 다시 만들거나 검증할 때(위 명령에서 `flutter run` 대신):

```bat
cd week5
flutter test --update-goldens test/golden_test.dart   :: evidence/*.png 재생성
flutter test test/golden_test.dart                    :: 생성된 PNG와 화면 상태를 다시 검증
```

- 첫 화면(**AC1**): `남은 할 일: 2`, 카드 두 개가 모두 `완료` 버튼과 빈 동그라미 아이콘
- 첫 카드의 `완료`를 누르면(**AC2**): `남은 할 일: 1`, 체크 아이콘·`취소` 버튼·제목 취소선
- 이어서 `취소`를 누르면(**AC3**): `남은 할 일: 2`와 이전 표시로 원복

## 3. 상태 요약

| 값 | 원본/계산 | 코드 | 소유자 |
|---|---|---|---|
| 완료 여부 | 원본 | `final List<bool> _done = [false, false];` | `_TaskPageState` |
| 남은 할 일 수 | 계산 | `int get _remaining => _done.where((done) => !done).length;` | 별도 저장 없음 |
| 할 일 제목 | 데이터 | `final List<String> _titles = ['5주차 강의 복습', '상태 흐름도 작성'];` | `_TaskPageState` |

이벤트는 `_toggleDone(index)` 하나이고, `setState` 안에서 `_done[index]`만 뒤집는다. 화면은 `_done[i]`와 `_remaining`을 읽어 그린다. 앱을 완전히 다시 시작하면 메모리 상태라 초기값(`false` 두 개, 남은 수 2)으로 돌아온다.

## 4. 인수 조건 매핑

| AC | 요구 | 이번 제출물에서의 위치 | 현재 상태 |
|---|---|---|---|
| AC1 | 초기값과 첫 화면이 일치 | `lib/main.dart`의 `_done = [false, false]`, `build`의 상단 `Text` | **확인 완료** — `evidence/ac1-initial.png`에서 `남은 할 일: 2`, 두 카드 모두 `완료`·빈 동그라미 |
| AC2 | 입력 한 번에 상태·화면이 함께 변경 | `_toggleDone`의 `setState`, `ListTile`의 `leading`·`title`·`trailing` | **확인 완료** — `evidence/ac2-done.png`에서 `남은 할 일: 1`, 체크 아이콘·`취소`·취소선 |
| AC3 | 역동작으로 값·화면 원복(2→1→2) | 같은 `_toggleDone`이 `!`로 반전, `_remaining`이 매 build마다 재계산 | **확인 완료** — 세 캡처의 상단 숫자가 2 → 1 → 2이고 `ac2-undone.png`는 `ac1-initial.png`와 픽셀 단위로 같다(같은 MD5). |
| AC4 | 계산 가능한 표시값을 원본으로 중복 저장하지 않음 | `_remaining`은 getter, `int` 필드로 저장하지 않음 | 완료(코드로 확인 가능) |
| AC5 | 맥락 문서의 파일·제약·AC가 실제 프로젝트와 일치 | `STATE_CONTEXT_MAP.md`, `CONTEXT_PACKET.md` — 실제 이름 `_titles`, `_done`, `_remaining`, `_toggleDone`, `TaskPage`, `_TaskPageState` | 완료(문서) |
| AC6 | 두 요청의 응답을 실제 관찰로 비교하고 미확인 구분 | `PROMPT_COMPARISON.md` | **완료(문서)** — 2026-12-09 두 대화의 응답으로 채움. 다만 두 응답 모두 실행하지 않았으므로 AC별 실행 결과는 미검증으로 구분 |
| AC7 | 상태 기능·문서·화면 증거·분석 결과가 같은 기능을 가리킴 | 위 문서들 + `evidence/` + 아래 5번의 analyze 결과 | **완료** — 같은 `TaskPage`를 테스트로 렌더링한 캡처 3장과 analyze 출력이 갖춰짐 |

## 5. 실행 검증 결과

검증 환경: Linux 컨테이너, Flutter SDK **3.50.2 (stable)** / Dart **3.14.2**, 셸에서 `export PATH=<flutter>/bin:$PATH` 후 실행. 캡처 시각 2026-12-09 (KST).

| 항목 | 명령 | 실제 결과 |
|---|---|---|
| 의존성 | `flutter pub get` | 종료 코드 0 — “Changed 5 dependencies!”(SDK에 맞춰 `meta`·`test_api`·`vector_math` 등 잠금 갱신) |
| 정적 분석 | `flutter analyze` | **종료 코드 1** — 오류 0건, 경고 0건, **정보 2건**. 두 건 모두 `'package:flutter/material.dart' is deprecated … Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre`(위치 `lib/main.dart:1:1`, `test/golden_test.dart:14:1`). 이 Flutter 3.50.2에서만 나오는 SDK 버전 관련 deprecation 정보이며 코드 오류가 아니다. 3.47 이전 SDK에서는 이 lint 자체가 없으므로 같은 코드가 0건으로 분석된다. |
| 화면 테스트 | `flutter test test/golden_test.dart` | 종료 코드 0 — “All tests passed!” (테스트 1건, 약 1초) |
| 증거 재생성 | `flutter test --update-goldens test/golden_test.dart` | 종료 코드 0 — `evidence/`에 PNG 3장 생성 |

`flutter pub get`은 180초 안에 끝났다(재시도 없음). `flutter analyze` 원문(발췌):

```
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/main.dart:1:1 • deprecated_member_use
   info • … • test/golden_test.dart:14:1 • deprecated_member_use

2 issues found. (ran in 10.3s)
```

### 캡처 방법과 캡처 중 만난 문제

- 캡처는 **위젯 테스트 렌더링 캡처**다. 에뮬레이터나 실기기 화면을 저장한 것이 아니다. `test/golden_test.dart`가 `TaskPage`를 실제로 띄우고 `matchesGoldenFile`로 PNG를 저장한다.
- 폰 크기는 `physicalSize = 1080 x 2001`, `devicePixelRatio = 3.0`(논리 360 x 667)이다. 원래 계획은 높이 2000이었으나, **물리 높이가 정확히 2000일 때만** 이 SDK의 위젯 테스트 렌더러가 아이콘 글리프를 `.notdef` 네모로 그리는 문제가 있어(1999·2001에서는 정상, 1081x2000에서도 정상) 1px 키워 캡처했다. 앱 코드·레이아웃·문구·숫자는 계획과 같다.
- 위젯 테스트에는 한글 글꼴과 Material 아이콘 글꼴이 기본 등록되지 않아, 그냥 캡처하면 한글과 아이콘이 모두 네모가 된다. 그래서 `assets/fonts/NotoSansKR.ttf`(한글)와 `assets/fonts/MaterialIcons-Regular.otf`(아이콘, Apache-2.0, 같은 폴더의 `MaterialIcons_LICENSE.txt`)를 자산으로 넣고 테스트에서 등록했다. 한글은 `FontLoader`, 아이콘은 이 환경에서 `FontLoader`가 적용되지 않아 `dart:ui`의 `loadFontFromList`를 썼다.
- 세 PNG를 직접 열어 확인했다: 한글이 네모가 아니고, 상단 숫자가 2 → 1 → 2이며, 완료 카드에만 teal 체크 아이콘·`취소`·취소선이 나타난다. `ac1-initial.png`와 `ac2-undone.png`는 바이트까지 같다(MD5 `ce4379d8…`).
- 실기기 화면으로 바꾸고 싶다면, 폰에서 `flutter run` 후 같은 순서(초기 → 첫 항목 완료 → 같은 항목 취소)로 캡처해 `evidence/`의 같은 파일명으로 덮어쓰면 된다. 문서의 “위젯 테스트 렌더링 캡처” 표기도 그때 함께 바꾸면 된다.

## 6. 아직 비어 있는 것

| 항목 | 필요한 파일/기록 | 채우는 방법 | 지금 상태 |
|---|---|---|---|
| 요청 A/B 비교 | `PROMPT_COMPARISON.md`의 응답·평가 칸 | 수업 AI 도구에서 서로 독립된 새 대화 두 개로 “수정 계획만” 요청하고, `PROMPT_COMPARISON.md`의 “기록하는 방법”대로 적기 | **완료** — 2026-12-09 응답 원문으로 채움(두 응답 모두 실행하지 않아 실행 결과는 미검증) |

화면 증거 3장과 `flutter analyze` 결과는 5번에서, A/B 비교는 6번에서 채웠다. 이 표에 남은 항목은 없다. 실기기 화면으로 교체하는 일만 선택 사항으로 남아 있다(5번 마지막 항목).

## 7. 제출 설명 (네 문장)

- **누가 상태를 소유하는가:** 화면 `TaskPage`의 `State`인 `_TaskPageState`가 원본 상태 `_done`을 소유하고, 남은 수 `_remaining`은 소유하지 않고 계산만 한다.
- **AI에게 어떤 자료를 왜 제공했는가:** `CONTEXT_PACKET.md`(목표·제약·AC)와 `lib/main.dart`·`STATE_CONTEXT_MAP.md`(실제 이름)를 먼저 읽게 해서, 이미 끝난 AC4 구조(`_remaining` getter)를 다시 바꾸지 않고 실제 변수명에 맞는 계획만 받기 위해서다. 전체 플랫폼 골격과 강의자료는 이 기능의 상태·표시 로직을 바꾸지 않아 뺐다.
- **실행 증거가 어느 AC를 확인하는가:** `ac1-initial.png`는 AC1과 AC3의 시작값 2, `ac2-done.png`는 AC2와 AC3의 2→1, `ac2-undone.png`는 AC2의 역동작과 AC3의 1→2를 확인한다. AC4·AC5는 화면이 아니라 코드와 문서로, AC7은 이 세 캡처와 `flutter analyze` 출력으로 확인한다.
- **다음 수정에 무엇을 다시 읽어야 하는가:** `lib/main.dart`의 `_done`, `_remaining`, `_toggleDone`과 `STATE_CONTEXT_MAP.md`의 상태 계약을 다시 읽고, `CONTEXT_PACKET.md`의 “실패와 갱신” 표와 `PROMPT_COMPARISON.md`의 A/B 기록을 다시 본 뒤, 남은 미확인 항목(실기기 화면)부터 채운다.
