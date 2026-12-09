# 🧪 Week 05: 상태 기능과 작업 컨텍스트

* **제출자:** 2023136068 강명진
* **저장소:** https://github.com/2023136068-ai/gwaje (`week5/`)
* **제출물:** 완료·취소 상태 기능, `STATE_CONTEXT_MAP.md`, `CONTEXT_PACKET.md`, `PROMPT_COMPARISON.md`, 화면 증거, `flutter analyze` 결과

## 1. 이번 주차에 만든 것

| 파일 | 내용 |
|---|---|
| `lib/main.dart` | `starter_main.dart`의 `TODO(AC1)`~`TODO(AC3)`를 채운 “나의 할 일” 화면. 할 일 두 개의 완료·취소가 카드 표시와 상단 남은 수에 함께 반영된다. |
| `STATE_CONTEXT_MAP.md` | 원본 상태(`_done`)와 계산값(`_remaining`)을 나눈 상태 계약, 이벤트→상태→UI 흐름도, 파일·화면·상태·데이터 지도 |
| `CONTEXT_PACKET.md` | 목표·현재 코드·근거 자료·변경/금지 범위·AC·검증 계획·인계 |
| `PROMPT_COMPARISON.md` | 같은 기능을 요청 A(맥락 없음)/B(컨텍스트 제공)로 비교하는 틀과 기록 방법 — **응답은 아직 미검증** |
| `evidence/README.md` | 필요한 캡처 3장과 각각이 확인하는 AC — **이미지는 아직 없음** |
| 플랫폼 골격 | `android/`, `ios/`, `web/`, `windows/`, `linux/`, `macos/`, `.metadata`, `analysis_options.yaml`, `.gitignore`, `pubspec.lock` — 4주차 프로젝트 구조를 복사하고 이름을 `week05_state_lab`으로 맞춤. `test/`는 두지 않았다. |

## 2. 실행 방법

Flutter SDK가 설치된 PC의 명령 프롬프트에서:

```bat
cd week5
flutter pub get
flutter analyze
flutter run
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
| AC1 | 초기값과 첫 화면이 일치 | `lib/main.dart`의 `_done = [false, false]`, `build`의 상단 `Text` | 코드 완료 / 화면 미확인 |
| AC2 | 입력 한 번에 상태·화면이 함께 변경 | `_toggleDone`의 `setState`, `ListTile`의 `leading`·`title`·`trailing` | 코드 완료 / 화면 미확인 |
| AC3 | 역동작으로 값·화면 원복(2→1→2) | 같은 `_toggleDone`이 `!`로 반전, `_remaining`이 매 build마다 재계산 | 코드 완료 / 화면 미확인 |
| AC4 | 계산 가능한 표시값을 원본으로 중복 저장하지 않음 | `_remaining`은 getter, `int` 필드로 저장하지 않음 | 완료(코드로 확인 가능) |
| AC5 | 맥락 문서의 파일·제약·AC가 실제 프로젝트와 일치 | `STATE_CONTEXT_MAP.md`, `CONTEXT_PACKET.md` — 실제 이름 `_titles`, `_done`, `_remaining`, `_toggleDone`, `TaskPage`, `_TaskPageState` | 완료(문서) |
| AC6 | 두 요청의 응답을 실제 관찰로 비교하고 미확인 구분 | `PROMPT_COMPARISON.md` | **미검증** — 두 대화를 아직 열지 않음 |
| AC7 | 상태 기능·문서·화면 증거·분석 결과가 같은 기능을 가리킴 | 위 문서들 + `evidence/` | **부분** — 증거 캡처와 analyze 결과가 아직 없음 |

## 5. 아직 비어 있는 것

| 항목 | 필요한 파일/기록 | 채우는 방법 | 지금 상태 |
|---|---|---|---|
| 화면 증거 3장 | `evidence/ac1-initial.png`, `evidence/ac2-done.png`, `evidence/ac2-undone.png` | 위 2번 명령으로 앱을 실행해 초기 → 첫 항목 완료 → 같은 항목 취소 순서로 캡처 | 파일 없음 |
| `flutter analyze` 결과 | 오류 개수와 첫 오류(있다면) | `cd week5 && flutter analyze` 출력 | 실행 안 함 — 이 저장소를 만든 환경에 Flutter/Dart SDK가 없음 |
| 요청 A/B 비교 | `PROMPT_COMPARISON.md`의 응답·평가 칸 | 수업 AI 도구에서 서로 독립된 새 대화 두 개로 “수정 계획만” 요청하고, `PROMPT_COMPARISON.md`의 “기록하는 방법”대로 적기 | 미검증 (지어내지 않음) |

## 6. 제출 설명 (네 문장)

- **누가 상태를 소유하는가:** 화면 `TaskPage`의 `State`인 `_TaskPageState`가 원본 상태 `_done`을 소유하고, 남은 수 `_remaining`은 소유하지 않고 계산만 한다.
- **AI에게 어떤 자료를 왜 제공했는가:** `CONTEXT_PACKET.md`(목표·제약·AC)와 `lib/main.dart`·`STATE_CONTEXT_MAP.md`(실제 이름)를 먼저 읽게 해서, 이미 끝난 AC4 구조(`_remaining` getter)를 다시 바꾸지 않고 실제 변수명에 맞는 계획만 받기 위해서다. 전체 플랫폼 골격과 강의자료는 이 기능의 상태·표시 로직을 바꾸지 않아 뺐다.
- **실행 증거가 어느 AC를 확인하는가:** `ac1-initial.png`는 AC1과 AC3의 시작값 2, `ac2-done.png`는 AC2와 AC3의 2→1, `ac2-undone.png`는 AC2의 역동작과 AC3의 1→2를 확인한다. AC4·AC5는 화면이 아니라 코드와 문서로 확인한다.
- **다음 수정에 무엇을 다시 읽어야 하는가:** `lib/main.dart`의 `_done`, `_remaining`, `_toggleDone`과 `STATE_CONTEXT_MAP.md`의 상태 계약을 다시 읽고, `CONTEXT_PACKET.md`의 “실패와 갱신” 표에 남은 미확인 항목(analyze 결과, 캡처 3장, A/B 비교)부터 채운다.
