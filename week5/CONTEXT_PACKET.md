# 완료·취소 기능 작업 컨텍스트

이 문서는 `week5`의 완료·취소 기능 하나를 다른 사람(또는 AI 도구)에게 넘길 때 쓰는 최소 묶음이다. 아래 이름은 모두 `week5/lib/main.dart`의 실제 코드 이름이다.

## 목표와 현재 상태

- 목표: 두 할 일의 완료·취소가 카드 표시(아이콘·버튼 문구·취소선)와 상단 남은 수에 함께 반영된다.
- 현재 상태: `week5/lib/main.dart`는 `starter_main.dart`의 `TODO(AC1)`~`TODO(AC3)`를 모두 채운 상태다. `_done = [false, false]`, `int get _remaining => _done.where((done) => !done).length`, `_toggleDone(index)`의 `setState(() { _done[index] = !_done[index]; })`가 이미 들어 있고, 화면 코드도 `_done[i]`를 읽어 아이콘·취소선·문구를 바꾼다. 즉 **코드 작성은 끝났고, 실행 검증도 마쳤다**: Flutter 3.50.2 환경에서 `flutter pub get`(종료 코드 0), `flutter analyze`(오류 0·경고 0·정보 2건, 종료 코드 1), 위젯 테스트 `flutter test test/golden_test.dart`(“All tests passed!”, 종료 코드 0)를 실행했고, 화면 증거 3장을 `evidence/`에 만들었다(자세한 값은 아래 “실패와 갱신” 표).
- 상태 소유자와 이유: `_TaskPageState`(화면 `TaskPage`의 `State`). 상태를 쓰는 화면이 하나뿐이고, `setState`만으로 “입력 → 상태 변경 → 화면 갱신”이 한 곳에서 끝나기 때문이다. `setState`는 콜백 안에서 상태를 바꾸면 그 `State`의 build를 예약한다는 API 계약만 사용하며(Flutter `State.setState` 문서), 외부 상태관리 패키지는 쓰지 않는다.

## 이번 작업에 필요한 자료

| 자료 | 이번 작업에 필요한 이유 | 확인한 사실 |
|---|---|---|
| `week5/lib/main.dart` | 실제 화면·상태·TODO를 확인 | 파일 하나에 `Week05App`(`MaterialApp`, `debugShowCheckedModeBanner: false`, `colorSchemeSeed: Colors.teal`), `TaskPage`, `_TaskPageState`(`_titles`, `_done`, `_remaining`, `_toggleDone`, `build`)가 모두 있다. 다른 `lib/` 파일은 없고, `test/golden_test.dart` 하나가 이 화면을 띄워 증거를 만든다. |
| `week5/STATE_CONTEXT_MAP.md` | 원본 상태와 영향 범위를 확인 | 원본은 `_done` 하나, `_remaining`은 getter로 계산, 소유자는 `_TaskPageState`, 재시작 시 초기값 복귀(메모리 상태)로 정리되어 있다. |
| Flutter `State.setState` 문서 | 갱신 알림의 API 계약을 확인 | “콜백을 즉시 동기로 호출하고, 이 `State`의 build를 예약한다. 콜백은 Future를 반환하면 안 된다.” → `_toggleDone`은 `setState` 안에서 값만 바꾸는 형태로 이 계약을 지킨다. |
| `05주차_과제.md`, `05주차_실습.md`(강의자료, 저장소 밖) | 제출물 목록·AC·검사 명령 확인 | AC1~AC7, 검사 명령 `flutter analyze`, 증거 3장 요구. 강의자료 자체는 저장소에 넣지 않는다. |

관련 없는 파일을 제외한 이유: `android/`·`ios/`·`web/`·`windows/`·`linux/`·`macos/`는 플랫폼 골격이고 `pubspec.lock`·`.metadata`·`analysis_options.yaml`은 도구 설정이라 이 기능의 상태·표시 로직을 바꾸지 않는다. `test/`에는 기본 카운터 테스트 대신 이 화면 전용 `golden_test.dart` 하나만 두었다(엉뚱한 기본 테스트가 남지 않게).

새 오류가 다른 파일을 가리킬 때 범위를 넓히는 기준: `flutter analyze`가 `lib/` 밖(예: `android/app/build.gradle.kts`, `pubspec.yaml`)을 가리키면 그 파일만 연다. 플랫폼 골격 파일은 이 기능의 표시 로직과 무관하므로, 빌드 설정 문제일 때만 손댄다.

## 변경 계약과 인수 조건

- 수정 범위: `lib/main.dart`의 `TODO(AC1)`~`TODO(AC3)`와 직접 관련된 표시 코드(상단 `Text`, `Card`/`ListTile`의 `leading`·`title`·`trailing`).
- 금지 범위: 새 패키지, 서버, 로그인, 영구 저장, 새 화면.
- AC1: 시작 화면에 할 일 두 개(`5주차 강의 복습`, `상태 흐름도 작성`)와 남은 수 2.
- AC2: 첫 항목 완료·취소 시 문구(`완료`↔`취소`)·아이콘(`Icons.radio_button_unchecked`↔`Icons.check_circle`)·취소선이 왕복.
- AC3: 같은 동작에서 남은 수가 2→1→2.
- AC4: 남은 수를 별도 원본으로 저장하지 않음(`_remaining`은 `_done`에서 계산하는 getter).
- 검사 명령: `flutter analyze` — 실행 결과 오류 0건·경고 0건·정보 2건(모두 이 SDK 3.50.2의 `package:flutter/material.dart` deprecation 안내), 종료 코드 1. 테스트: `flutter test test/golden_test.dart` — 통과(종료 코드 0).
- 증거: `evidence/ac1-initial.png`, `evidence/ac2-done.png`, `evidence/ac2-undone.png` — 위젯 테스트 렌더링 캡처로 3장 있음(1080x2001 px, 에뮬레이터·실기기 아님).

## 실패와 갱신

| 관찰 시점 | 실제 값·화면 | 기대값 | 첫 오류·관련 코드 | 다음 행동 |
|---|---|---|---|---|
| 2026-12-09 작성 시점(초판) | `flutter`·`dart` 명령이 이 작업 환경에 없어(`which flutter dart` 결과 없음) 실행·분석·화면 확인 모두 못 함 | 첫 화면 남은 수 2, analyze 오류 0개 | 관찰 불가 — 도구 부재(코드 오류 아님) | Flutter SDK가 설치된 환경에서 `cd week5 && flutter pub get && flutter analyze && flutter run` 순서로 확인하고 증거 3장을 `evidence/`에 저장 |
| 2026-12-09 17:38 (KST) | Flutter 3.50.2 / Dart 3.14.2 환경에서 `flutter pub get` → 종료 코드 0, “Changed 5 dependencies!”(`meta`·`test_api`·`vector_math` 등 잠금 갱신) | 의존성 해석 성공 | 없음 | 다음 단계(분석) 진행 |
| 2026-12-09 17:38 (KST) | `flutter analyze` → **종료 코드 1**, 오류 0건·경고 0건·**정보 2건**: `'package:flutter/material.dart' is deprecated … Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre` (`lib/main.dart:1:1`, `test/golden_test.dart:14:1`) | 오류 0건(종료 코드 0) | ERROR·WARNING 없음. INFO 2건은 이 SDK 버전(3.50.2)의 deprecation 안내이고, 3.47 이전 SDK에는 이 lint가 없다. `import`를 `material_ui`로 바꾸면 일반 Flutter 3.2x/3.3x 환경에서 빌드가 깨지므로 바꾸지 않았다. | 사용 환경의 SDK에서 `flutter analyze`를 다시 실행해 확인. 오류·경고는 어느 SDK에서도 0건이어야 한다. |
| 2026-12-09 17:39 (KST) | 화면 캡처 최초 시도: 한글은 정상, Material 아이콘이 `.notdef` 네모로 렌더링됨. 물리 1080x2000(@3x)에서만 발생하고 1999·2001·1081x2000에서는 정상. `FontLoader('MaterialIcons')`로는 이 환경에서 등록이 적용되지 않음 | 카드의 빈 동그라미/체크 아이콘 | 위젯 테스트 렌더러의 아이콘 글꼴 미등록 + 1080x2000 특이 케이스 | 아이콘 폰트를 자산으로 넣고 `dart:ui`의 `loadFontFromList`로 등록, 캡처는 물리 1080x2001로 1px 키워 회피(앱 코드·문구·숫자는 그대로) |
| 2026-12-09 17:40 (KST) | `flutter test test/golden_test.dart` → 종료 코드 0, “All tests passed!”(1건). 캡처 3장 확인: 한글·아이콘 정상, 상단 숫자 2 → 1 → 2, `ac1-initial.png`와 `ac2-undone.png`는 동일 파일(MD5 `ce4379d8…`) | AC1·AC2·AC3 화면 일치 | 없음 | 증거를 `evidence/`에 두고 README·증거 README 표기를 실제 값으로 갱신 |
| 2026-12-09 17:40 (KST) | `PROMPT_COMPARISON.md`의 A/B 응답 칸 | 두 대화의 실제 응답 비교 | 아직 대화를 열지 않음(사용자가 직접 해야 하는 항목) | 사용자가 수업 AI 도구에서 A/B를 실행한 뒤 관찰 칸을 채움 → 2026-12-09 18:20 행에서 채움 |
| 2026-12-09 18:20 (KST) | `PROMPT_COMPARISON.md`의 A/B 응답 칸 | 서로 독립된 두 대화의 실제 응답 비교 | 응답·평가 칸을 실제 응답 원문으로 채움(Pickle(돕는 비서), 2026-12-09, 모델 표시명 미표기). 두 응답 모두 `flutter analyze`·`flutter test`를 실행하지 않았다고 밝힘 | **A/B 응답 기록 완료** — `PROMPT_COMPARISON.md` 참고. 다만 두 응답 모두 analyze/test를 실행하지 않았으므로 **응답 품질 비교이고 실행 결과 검증은 아님**. 남은 미확인 항목은 실기기 화면 |

## 다음 작업을 위한 인계

- 완료한 AC: AC1·AC2·AC3(위젯 테스트로 화면 확인, 남은 수 2→1→2), AC4(계산값을 getter로만 둠), AC5(문서 이름이 실제 코드와 일치), AC7(같은 `TaskPage`의 캡처 3장 + analyze 출력).
- 아직 미확인 또는 실패한 AC: AC6의 **실행 결과** — A/B 응답은 2026-12-09에 기록 완료했고(`PROMPT_COMPARISON.md`), 두 응답 모두 analyze/test를 실행하지 않아 응답 품질 비교이고 실행 검증은 아니다. 남은 미확인 항목은 실기기 화면이다.
- 선택한 상태 소유자와 근거: `_TaskPageState`. 화면 하나에 상태 하나, `setState`로만 갱신, 외부 패키지 없음.
- 증거 파일과 분석 결과 위치: `week5/evidence/ac1-initial.png`, `ac2-done.png`, `ac2-undone.png`(위젯 테스트 렌더링 캡처, 1080x2001), 분석 결과는 `week5/README.md` 5번과 이 문서의 “실패와 갱신” 표.
- 다음 한 행동: 실기기 화면이 필요하면 `flutter run` 후 같은 순서(초기 → 첫 항목 완료 → 취소)로 캡처해 `evidence/`의 같은 파일명을 교체한다. (`PROMPT_COMPARISON.md`의 A/B 응답은 2026-12-09에 채웠다.)
