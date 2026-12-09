# 📝 Week 03 Evidence Pack: StudyGoal 기능 요구사항 명세서

* **제출자:** 강명진 (2023136068)
* **제출일:** 2026년 9월15일
* **저장소:** https://github.com/2023136068-ai/week03_goal_lab

---

## 1. 사용자 목표와 스토리

* **기능 이름:** StudyGoal 추가·완료 전환
* **대상 사용자:** 주차별 학습 목표를 스스로 등록하고 완료 여부를 관리하고 싶은 학생
* **사용자가 해결하려는 문제:** 머릿속으로만 기억하던 학습 목표를 시각적 목록으로 관리하고, 완료한 항목을 체크하여 학습 달성도를 직관적으로 파악하고자 함
* **사용자 스토리:**
  > "학생 사용자로서, 주차별 공부 목표를 앱에 직접 등록하고 완료 시 탭하여 체크 표시로 전환하기를 원한다. 그래서 오늘 달성해야 할 목표를 놓치지 않고 명확히 확인하여 학습 효율을 높일 수 있다."

---

## 2. 기능 범위와 제약

| 항목 | 필수 내용 |
|---|---|
| **포함 범위** | 1. 텍스트 입력창을 통한 새로운 학습 목표 생성 (`_addGoal`)<br>2. 등록된 목표 항목 탭 시 완료 상태 토글 (`_toggleGoal`)<br>3. 완료된 항목에 대한 시각적 구별 처리 (취소선 및 체크박스 활성화) |
| **제외 범위** | 1. 데이터의 로컬/서버 데이터베이스 영구 저장 (앱 재시작 시 초기화 허용)<br>2. 등록된 목표의 수정 및 삭제 기능<br>3. 카테고리 분류, 날짜별 필터링 및 통계 그래프 기능 |
| **입력** | 사용자가 입력 폼(`TextField`)에 작성하는 목표 텍스트 문자열 |
| **출력** | `ListView`에 추가되는 `GoalItem` 위젯, 완료 여부(`isCompleted`) 상태값 변화 |
| **예외** | 빈 문자열 또는 공백만 입력 후 등록 시도 시 목록 추가 방지 및 스낵바 경고 메시지 출력 |
| **UI 제약** | 완료된 목표는 텍스트 취소선(`TextDecoration.lineThrough`)과 회색 톤(`Colors.grey`)을 적용해 비완료 상태와 명확히 구분 |

---

## 3. 수용조건과 완료 증거

### AC1: 정상 입력과 정상 결과
* **Given:** 사용자가 목표 입력창에 `"Flutter 3주차 실습 완료"`를 입력하고
* **When:** '추가' 버튼을 누르면
* **Then:** 목록 맨 아래에 `"Flutter 3주차 실습 완료"` 항목이 미완료 상태로 새로 추가된다.
* **실행 증거:**
  ![AC1 정상 추가](./evidence/AC1_add_goal.png)

### AC2: 빈 값 예외 처리 결과
* **Given:** 사용자가 입력창을 비워둔 상태에서
* **When:** '추가' 버튼을 누르면
* **Then:** 목표 목록에 변화가 없으며, 빈 값 등록을 방지하고 경고 메시지를 표시한다.
* **실행 증거:**
  ![AC2 빈 값 예외](./evidence/AC2_empty_input.png)

### AC3: 상태 변경 결과
* **Given:** 목록에 미완료 상태인 `"Flutter 3주차 실습 완료"` 항목이 존재할 때
* **When:** 해당 항목 또는 체크박스를 탭하면
* **Then:** 항목의 체크박스가 활성화되고 텍스트에 취소선이 적용되며 완료 상태로 바뀐다.
* **실행 증거:**
  ![AC3 상태 토글](./evidence/AC3_toggle_status.png)

---

## 4. 구현과 Git 기록

* **본인 GitHub 저장소 링크:** https://github.com/2023136068-ai/week03_goal_lab
* **커밋 메시지:** `feat: implement StudyGoal acceptance criteria`

---

## 5. 🔍 정적 분석·테스트 결과

* **실행 일시:** 2026-12-09 (KST)
* **실행 환경:** Flutter 3.50.2 (stable) / Dart 3.14.2, Linux 컨테이너
* **실행 명령:** `flutter pub get` → `flutter analyze` → `flutter test` (week3 디렉터리에서 순서대로 실행)
* **종료 코드:** `flutter pub get` **0**, `flutter analyze` **1**(남은 warning/info 때문에 1, error는 0), `flutter test` **0**
* **검출 건수:** error **0** / warning **1** / info **2** (합계 3건)

| 구분 | 위치 | 내용 |
|---|---|---|
| warning | `analysis_options.yaml:10:10` | `include_file_not_found` — `package:flutter_lints/flutter.yaml`을 찾을 수 없음 |
| info | `lib/main.dart:1:1` | `deprecated_member_use` — `package:flutter/material.dart`가 deprecated (대체: `package:material_ui/material_ui.dart`) |
| info | `lib/study_goal_app.dart:1:1` | `deprecated_member_use` — 위와 같음 |

* **테스트 결과:** `flutter test` — 3건 모두 통과(`All tests passed!`, 종료 코드 0). `test/study_goal_test.dart`의 `StudyGoal` 단정 2건과 `test/widget_test.dart`의 홈 화면 스모크 1건입니다.

* **해석**
  * `pubspec.yaml`의 SDK 제약이 `^3.13.3`이라 이 환경(Dart 3.14.2)에서 의존성 해석이 그대로 성공했습니다(`Changed 4 dependencies!`). SDK 제약 때문에 `pub get`이 실패한 주차는 없습니다.
  * 이전 기록의 error 2건(`test/study_goal_test.dart:7:20`, `17:20` — `undefined_function` `StudyGoal`)은 `StudyGoal` 클래스가 `lib/study_goal_app.dart`에 있는데 테스트가 `package:week03_goal_lab/main.dart`를 import해서 생긴 것입니다. 테스트의 import만 `package:week03_goal_lab/study_goal_app.dart`로 고쳐 해소했고, 단정문과 기대값은 손대지 않았습니다.
  * `test/widget_test.dart`는 앱과 무관한 Flutter 기본 카운터 테스트라 실패했습니다(카운터 `0`을 찾지 못함). 앱의 실제 홈(`MyApp` → `StudyGoalScreen`)이 뜨는지만 확인하는 최소 스모크 테스트로 **교체**했습니다. 삭제하지 않은 이유는, 이 주차 과제에서 “홈 화면이 정상적으로 뜬다”는 확인이 기본 카운터 테스트보다 근거로 남는 값이 있다고 판단했기 때문입니다.
  * warning은 이 주차 `pubspec.yaml`에 `flutter_lints` 의존성이 없어 `analysis_options.yaml`의 include가 해석되지 않은 것입니다(`pubspec.yaml`은 고치지 않음).
  * info는 현재 SDK가 `package:flutter/material.dart`를 deprecated로 표시하는 정상 동작입니다. 코드를 고쳐 없애지 않고 사실대로 적었습니다.
* **수정 이력:** 테스트 파일 import 오류를 2026-12-09에 수정했습니다. 근거는 커밋 `fix: correct week3 test import and record verify results`(`week3/test/study_goal_test.dart`, `week3/test/widget_test.dart` 변경 + `week3/evidence/` 로그)입니다.
* **원문 기록(수정 후):** [`evidence/analyze.txt`](./evidence/analyze.txt) · [`evidence/analyze-exit.txt`](./evidence/analyze-exit.txt) · [`evidence/test.txt`](./evidence/test.txt) · [`evidence/test-exit.txt`](./evidence/test-exit.txt)
* **원문 기록(수정 전, 보존):** [`evidence/analyze-before-fix.txt`](./evidence/analyze-before-fix.txt) · [`evidence/analyze-exit-before-fix.txt`](./evidence/analyze-exit-before-fix.txt) · [`evidence/test-before-fix.txt`](./evidence/test-before-fix.txt) · [`evidence/test-exit-before-fix.txt`](./evidence/test-exit-before-fix.txt)
* **참고:** `flutter pub get` 실행 중 `pubspec.lock`의 해석 버전만 로컬에서 갱신되었고, 코드와 `pubspec.yaml`은 수정하지 않았습니다. 실기기 화면 실행은 별도입니다.
