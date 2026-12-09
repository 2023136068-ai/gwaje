# 중간평가 준비표

범위: 1~7주차. 객관식 25문항 + 주관식 5문항, 총 30문항·30점(7주차 과제 안내 기준).
아래 질문은 복습 예시이며 실제 출제 문항·세부 배점을 뜻하지 않습니다.

작성일: 2026-12-09. 점검 근거는 **개인 저장소 `2023136068-ai/gwaje`의 main 트리에서 실제로 확인한 파일**입니다(2026-12-09 확인: `week2/`~`week6/` 폴더가 있고, `week7/`은 이번 제출로 새로 생김, 1주차 폴더도 없음. 5·6주차는 코드·문서에 더해 analyze·테스트 결과와 캡처가 저장소에 함께 들어와 있음).

| 주차 | 복습할 내용 | 스스로 설명·적용할 질문 | 현재 상태 | 보완 행동·자료 위치 | 확인 계획 |
| --- | --- | --- | --- | --- | --- |
| 1 | 강의·AI 협업·도구 선택 | AI 제안을 검토해야 하는 이유는? | **보완 필요** — 저장소에 1주차 제출물이 없어 당시 기록으로 되짚을 근거가 없음 | 1주차 기초내용을 다시 읽고 "AI 제안을 그대로 쓰면 안 되는 이유"를 내 앱 사례(자동 감지 제외, 결제 연동 거절)로 3줄 정리 | 12/10(목) 30분, `week7/review-handoff.md`의 채택·거절 표를 예로 삼아 설명해 보기 |
| 2 | 환경·진단·실행·Git | doctor 성공과 앱 실행 성공은 어떻게 다른가? | **예제 적용 가능** — `week2/evidence/first_run.png`로 실행 성공이 남아 있고 `lib/main.dart`에 `Text('Hello, Flutter!')` | `week2/README.md` 1장의 doctor 출력 캡처가 "(직접 채우기)"로 비어 있음 → 캡처 보완. analyze 기록은 없음 | 12/11(금) `flutter doctor -v` 출력 캡처를 `week2/evidence/`에 추가하고 doctor와 run의 차이를 말로 설명 |
| 3 | 요구사항·제약·객체지향 | 기능 요구와 완료조건은 어떻게 연결되는가? | **예제 적용 가능** — `week3/lib/study_goal_app.dart`의 `StudyGoal`(제목 trim, `toggle()`)·빈 값/20자 검증, `evidence/AC1~AC3.png`, `test/study_goal_test.dart` | analyze 결과 기록이 README에 없음. `week3/lib/tmp_test.txt`가 남아 있음(다른 주차 폴더는 이번에 수정하지 않고 기록만) | 12/11(금) AC1~AC3을 "요구 → 함수 → 확인"으로 다시 표로 만들고, `tmp_test.txt` 정리 여부는 별도로 판단 |
| 4 | 위젯·레이아웃·패턴 | 화면에 맞는 위젯을 어떤 기준으로 고르는가? | **예제 적용 가능** — `week4/lib/main.dart`의 `ProfileDashboardScreen`(ListView·Row·Column·AppBar), `evidence/AC1~AC3.png`, README 2·3장의 위젯 선택표·공식 문서 근거표 | `week4/README.md` 5장 "🔍 정적 분석 결과"가 제목만 있고 내용이 비어 있음 → analyze 결과를 채워야 함 | 12/12(토) 실버 모드 2×2 격자에 `GridView`와 `Column`+`Row` 중 무엇을 쓸지 4주차 근거표 방식으로 한 줄 결정문 작성 |
| 5 | 상태·이벤트·요청 설계 | 사용자 행동 뒤 무엇이 바뀌고 다시 그려지는가? | **예제 적용 가능** — `week5/lib/main.dart`의 `_done`·`_remaining` getter·`_toggleDone`이 `STATE_CONTEXT_MAP.md`와 일치하고, 화면 증거 3장(`evidence/ac1-initial.png`, `ac2-done.png`, `ac2-undone.png`)·analyze 결과(종료 코드 1 — 오류 0·경고 0·정보 2, 모두 SDK 3.50.2의 `material.dart` deprecation 안내)·골든 테스트(종료 코드 0, "All tests passed!")가 README 5장에 기록돼 있음. 캡처는 위젯 테스트 렌더링 캡처다(에뮬레이터 아님) | A/B 응답은 2026-12-09 `PROMPT_COMPARISON.md`에 기록 완료(두 응답 모두 analyze/test 미실행이라 실행 검증은 아님). 남은 빈칸은 실기기 화면 하나 → 같은 순서(초기 → 완료 → 취소)로 폰에서 캡처해 같은 파일명으로 교체 | 12/12(토)~12/13(일) `PROMPT_COMPARISON.md`의 A/B 기록을 다시 읽고 두 응답의 차이를 말로 설명하기, 2 → 1 → 2 캡처를 실기기로 다시 찍을지 정하기 |
| 6 | 비동기·도구 계약·프롬프트 | Future와 Stream, 로딩과 실패를 어떻게 구분하는가? | **예제 적용 가능** — `week6/`에 공지 앱 코드(`lib/main.dart`)·문서(`README.md`, `ac_check.md`, `tool_contract.md`, `learning.md`, `prompt_comparison.md`)·테스트 2개·캡처 6장(`evidence/ac1_initial.png`~`ac5_retry.png`, `ac5_single.png`)이 있음. `flutter test` 종료 코드 0 — 9개 전부 통과(제공 3 + golden 6), `flutter analyze` 종료 코드 1 — 오류 0·경고 0·정보 3(같은 SDK deprecation), `--no-fatal-infos`는 종료 코드 0 | 남은 빈칸은 실기기·에뮬레이터 화면(요청 A/B 응답은 2026-12-09 기록 완료) → `cd week6 && flutter run`으로 상태별 화면을 찍어 `evidence/`에 추가 | 12/13(일) `ac_check.md`의 AC1~AC5를 "상태 → 화면 → 테스트"로 말로 설명하고, 실기기 캡처부터 채우기 |
| 7 | 앱 기획·컨텍스트 엔지니어링 | 다음 작업에 어떤 자료를 왜 전달하는가? | **설명 가능** — `week7/proposal.md`(MVP·제약·AC), `context-pack.md`(다섯 항목·자료표), `review-handoff.md`(채택·거절 이유), 이 문서 | TTS 패키지·가격·상단 높이 미정 | 12/14(월) `context-pack.md`의 자료표를 보지 않고 "10주차에 무엇을 왜 넘기는지" 1분 말하기 |

## 저장소에서 실제로 확인한 근거

| 주차 | 저장소에 있는 것 | 비어 있거나 확인하지 못한 것 |
| --- | --- | --- |
| 1 | 없음 | 제출물 전체 (수업 자료만 보관) |
| 2 | `week2/lib/main.dart`, `week2/evidence/first_run.png`, README(실행·Git 기록) | `flutter doctor -v` 출력 캡처, analyze 기록 |
| 3 | `week3/lib/study_goal_app.dart`, `test/study_goal_test.dart`, `evidence/AC1~AC3.png`, README | analyze 결과 기록, `lib/tmp_test.txt` 정리 |
| 4 | `week4/lib/main.dart`, `evidence/AC1~AC3.png`, README 2·3장 | README 5장 analyze 결과(제목만 있음) |
| 5 | `week5/lib/main.dart`, `STATE_CONTEXT_MAP.md`, `CONTEXT_PACKET.md`, `PROMPT_COMPARISON.md`, `test/golden_test.dart`, `evidence/` 캡처 3장(`ac1-initial.png`, `ac2-done.png`, `ac2-undone.png`), README 5장의 analyze·테스트 결과 | 실기기 캡처(A/B 응답은 2026-12-09 기록 완료) |
| 6 | `week6/` — 공지 앱 코드(`lib/main.dart`), 테스트 2개(`notice_test.dart`, `golden_test.dart`), 문서(`README.md`, `ac_check.md`, `tool_contract.md`, `learning.md`, `prompt_comparison.md`), `evidence/` 캡처 6장과 analyze·test 로그·종료 코드 | 실기기·에뮬레이터 화면(A/B 응답은 2026-12-09 기록 완료) |
| 7 | 이번 제출: `proposal.md`, `context-pack.md`, `review-handoff.md`, `midterm-plan.md`, `README.md` | 앱 구현·실행(계획 단계이므로 해당 없음) |

## 주차별 빈칸과 그 의미

1. **analyze 결과가 3개 주차(2·3·4)에서 비어 있습니다.** 5주차(종료 코드 1 — 오류 0·정보 2)와 6주차(종료 코드 1 — 오류 0·정보 3)는 README와 `evidence/`의 로그에 원문이 남아 있지만, 2·3·4주차는 analyze 출력이 없습니다. 코드가 있다는 사실과 "정적 분석을 통과했다"는 사실은 다릅니다.
2. **화면 증거는 2~6주차에 모두 있습니다.** 다만 5·6주차 캡처는 위젯 테스트 렌더링 캡처(에뮬레이터·실기기 아님)이므로, 기기에서 실행한 화면은 아직 확인하지 않았습니다.
3. **6주차는 저장소에 있습니다.** `week6/`에 코드·문서·테스트 9개 통과 기록·캡처 6장이 있어 제출물 위치를 모르는 상태가 아닙니다. 남은 것은 실기기 캡처입니다.
4. **1주차 기록이 없습니다.** 개념은 다시 읽으면 되지만 "내가 그때 무엇을 제출했는지"는 확인할 수 없습니다.
5. **5·6주차 요청 A/B 응답은 2026-12-09에 기록했습니다.** `PROMPT_COMPARISON.md`·`prompt_comparison.md`에 두 대화의 응답 원문 발췌·평가표·선택 이유를 넣었습니다. 다만 두 응답 모두 analyze·test를 실행하지 않고 받은 답변이라 **응답 품질 비교이고 실행 결과 검증은 아니며**, AC 칸은 `미검증`으로 남아 있습니다.

## 가장 먼저 보완할 두 항목과 이유

1. **2~4주차 analyze 결과 채우기** — 중간평가 범위(1~7주차)에서 코드는 있는데 정적 분석 기록이 없는 곳이 2·3·4주차 세 곳입니다. 5·6주차에 쓴 명령과 표기(`flutter analyze`, 종료 코드·오류/경고/정보 수, 원문 붙이기)를 그대로 쓰면 한자리에서 끝낼 수 있습니다.
2. **5·6주차 실기기 캡처** — 코드·테스트·위젯 렌더링 캡처에 A/B 응답 기록까지 갖춰졌고, 남은 것은 기기 화면입니다. 같은 순서로 `flutter run` 화면을 찍으면 되므로 10주차 구현 전에 한 번 해 두면 같은 빈칸이 반복되지 않습니다.

## 학습 일정 (스스로 정한 계획)

시험 시각·장소는 아직 공지 전입니다. 공지가 오면 이 계획의 날짜만 옮깁니다.

| 날짜 | 할 일 |
| --- | --- |
| 12/10(목) | 1주차 개념 정리(AI 제안 검토 이유) + 5주차 README 5장의 analyze·테스트 결과 다시 읽기 |
| 12/11(금) | 2·3주차 보완(doctor 캡처, AC-요구 연결표), `flutter analyze` 실행해 출력 보관 |
| 12/12(토) | 4주차 analyze 결과 채우기 + 5주차 `PROMPT_COMPARISON.md`의 A/B 기록 다시 읽기 |
| 12/13(일) | 6주차 `ac_check.md`로 AC1~AC5 복습 + 실기기 캡처 채우기 |
| 12/14(월) | 7주차 컨텍스트 설명 연습(1분 말하기), 채택·거절 표로 복습 |
| 12/15(화) | 객관식 대비: 주차별 용어(위젯 범주, setState, Future/Stream, MoSCoW, AC) 카드 만들기 |
| 12/16(수) | 전체 30문항 형식으로 자체 점검(직접 만든 문제 10개 + 틀린 개념 재확인) |
