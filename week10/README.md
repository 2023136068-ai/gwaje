# 🥢 Week 10: PRD와 첫 화면 구현 — SilverMode Kiosk

- **제출자:** 2023136068 강명진
- **저장소:** https://github.com/2023136068-ai/gwaje (`week10/`)
- **주제:** 음식점 키오스크의 '어르신 쉬운 화면(실버 모드)' — 고령층이 큰 글씨·4개 메뉴로 주문을 끝내고, 어려우면 직원 도움으로 이어지게 하는 Flutter 앱
- **10주차 결과:** 실버 모드 첫 화면 1개 구현 + PRD + 확인 기록 + 위젯 테스트 14개 통과 + 화면 캡처 4장
- **12주차 추가:** 무입력 120초 제한시간(남은 시간 표시·10초 전 안내·0초 처음 화면 복귀) 구현 → 테스트 21개 통과(지금은 25개), 캡처 6장
- **13주차 추가:** 선택 요약의 금액 계산을 순수 함수 `lib/models/order_total.dart`의 `totalPrice()`로 분리하고 **단위 테스트 4건** 추가 → 테스트 **25개** 통과(위젯 19 + 단위 4 + 캡처 2). 화면 동작·문구·캡처는 그대로다(캡처 비교 2건 통과)

## 1. 산출물

| 파일 | 내용 |
| --- | --- |
| [`docs/PRD.md`](docs/PRD.md) | 사용자·문제·핵심 가치·Must 기능 6개·첫 화면 요구(R1~R6)·완료 기준(AC1~AC4)·근거 구분(사실/가정/미정)·확인 범위 |
| [`docs/first-screen.md`](docs/first-screen.md) | 화면 구상(정보·조작·반응), PRD 요구 → 위젯 매핑, 구현 범위/미구현, AC별 기대·실제 결과, analyze/test 결과, 검증의 한계, 12주차 갱신·다음 작업 |
| `lib/main.dart` | 앱 진입점(`SilverModeApp`) — 한글 폰트, 첫 화면 `KioskScreen` |
| `lib/screens/kiosk_screen.dart` | 실버 모드 첫 화면 전체(모드 전환·메뉴 4칸·선택 요약·수량·직원 도움 요청) |
| `lib/widgets/menu_card.dart` | 메뉴 카드 위젯(두 모드 공유) |
| `lib/models/menu_item.dart` | 메뉴 모델·가격 표기·대표 메뉴 4개 상수 |
| `lib/models/order_total.dart` | 금액 계산 순수 함수 `totalPrice(item, quantity)` (13주차 추가 — 화면·타이머를 읽지 않는 함수) |
| `lib/theme/kiosk_style.dart` | 실버/일반 모드의 색·글자 크기·여백 상수(색·크기를 한 파일에서만 정의) |
| `test/widget_test.dart` | 위젯 테스트 19건 (AC1~AC4 13건 + 12주차 AC5 제한시간 6건, 글자 크기 24pt 이상, 대비 7:1 이상, 가격 표기) |
| `test/unit/order_total_test.dart` | **단위 테스트 4건** (13주차 추가, AAA 주석) — 화면을 띄우지 않고 `totalPrice()`의 반환값만 비교 |
| `test/golden_test.dart` | 화면 캡처 6장을 만들고 비교하는 테스트 2건 |
| `evidence/ac1_initial.png` … `ac5_reset.png` | **위젯 테스트 렌더링 캡처** 6장 (에뮬레이터·실기기 캡처 아님) |
| `evidence/*.txt` | `flutter pub get`·`analyze`·`format`·`test`·`build` 원문 로그와 종료 코드 |
| 플랫폼 골격 | `android/ ios/ web/ windows/ linux/ macos/` — `week5/` 구조를 복사하고 이름을 `silvermode_kiosk`/`silverModeKiosk`로 정리 |

## 2. 10주차 과제 명세 대응

| 명세 항목 | 어디에 |
| --- | --- |
| PRD: 사용자·문제·핵심 가치·기능·첫 화면·완료 기준 | `docs/PRD.md` 1~6장 |
| 문제의 근거: 사실·가정·미정·확인할 질문과 실제 확인 범위 | `docs/PRD.md` 2장·7장·8장 (PRD에 출처 없는 수치는 사실로 쓰지 않음, 시니어 사용자 0명 명시) |
| 첫 화면 구상: 정보·조작·반응과 PRD 요구 연결 | `docs/first-screen.md` 1장·3장 |
| 구현: 자기 앱의 실행 가능한 첫 화면과 핵심 행동 | `lib/` (카드 탭 → 선택 요약·수량) |
| 확인 기록: 완료 기준별 기대·실제, 분석·검사·직접 실행 구분 | `docs/first-screen.md` 5장 |
| 개인 저장소·커밋 링크, 미완료·미실행과 다음 작업 | `docs/first-screen.md` 4·6·7·8장, 이 문서 5장 |
| 가상 PRD·기본 카운터 앱 대신 개인 앱 구현 | 본인 주제(SilverMode Kiosk) 화면을 직접 구현 |

## 3. 실행 방법

Flutter SDK가 설치된 PC에서:

```bat
cd week10
flutter pub get
flutter analyze
flutter run          :: 웹은 flutter run -d chrome
```

화면 캡처를 다시 만들거나 검증할 때:

```bat
cd week10
flutter test --update-goldens test/golden_test.dart   :: evidence/*.png 재생성
flutter test                                          :: 전체 테스트(25개)와 캡처 비교
```

> 이 작업 환경에서는 `/tmp`가 128MB로 작아 기본 병렬 실행이 실패해 `flutter test --concurrency=1`로 확인했습니다.

## 4. 검증 결과 (2026-12-09, Flutter 3.50.2 / Dart 3.14.2)

| 항목 | 결과 |
| --- | --- |
| `flutter pub get` | 성공 (종료 코드 0) |
| `flutter analyze` | 오류 0 · 경고 0 · 정보 6(모두 `deprecated_member_use` 정보 메시지) → 종료 코드 1 · `--no-fatal-infos`는 0 |
| `dart format lib test` | 4개 파일 정리 후 `--set-exit-if-changed` 통과 |
| `flutter test` | **25개 통과**(위젯 19 + 단위 4 + 캡처 2), 실패 0 — 13주차 재실행 로그: [`../week13/evidence/test_all.txt`](../week13/evidence/test_all.txt) |
| `flutter build web --release` | 성공 (종료 코드 0, 35.4초, `build/web` 생성) |
| 화면 | AC1 첫 화면 · AC2 메뉴 선택 1→2→1 · AC3 일반 화면 전환 · AC4 직원 호출 안내 · **AC5 10초 전 안내와 자동 복귀** 모두 통과 |

## 5. 남은 일

- 120초 제한시간은 확인했지만 **가짜 시간(위젯 테스트)** 으로만 확인했습니다. 실제로 2분을 기다린 실행은 하지 않았습니다.
- TTS 음성 안내, 대면 창구·결제 안내 화면은 아직 없습니다(13주차 이후).
- 직원 도움 요청은 화면 안내만 하며 실제 POS·직원 기기 알림은 보내지 않습니다.
- 에뮬레이터·실기기·27인치 키오스크에서 실행해 보지 않았고, 시니어 사용자에게 보여 주지 않았습니다(0명).
- 김치찌개·돈까스 가격은 PRD에 없어 '가격 미정'으로 표시합니다.
- 13주차에 더한 단위 테스트는 **금액 계산 함수 하나**만 확인합니다. 그 값이 화면에 보이는지는 위젯 테스트 AC2가 따로 확인하며, 계산 함수 테스트만 통과했다고 화면 표시까지 확인한 것은 아닙니다.
