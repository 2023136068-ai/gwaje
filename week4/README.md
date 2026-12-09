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