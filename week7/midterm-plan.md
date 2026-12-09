# 중간평가 준비표

범위: 1~7주차. 객관식 25문항 + 주관식 5문항, 총 30문항·30점(7주차 과제 안내 기준).
아래 질문은 복습 예시이며 실제 출제 문항·세부 배점을 뜻하지 않습니다.

작성일: 2026-12-09. 점검 근거는 **개인 저장소 `2023136068-ai/gwaje`의 main 트리에서 실제로 확인한 파일**입니다(2026-12-09 확인: `week2/`~`week5/` 폴더가 있고, `week6/` 폴더는 없음, `week7/`은 이번 제출로 새로 생김, 1주차 폴더도 없음).

| 주차 | 복습할 내용 | 스스로 설명·적용할 질문 | 현재 상태 | 보완 행동·자료 위치 | 확인 계획 |
| --- | --- | --- | --- | --- | --- |
| 1 | 강의·AI 협업·도구 선택 | AI 제안을 검토해야 하는 이유는? | **보완 필요** — 저장소에 1주차 제출물이 없어 당시 기록으로 되짚을 근거가 없음 | 1주차 기초내용을 다시 읽고 "AI 제안을 그대로 쓰면 안 되는 이유"를 내 앱 사례(자동 감지 제외, 결제 연동 거절)로 3줄 정리 | 12/10(목) 30분, `week7/review-handoff.md`의 채택·거절 표를 예로 삼아 설명해 보기 |
| 2 | 환경·진단·실행·Git | doctor 성공과 앱 실행 성공은 어떻게 다른가? | **예제 적용 가능** — `week2/evidence/first_run.png`로 실행 성공이 남아 있고 `lib/main.dart`에 `Text('Hello, Flutter!')` | `week2/README.md` 1장의 doctor 출력 캡처가 "(직접 채우기)"로 비어 있음 → 캡처 보완. analyze 기록은 없음 | 12/11(금) `flutter doctor -v` 출력 캡처를 `week2/evidence/`에 추가하고 doctor와 run의 차이를 말로 설명 |
| 3 | 요구사항·제약·객체지향 | 기능 요구와 완료조건은 어떻게 연결되는가? | **예제 적용 가능** — `week3/lib/study_goal_app.dart`의 `StudyGoal`(제목 trim, `toggle()`)·빈 값/20자 검증, `evidence/AC1~AC3.png`, `test/study_goal_test.dart` | analyze 결과 기록이 README에 없음. `week3/lib/tmp_test.txt`가 남아 있음(다른 주차 폴더는 이번에 수정하지 않고 기록만) | 12/11(금) AC1~AC3을 "요구 → 함수 → 확인"으로 다시 표로 만들고, `tmp_test.txt` 정리 여부는 별도로 판단 |
| 4 | 위젯·레이아웃·패턴 | 화면에 맞는 위젯을 어떤 기준으로 고르는가? | **예제 적용 가능** — `week4/lib/main.dart`의 `ProfileDashboardScreen`(ListView·Row·Column·AppBar), `evidence/AC1~AC3.png`, README 2·3장의 위젯 선택표·공식 문서 근거표 | `week4/README.md` 5장 "🔍 정적 분석 결과"가 제목만 있고 내용이 비어 있음 → analyze 결과를 채워야 함 | 12/12(토) 실버 모드 2×2 격자에 `GridView`와 `Column`+`Row` 중 무엇을 쓸지 4주차 근거표 방식으로 한 줄 결정문 작성 |
| 5 | 상태·이벤트·요청 설계 | 사용자 행동 뒤 무엇이 바뀌고 다시 그려지는가? | **보완 필요** — `week5/lib/main.dart`의 `_done`·`_remaining` getter·`_toggleDone`은 문서(`STATE_CONTEXT_MAP.md`)와 일치하나, **화면 증거 3장과 analyze 결과가 비어 있고** `PROMPT_COMPARISON.md`의 A/B 비교가 미검증 | `week5/evidence/`에 이미지 없음, `week5/README.md` 5장에 "실행 안 함 — SDK 없음"으로 적혀 있음 → 앱을 실행해 2 → 1 → 2 캡처를 넣고 analyze 원문을 README에 기록 | 12/12(토)~12/13(일) Flutter PC에서 `cd week5 && flutter analyze && flutter run` 실행 후 캡처·출력 기록 |
| 6 | 비동기·도구 계약·프롬프트 | Future와 Stream, 로딩과 실패를 어떻게 구분하는가? | **보완 필요(미확인)** — 2026-12-09 기준 `gwaje` main과 내 GitHub 저장소 목록에 6주차 제출물이 확인되지 않음. 수업 자료의 `LoadStatus { idle, loading, success, failure }` 구조는 읽었으나 **내가 만든 코드·증거는 대조하지 못함** | 6주차 과제(공지 앱: 로딩·성공·실패·재시도, AC1~AC5, analyze 원문, 요청 A/B)를 어디에 제출했는지 확인하고, 없으면 실습 `starter_main.dart`로 다시 만들어 기록 | 12/13(일) 저장소·제출 시스템에서 6주차 위치 확인. 없으면 `week6/`로 재작성 계획을 세움 |
| 7 | 앱 기획·컨텍스트 엔지니어링 | 다음 작업에 어떤 자료를 왜 전달하는가? | **설명 가능** — `week7/proposal.md`(MVP·제약·AC), `context-pack.md`(다섯 항목·자료표), `review-handoff.md`(채택·거절 이유), 이 문서 | 사용자 최종 검토 대기. TTS 패키지·가격·상단 높이 미정 | 12/14(월) `context-pack.md`의 자료표를 보지 않고 "10주차에 무엇을 왜 넘기는지" 1분 말하기 |

## 저장소에서 실제로 확인한 근거

| 주차 | 저장소에 있는 것 | 비어 있거나 확인하지 못한 것 |
| --- | --- | --- |
| 1 | 없음 | 제출물 전체 (수업 자료만 보관) |
| 2 | `week2/lib/main.dart`, `week2/evidence/first_run.png`, README(실행·Git 기록) | `flutter doctor -v` 출력 캡처, analyze 기록 |
| 3 | `week3/lib/study_goal_app.dart`, `test/study_goal_test.dart`, `evidence/AC1~AC3.png`, README | analyze 결과 기록, `lib/tmp_test.txt` 정리 |
| 4 | `week4/lib/main.dart`, `evidence/AC1~AC3.png`, README 2·3장 | README 5장 analyze 결과(제목만 있음) |
| 5 | `week5/lib/main.dart`, `STATE_CONTEXT_MAP.md`, `CONTEXT_PACKET.md`, `PROMPT_COMPARISON.md`, `evidence/README.md` | `evidence/` 이미지 3장, analyze 결과, A/B 응답 비교 |
| 6 | (미확인) | 코드·AC 관측·analyze·화면 증거 전체 |
| 7 | 이번 제출: `proposal.md`, `context-pack.md`, `review-handoff.md`, `midterm-plan.md`, `README.md` | 앱 구현·실행(계획 단계이므로 해당 없음) |

## 미검증 항목과 그 의미

1. **analyze 결과가 4개 주차(2·3·4·5)에서 비어 있습니다.** 코드가 있다는 사실과 "정적 분석을 통과했다"는 사실은 다릅니다. 지금 상태로는 후자를 말할 수 없습니다.
2. **화면 증거가 5주차에서 비어 있습니다.** 2·3·4주차는 캡처가 있지만 5주차는 실행 자체를 하지 않았습니다.
3. **6주차 제출물 위치를 모릅니다.** 중간평가 범위에 들어가므로 가장 먼저 확인해야 할 미확인 항목입니다.
4. **1주차 기록이 없습니다.** 개념은 다시 읽으면 되지만 "내가 그때 무엇을 제출했는지"는 확인할 수 없습니다.

## 가장 먼저 보완할 두 항목과 이유

1. **6주차 제출물 위치 확인** — 중간평가 범위인데 저장소에 근거가 없는 유일한 주차이고, 로딩·성공·실패 구분(Future/Stream)은 서술형에서 설명을 요구받기 쉬운 주제입니다. 없으면 다시 만들어야 하므로 시간이 가장 많이 듭니다.
2. **5주차 화면 증거·analyze 결과 채우기** — 가장 최근에 낸 상태 기능 제출물의 빈칸이고, 값(2 → 1 → 2)이 화면에 반영되는지가 상태 주제의 핵심 증거입니다. 여기서 캡처·analyze 습관을 잡으면 10주차 구현에서 같은 빈칸이 반복되지 않습니다.

## 학습 일정 (스스로 정한 계획)

시험 시각·장소는 아직 공지받지 못했습니다(미확인). 공지가 오면 이 계획의 날짜만 옮깁니다.

| 날짜 | 할 일 |
| --- | --- |
| 12/10(목) | 1주차 개념 정리(AI 제안 검토 이유) + 5주차 README의 상태 계약 다시 읽기 |
| 12/11(금) | 2·3주차 보완(doctor 캡처, AC-요구 연결표), `flutter analyze` 실행해 출력 보관 |
| 12/12(토) | 4주차 analyze 결과 채우기 + 5주차 앱 실행·캡처 3장 |
| 12/13(일) | 6주차 제출물 확인, 없으면 `week6/` 재작성 착수 |
| 12/14(월) | 7주차 컨텍스트 설명 연습(1분 말하기), 채택·거절 표로 복습 |
| 12/15(화) | 객관식 대비: 주차별 용어(위젯 범주, setState, Future/Stream, MoSCoW, AC) 카드 만들기 |
| 12/16(수) | 전체 30문항 형식으로 자체 점검(직접 만든 문제 10개 + 틀린 개념 재확인) |
