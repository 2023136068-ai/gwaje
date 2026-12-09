# 완료·취소 기능 작업 컨텍스트

이 문서는 `week5`의 완료·취소 기능 하나를 다른 사람(또는 AI 도구)에게 넘길 때 쓰는 최소 묶음이다. 아래 이름은 모두 `week5/lib/main.dart`의 실제 코드 이름이다.

## 목표와 현재 상태

- 목표: 두 할 일의 완료·취소가 카드 표시(아이콘·버튼 문구·취소선)와 상단 남은 수에 함께 반영된다.
- 현재 상태: `week5/lib/main.dart`는 `starter_main.dart`의 `TODO(AC1)`~`TODO(AC3)`를 모두 채운 상태다. `_done = [false, false]`, `int get _remaining => _done.where((done) => !done).length`, `_toggleDone(index)`의 `setState(() { _done[index] = !_done[index]; })`가 이미 들어 있고, 화면 코드도 `_done[i]`를 읽어 아이콘·취소선·문구를 바꾼다. 즉 **코드 작성은 끝났고 실행 검증만 남았다**: 이 작업 환경에는 Flutter/Dart SDK가 없어 `flutter pub get`·`flutter analyze`·`flutter run`을 실행하지 못했다(아래 “실패와 갱신” 표 참고).
- 상태 소유자와 이유: `_TaskPageState`(화면 `TaskPage`의 `State`). 상태를 쓰는 화면이 하나뿐이고, `setState`만으로 “입력 → 상태 변경 → 화면 갱신”이 한 곳에서 끝나기 때문이다. `setState`는 콜백 안에서 상태를 바꾸면 그 `State`의 build를 예약한다는 API 계약만 사용하며(Flutter `State.setState` 문서), 외부 상태관리 패키지는 쓰지 않는다.

## 이번 작업에 필요한 자료

| 자료 | 이번 작업에 필요한 이유 | 확인한 사실 |
|---|---|---|
| `week5/lib/main.dart` | 실제 화면·상태·TODO를 확인 | 파일 하나에 `Week05App`(`MaterialApp`, `debugShowCheckedModeBanner: false`, `colorSchemeSeed: Colors.teal`), `TaskPage`, `_TaskPageState`(`_titles`, `_done`, `_remaining`, `_toggleDone`, `build`)가 모두 있다. 다른 `lib/` 파일과 `test/`는 없다. |
| `week5/STATE_CONTEXT_MAP.md` | 원본 상태와 영향 범위를 확인 | 원본은 `_done` 하나, `_remaining`은 getter로 계산, 소유자는 `_TaskPageState`, 재시작 시 초기값 복귀(메모리 상태)로 정리되어 있다. |
| Flutter `State.setState` 문서 | 갱신 알림의 API 계약을 확인 | “콜백을 즉시 동기로 호출하고, 이 `State`의 build를 예약한다. 콜백은 Future를 반환하면 안 된다.” → `_toggleDone`은 `setState` 안에서 값만 바꾸는 형태로 이 계약을 지킨다. |
| `05주차_과제.md`, `05주차_실습.md`(강의자료, 저장소 밖) | 제출물 목록·AC·검사 명령 확인 | AC1~AC7, 검사 명령 `flutter analyze`, 증거 3장 요구. 강의자료 자체는 저장소에 넣지 않는다. |

관련 없는 파일을 제외한 이유: `android/`·`ios/`·`web/`·`windows/`·`linux/`·`macos/`는 플랫폼 골격이고 `pubspec.lock`·`.metadata`·`analysis_options.yaml`은 도구 설정이라 이 기능의 상태·표시 로직을 바꾸지 않는다. 이번 주차에 만든 적 없는 `test/`는 “엉뚱한 기본 카운터 테스트”가 남는 것을 피하려고 만들지 않았다.

새 오류가 다른 파일을 가리킬 때 범위를 넓히는 기준: `flutter analyze`가 `lib/` 밖(예: `android/app/build.gradle.kts`, `pubspec.yaml`)을 가리키면 그 파일만 연다. 플랫폼 골격 파일은 이 기능의 표시 로직과 무관하므로, 빌드 설정 문제일 때만 손댄다.

## 변경 계약과 인수 조건

- 수정 범위: `lib/main.dart`의 `TODO(AC1)`~`TODO(AC3)`와 직접 관련된 표시 코드(상단 `Text`, `Card`/`ListTile`의 `leading`·`title`·`trailing`).
- 금지 범위: 새 패키지, 서버, 로그인, 영구 저장, 새 화면.
- AC1: 시작 화면에 할 일 두 개(`5주차 강의 복습`, `상태 흐름도 작성`)와 남은 수 2.
- AC2: 첫 항목 완료·취소 시 문구(`완료`↔`취소`)·아이콘(`Icons.radio_button_unchecked`↔`Icons.check_circle`)·취소선이 왕복.
- AC3: 같은 동작에서 남은 수가 2→1→2.
- AC4: 남은 수를 별도 원본으로 저장하지 않음(`_remaining`은 `_done`에서 계산하는 getter).
- 검사 명령: `flutter analyze` — 오류 0개 목표(아직 실행 못 함).
- 증거: `evidence/ac1-initial.png`, `evidence/ac2-done.png`, `evidence/ac2-undone.png` — 아직 없음.

## 실패와 갱신

| 관찰 시점 | 실제 값·화면 | 기대값 | 첫 오류·관련 코드 | 다음 행동 |
|---|---|---|---|---|
| 2026-12-09 작성 시점 | `flutter`·`dart` 명령이 이 작업 환경에 없어(`which flutter dart` 결과 없음) 실행·분석·화면 확인 모두 못 함 | 첫 화면 남은 수 2, analyze 오류 0개 | 관찰 불가 — 도구 부재(코드 오류 아님) | Flutter SDK가 설치된 PC에서 `cd week5 && flutter pub get && flutter analyze && flutter run` 순서로 확인하고 증거 3장을 `evidence/`에 저장 |
| 2026-12-09 작성 시점 | 증거 캡처 3장 미수집 — `evidence/README.md`에 자리와 확인 대상만 적어 둠 | 초기·완료·원복 화면 | 해당 없음 | 실행 후 캡처를 채우고, `PROMPT_COMPARISON.md`의 관찰 칸도 실제 대화 결과로 채움 |

## 다음 작업을 위한 인계

- 완료한 AC: AC4(계산값을 getter로만 둠), AC5(문서 이름이 실제 코드와 일치) — 코드·문서 수준. AC1~AC3은 코드로는 구현됐지만 실행 화면을 확인하지 못해 **미확인**이다.
- 아직 미확인 또는 실패한 AC: AC1·AC2·AC3(실행 화면·남은 수 2→1→2), AC6(`PROMPT_COMPARISON.md` 관찰 미실시), AC7(증거 화면 미수집).
- 선택한 상태 소유자와 근거: `_TaskPageState`. 화면 하나에 상태 하나, `setState`로만 갱신, 외부 패키지 없음.
- 증거 파일과 분석 결과 위치: `week5/evidence/`(README만 있음), `flutter analyze` 결과는 아직 없다.
- 다음 한 행동: Flutter SDK가 있는 PC에서 `cd week5 && flutter pub get && flutter analyze`를 실행해 오류 0개를 확인하고, 그 결과와 화면 캡처 3장을 이 문서의 “실패와 갱신” 표에 실제 값으로 갱신한다.
