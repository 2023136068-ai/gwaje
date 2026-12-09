# 중간평가 준비표

범위: 1~7주차. 객관식 25문항 + 주관식 5문항, 총 30문항·30점(7주차 과제 안내 기준).
아래 질문은 복습 예시이며 실제 출제 문항·세부 배점을 뜻하지 않습니다.

작성일: 2026-12-09. 점검 근거는 **개인 저장소 `2023136068-ai/gwaje`의 main 트리에서 실제로 확인한 파일**입니다(2026-12-09 확인: `week2/`~`week6/` 폴더가 있고, `week7/`은 이번 제출로 새로 생김, 1주차 폴더도 없음). 2~6주차는 **모두 `flutter analyze`를 실제로 실행해 결과를 문서와 `evidence/` 로그로 남겼습니다**(2026-12-09, Flutter 3.50.2 / Dart 3.14.2, Linux 컨테이너). 5·6주차는 `flutter test` 결과와 위젯 렌더링 캡처도 함께 저장소에 들어와 있습니다.

## 주차별 analyze 결과 (2026-12-09 실행)

| 주차 | 실행 명령 | 종료 코드 | 결과 | 원문 위치 |
| --- | --- | --- | --- | --- |
| 2 | `flutter analyze` | 1 | error 0 / warning 1(`flutter_lints` include 미해석) / info 1(`material.dart` deprecation) | `week2/README.md` 5장, `week2/evidence/analyze.txt`·`analyze-exit.txt` |
| 3 | `flutter analyze` → `flutter test` | analyze 1, test 0 | error 0 / warning 1 / info 2, 테스트 3건 통과 | `week3/README.md` 5장, `week3/evidence/analyze.txt`·`analyze-exit.txt`·`test.txt`·`test-exit.txt`(수정 전 로그도 `*-before-fix.txt`로 보존) |
| 4 | `flutter analyze` | 1 | error 0 / warning 0 / info 2 | `week4/README.md` 5장, `week4/evidence/analyze.txt`·`analyze-exit.txt` |
| 5 | `flutter analyze` → `flutter test` | analyze 1, test 0 | error 0 / warning 0 / info 2, 골든 테스트 통과 | `week5/README.md` 5장 |
| 6 | `flutter analyze` → `flutter test` | analyze 1, test 0 | error 0 / warning 0 / info 3, 테스트 9건 통과 | `week6/README.md` 5장, `week6/evidence/analyze.txt`·`analyze-exit.txt`·`test.txt`·`test-exit.txt` |

info는 다섯 주차 모두 이 SDK가 `package:flutter/material.dart`를 deprecated로 표시해서 나온 안내이고, warning은 2·3주차 `analysis_options.yaml`이 include한 `package:flutter_lints/flutter.yaml`을 찾지 못한 1건씩입니다. 코드 오류(error)는 0건입니다. 3주차는 이전에 error 2건(테스트의 `StudyGoal` 미정의)이 있었고, 2026-12-09 커밋 `916a778`(`fix: correct week3 test import and record verify results`)로 import를 고쳐 해소했습니다.

| 주차 | 복습할 내용 | 스스로 설명·적용할 질문 | 현재 상태 | 보완 행동·자료 위치 | 확인 계획 |
| --- | --- | --- | --- | --- | --- |
| 1 | 강의·AI 협업·도구 선택 | AI 제안을 검토해야 하는 이유는? | **보완 필요** — 저장소에 1주차 제출물이 없어 당시 기록으로 되짚을 근거가 없음 | 1주차 기초내용을 다시 읽고 "AI 제안을 그대로 쓰면 안 되는 이유"를 내 앱 사례(자동 감지 제외, 결제 연동 거절)로 3줄 정리 | 12/10(목) 30분, `week7/review-handoff.md`의 채택·거절 표를 예로 삼아 설명해 보기 |
| 2 | 환경·진단·실행·Git | doctor 성공과 앱 실행 성공은 어떻게 다른가? | **예제 적용 가능** — `week2/evidence/first_run.png`로 실행 성공이 남아 있고 `lib/main.dart`에 `Text('Hello, Flutter!')`. analyze는 error 0 / warning 1(`flutter_lints` include 미해석) / info 1(`material.dart` deprecation), 종료 코드 1로 기록됨 | `week2/README.md` 1장의 doctor 출력 캡처가 "(직접 채우기)"로 비어 있음 → 캡처 1장 보완 | 12/11(금) `flutter doctor -v` 출력 캡처를 `week2/evidence/`에 추가하고 doctor와 run의 차이를 말로 설명 |
| 3 | 요구사항·제약·객체지향 | 기능 요구와 완료조건은 어떻게 연결되는가? | **예제 적용 가능** — `week3/lib/study_goal_app.dart`의 `StudyGoal`(제목 trim, `toggle()`)·빈 값/20자 검증, `evidence/AC1~AC3.png`, `test/study_goal_test.dart`. 테스트 import 오류(error 2)를 2026-12-09 커밋 `916a778`로 고쳐 analyze error 0 / warning 1 / info 2, `flutter test` 3건 전부 통과(종료 코드 0) | `week3/lib/tmp_test.txt`가 남아 있고, `lib/study_goal_app.dart`는 앱(`lib/main.dart`)이 쓰지 않는 별도 구현(테스트만 import) → 두 파일의 정리 여부를 정해야 함. 다른 주차 폴더는 이번에 수정하지 않고 기록만 함 | 12/11(금) AC1~AC3을 "요구 → 함수 → 확인"으로 다시 표로 만들고, `tmp_test.txt` 정리 여부는 별도로 판단 |
| 4 | 위젯·레이아웃·패턴 | 화면에 맞는 위젯을 어떤 기준으로 고르는가? | **예제 적용 가능** — `week4/lib/main.dart`의 `ProfileDashboardScreen`(ListView·Row·Column·AppBar), `evidence/AC1~AC3.png`, README 2·3장의 위젯 선택표·공식 문서 근거표. analyze는 error 0 / warning 0 / info 2, 종료 코드 1로 기록됨 | 남은 빈칸 없음 — README 5장에 analyze 결과 표와 원문(`evidence/analyze.txt`·`analyze-exit.txt`)이 채워져 있음 | 12/12(토) 실버 모드 2×2 격자에 `GridView`와 `Column`+`Row` 중 무엇을 쓸지 4주차 근거표 방식으로 한 줄 결정문 작성 |
| 5 | 상태·이벤트·요청 설계 | 사용자 행동 뒤 무엇이 바뀌고 다시 그려지는가? | **예제 적용 가능** — `week5/lib/main.dart`의 `_done`·`_remaining` getter·`_toggleDone`이 `STATE_CONTEXT_MAP.md`와 일치하고, 화면 증거 3장(`evidence/ac1-initial.png`, `ac2-done.png`, `ac2-undone.png`)·analyze 결과(종료 코드 1 — 오류 0·경고 0·정보 2, 모두 SDK 3.50.2의 `material.dart` deprecation 안내)·골든 테스트(종료 코드 0, "All tests passed!")가 README 5장에 기록돼 있음. 캡처는 위젯 테스트 렌더링 캡처다(에뮬레이터 아님) | A/B 응답은 2026-12-09 `PROMPT_COMPARISON.md`에 기록 완료(두 응답 모두 analyze/test 미실행이라 실행 검증은 아님). 남은 빈칸은 실기기 화면 하나 → 같은 순서(초기 → 완료 → 취소)로 폰에서 캡처해 같은 파일명으로 교체 | 12/12(토)~12/13(일) `PROMPT_COMPARISON.md`의 A/B 기록을 다시 읽고 두 응답의 차이를 말로 설명하기, 2 → 1 → 2 캡처를 실기기로 다시 찍을지 정하기 |
| 6 | 비동기·도구 계약·프롬프트 | Future와 Stream, 로딩과 실패를 어떻게 구분하는가? | **예제 적용 가능** — `week6/`에 공지 앱 코드(`lib/main.dart`)·문서(`README.md`, `ac_check.md`, `tool_contract.md`, `learning.md`, `prompt_comparison.md`)·테스트 2개·캡처 6장(`evidence/ac1_initial.png`~`ac5_retry.png`, `ac5_single.png`)이 있음. `flutter test` 종료 코드 0 — 9개 전부 통과(제공 3 + golden 6), `flutter analyze` 종료 코드 1 — 오류 0·경고 0·정보 3(같은 SDK deprecation), `--no-fatal-infos`는 종료 코드 0 | 남은 빈칸은 실기기·에뮬레이터 화면(요청 A/B 응답은 2026-12-09 기록 완료) → `cd week6 && flutter run`으로 상태별 화면을 찍어 `evidence/`에 추가 | 12/13(일) `ac_check.md`의 AC1~AC5를 "상태 → 화면 → 테스트"로 말로 설명하고, 실기기 캡처부터 채우기 |
| 7 | 앱 기획·컨텍스트 엔지니어링 | 다음 작업에 어떤 자료를 왜 전달하는가? | **설명 가능** — `week7/proposal.md`(MVP·제약·AC), `context-pack.md`(다섯 항목·자료표), `review-handoff.md`(채택·거절 이유), 이 문서 | TTS 패키지·상단 높이 미정 | 12/14(월) `context-pack.md`의 자료표를 보지 않고 "10주차에 무엇을 왜 넘기는지" 1분 말하기 |

## 저장소에서 실제로 확인한 근거

| 주차 | 저장소에 있는 것 | 비어 있거나 확인하지 못한 것 |
| --- | --- | --- |
| 1 | 없음 | 제출물 전체 (수업 자료만 보관) |
| 2 | `week2/lib/main.dart`, `week2/evidence/first_run.png`, README(실행·Git 기록), README 5장의 analyze 결과(error 0·warning 1·info 1, 종료 코드 1)와 `evidence/analyze.txt`·`analyze-exit.txt`·`pub-get*`·`environment.txt` 로그 | `flutter doctor -v` 출력 캡처(README 1장이 "(직접 채우기)") |
| 3 | `week3/lib/study_goal_app.dart`, `test/study_goal_test.dart`, `evidence/AC1~AC3.png`, README, README 5장의 analyze·테스트 결과(error 0·warning 1·info 2, 테스트 3건 통과)와 `evidence/analyze*.txt`·`test*.txt` 로그(수정 전 로그 포함) | `lib/tmp_test.txt`, 앱이 쓰지 않는 `lib/study_goal_app.dart`의 정리 여부 |
| 4 | `week4/lib/main.dart`, `evidence/AC1~AC3.png`, README 2·3장, README 5장의 analyze 결과(error 0·warning 0·info 2)와 `evidence/analyze.txt`·`analyze-exit.txt` | 없음 — analyze 결과와 화면 증거 모두 저장소에 있음 |
| 5 | `week5/lib/main.dart`, `STATE_CONTEXT_MAP.md`, `CONTEXT_PACKET.md`, `PROMPT_COMPARISON.md`, `test/golden_test.dart`, `evidence/` 캡처 3장(`ac1-initial.png`, `ac2-done.png`, `ac2-undone.png`), README 5장의 analyze·테스트 결과 | 실기기 캡처(A/B 응답은 2026-12-09 기록 완료) |
| 6 | `week6/` — 공지 앱 코드(`lib/main.dart`), 테스트 2개(`notice_test.dart`, `golden_test.dart`), 문서(`README.md`, `ac_check.md`, `tool_contract.md`, `learning.md`, `prompt_comparison.md`), `evidence/` 캡처 6장과 analyze·test 로그·종료 코드 | 실기기·에뮬레이터 화면(A/B 응답은 2026-12-09 기록 완료) |
| 7 | 이번 제출: `proposal.md`, `context-pack.md`, `review-handoff.md`, `midterm-plan.md`, `README.md` | 앱 구현·실행(계획 단계이므로 해당 없음) |

## 주차별 빈칸과 그 의미

**analyze는 이제 어느 주차에도 빈칸이 아닙니다.** 2~6주차를 2026-12-09에 실제로 실행해 출력·종료 코드·원문 위치를 위 "주차별 analyze 결과" 표와 각 주차 README 5장, `week2~6/evidence/`의 로그로 남겼습니다. error는 다섯 주차 모두 0건이고, 남은 warning 2건은 2·3주차의 `flutter_lints` include 미해석, info는 모두 이 SDK의 `material.dart` deprecation 안내입니다. 3주차는 테스트 import 오류(error 2)를 커밋 `916a778`로 고쳐 `flutter test` 3건이 통과했습니다.

그래서 지금 실제로 남은 빈칸은 다음 다섯 가지입니다.

1. **① 5·6주차 실기기/에뮬레이터 캡처가 없습니다.** 5주차 캡처 3장·6주차 캡처 6장은 모두 위젯 테스트 렌더링 캡처라, 기기에서 앱을 실행한 화면은 아직 저장소에 없습니다.
2. **② 2주차 `flutter doctor -v` 출력 캡처가 비어 있습니다.** `week2/README.md` 1장이 "(직접 채우기)"로 남아 있어, 그 주차의 진단 근거가 문서만으로는 닫히지 않습니다.
3. **③ 3주차 `lib/tmp_test.txt`와 미사용 `lib/study_goal_app.dart`의 정리 여부가 정해지지 않았습니다.** `tmp_test.txt`("hello / world")는 남아 있고, `study_goal_app.dart`의 `StudyGoal`은 앱(`lib/main.dart`)이 아니라 테스트만 import합니다.
4. **④ 5·6주차 A/B 응답은 기록했지만 실행 검증은 아닙니다.** `PROMPT_COMPARISON.md`·`prompt_comparison.md`에 두 응답 원문 발췌·평가표·선택 이유를 2026-12-09에 넣었지만, 두 응답 모두 analyze·test를 실행하지 않고 받은 답변이라 응답 품질 비교이고 AC 칸은 `미검증`입니다.
5. **⑤ 10주차 이후 구현은 착수됨(week10~13).** 2026-12-09에 `week10/`~`week13/`로 카페 키오스크 화면·120초 제한시간·금액 계산 단위 테스트·기록을 만들었습니다(테스트 31개 통과 — 카페 화면으로 재설계한 뒤 기준). 이 7주차 문서는 기획까지입니다. 남은 것은 실기기·27인치 캡처, 시니어 관찰 0명, TTS·대면 창구·결제 안내, 실버 모드 1열 스크롤 부담 확인입니다. (김치찌개·돈까스 가격 확정은 카페 메뉴 6개·가격으로 해소됨)
6. **1주차 제출물은 여전히 저장소에 없습니다.** 개념은 다시 읽으면 되지만 "그때 무엇을 제출했는지"는 확인할 수 없습니다.

## 가장 먼저 보완할 두 항목과 이유

1. **5·6주차 실기기 캡처 (12/13(일))** — 코드·테스트(5주차 골든, 6주차 9건)·위젯 렌더링 캡처·A/B 응답 기록까지 갖춰졌고, 남은 것은 기기 화면뿐입니다. `cd week5 && flutter run`, `cd week6 && flutter run`으로 같은 순서(초기 → 완료 → 취소 / 상태별 5장)를 찍으면 되므로, 10주차 구현을 시작하기 전에 한 번 해 두면 같은 빈칸이 다음 주차로 이어지지 않습니다.
2. **2주차 `flutter doctor -v` 캡처 (12/11(금))** — 중간평가 범위(1~7주차)에서 문서가 "(직접 채우기)"로 열려 있는 곳이 여기 한 곳입니다. `flutter doctor -v` 출력 전체가 보이는 캡처 1장이면 닫히고, 2주차 학습기록의 관찰(Android toolchain 동의, `pub.dev` 소켓 오류)·원인(미러 설정)·결과(`flutter run -d chrome` 성공)를 화면과 서로 맞춰 볼 수 있습니다.

## 학습 일정 (스스로 정한 계획)

시험 시각·장소는 아직 공지 전입니다. 공지가 오면 이 계획의 날짜만 옮깁니다.

| 날짜 | 할 일 |
| --- | --- |
| 12/10(목) | 1주차 개념 정리(AI 제안 검토 이유) + 5주차 README 5장의 analyze·테스트 결과 다시 읽기 |
| 12/11(금) | 2주차 보완(`flutter doctor -v` 캡처) + 3주차 AC-요구 연결표, `tmp_test.txt`·`study_goal_app.dart` 정리 여부 판단 |
| 12/12(토) | 4주차 위젯 선택 기준 복습(결정문 1줄) + 5주차 `PROMPT_COMPARISON.md`의 A/B 기록 다시 읽기 |
| 12/13(일) | 6주차 `ac_check.md`로 AC1~AC5 복습 + 5·6주차 실기기 캡처 채우기 |
| 12/14(월) | 7주차 컨텍스트 설명 연습(1분 말하기), 채택·거절 표로 복습 |
| 12/15(화) | 객관식 대비: 주차별 용어(위젯 범주, setState, Future/Stream, MoSCoW, AC) 카드 만들기 |
| 12/16(수) | 전체 30문항 형식으로 자체 점검(직접 만든 문제 10개 + 틀린 개념 재확인) |
