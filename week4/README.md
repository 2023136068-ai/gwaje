# 📝 Week 04 Evidence Pack: 위젯 조합 모바일 화면 구현

* **제출자:** 강명진 (2023136068)
* **제출일:** 2026년 09월 24일
* **저장소:** https://github.com/2023136068-ai/week04_widget_lab

---

## 1. 모바일 화면 개요

* **화면 이름:** 프로필 & 목표 대시보드
* **화면 설명:** 상단에 프로필 정보를 보여주고, 하단에 목표 목록을 스크롤 가능하게 배치하여 버튼 클릭으로 상태를 변경할 수 있는 모바일 화면입니다.

---

## 2. 위젯 선택표

| 만들 기능 | 위젯 범주 | 선택한 위젯 | 선택 이유 |
|---|---|---|---|
| 앱 화면 기본 틀 | 구조 | `Scaffold`, `AppBar` | Material 스타일의 타이틀 바와 배경 레이아웃을 만들기 위해 사용 |
| 프로필 아이콘 및 이름 | 보여 주기 | `Icon`, `Text` | 사용자 정보와 상태를 visual 및 텍스트로 전달하기 위해 사용 |
| 프로필 상자 정렬 | 배치 | `Row`, `Column` | 아이콘과 텍스트를 가로(`Row`) 및 세로(`Column`)로 배치하기 위해 사용 |
| 목표 목록 스크롤 | 배치 | `ListView.builder` | 여러 개의 목표 아이템을 화면에 맞게 스크롤 가능하도록 만들기 위해 사용 |
| 완료 상태 토글 버튼 | 동작 | `ElevatedButton` | 클릭 시 목표의 완료 상태를 즉시 변경하기 위해 사용 |

---

## 3. 결정 근거표

| 공식 문서 위치 | 직접 확인한 내용 | 현재 화면에 적용한 이유 |
|---|---|---|
| `docs.flutter.dev/ui/widgets/layout` | `Column`과 `Row`는 `children` 배열을 받아 주축 및 교차축 방향으로 정렬함 | 프로필 영역에서 아이콘과 이름 텍스트를 세로/가로로 정렬하기 위해 사용 |
| `api.flutter.dev/flutter/widgets/ListView-class.html` | `ListView.builder`는 목록 항목을 화면에 표시될 때 지연 생성함 | 목표 개수가 늘어나도 효율적으로 스크롤을 처리하기 위해 적용 |
| `api.flutter.dev/flutter/material/Scaffold-class.html` | Material Design 시각적 레이아웃의 기본 구조를 제공함 | 앱 상단 타이틀 바와 전체 영역 구성을 위해 적용 |

---

## 4. 수용조건과 완료 증거 (AC1~AC3)

### AC1: 기본 레이아웃 및 보여 주기 위젯 정상 표시
![AC1 화면](./evidence/AC1_layout_display.png)

### AC2: 배치 위젯을 통한 정렬 및 스크롤
![AC2 화면](./evidence/AC2_layout_scroll.png)

### AC3: 동작 위젯 클릭 및 상태 반영
![AC3 화면](./evidence/AC3_action_state.png)

---

## 5. `flutter analyze` 결과 및 Git 기록

### 🔍 정적 분석 결과

* **실행 일시:** 2026-12-09 (KST)
* **실행 환경:** Flutter 3.50.2 (stable) / Dart 3.14.2, Linux 컨테이너
* **실행 명령:** `flutter pub get` → `flutter analyze` (week4 디렉터리에서 순서대로 실행)
* **종료 코드:** `flutter pub get` **0**, `flutter analyze` **1**
* **검출 건수:** error **0** / warning **0** / info **2** (합계 2건)

| 구분 | 위치 | 내용 |
|---|---|---|
| info | `lib/main.dart:1:1` | `deprecated_member_use` — `package:flutter/material.dart`가 deprecated (대체: `package:material_ui/material_ui.dart`) |
| info | `test/widget_test.dart:8:1` | `deprecated_member_use` — 위와 같음 |

* **해석**
  * `pubspec.yaml`의 SDK 제약이 `^3.13.3`이라 이 환경(Dart 3.14.2)에서 의존성 해석이 그대로 성공했습니다(`Changed 4 dependencies!`). SDK 제약 때문에 `pub get`이 실패한 주차는 없습니다.
  * error와 warning은 0건입니다. 이 주차는 `flutter_lints` 의존성이 살아 있어 `analysis_options.yaml`의 include도 정상 해석되었습니다.
  * info 2건은 현재 SDK가 `package:flutter/material.dart`를 deprecated로 표시하는 정상 동작입니다. 코드를 고쳐 없애지 않고 사실대로 적었습니다(코드 수정 없음).
* **원문 기록:** [`evidence/analyze.txt`](./evidence/analyze.txt) · [`evidence/analyze-exit.txt`](./evidence/analyze-exit.txt) · [`evidence/pub-get.txt`](./evidence/pub-get.txt) · [`evidence/pub-get-exit.txt`](./evidence/pub-get-exit.txt) · [`evidence/environment.txt`](./evidence/environment.txt)
* **Git 기록:** 이 분석 결과는 `docs: add flutter analyze results for week2-week4` 커밋으로 `week2`~`week4`에 함께 추가했습니다.
* **참고:** `flutter pub get` 실행 중 `pubspec.lock`의 해석 버전만 로컬에서 갱신되었고, 코드와 `pubspec.yaml`은 수정하지 않았습니다. 실기기 화면 실행은 별도입니다.
