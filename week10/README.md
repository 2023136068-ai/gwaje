# ☕ Week 10: PRD와 첫 화면 구현 — 스마트 키오스크 (카페)

- **제출자:** 2023136068 강명진
- **저장소:** https://github.com/2023136068-ai/gwaje (`week10/`)
- **주제:** 카페 키오스크의 '어르신 쉬운 화면(실버 모드)' — 고령층이 큰 글씨·적은 단계로 주문을 끝내고, 어려우면 직원 도움으로 이어지게 하는 Flutter 앱
- **이번 결과:** 본인이 직접 만든 카페 키오스크 화면에 맞춰 앱을 다시 구현 — 메뉴 선택 → 수량 확인 → 결제 완료 3단계, 카테고리 필터, 장바구니 담기, 실버 모드 전환, 무입력 120초 자동 복귀
- **검사 결과:** 테스트 **31개 통과**(위젯 22 + 단위 6 + 캡처 3), `flutter analyze` 오류 0·경고 0(정보 8), `flutter build web --release` 성공, 화면 캡처 **6장**

## 1. 산출물

| 파일 | 내용 |
| --- | --- |
| [`docs/PRD.md`](docs/PRD.md) | 사용자·문제·핵심 가치·Must 기능 6개·첫 화면 요구(R1~R9)·완료 기준(AC1~AC7)·근거 구분(사실/가정/미정)·확인 범위 |
| [`docs/first-screen.md`](docs/first-screen.md) | 화면 구상(정보·조작·반응), PRD 요구 → 위젯 매핑, 구현 범위/미구현, AC별 기대·실제 결과, analyze/test 결과, 검증의 한계, 다음 작업 |
| `lib/main.dart` | 앱 진입점(`SilverModeApp`) — 한글 폰트, 첫 화면 `KioskScreen` |
| `lib/screens/kiosk_screen.dart` | 화면 전체 — 머리말·3단계 탭·카테고리 칩·메뉴 카드·장바구니·2·3단계·실버 모드·무입력 타이머 |
| `lib/widgets/menu_card.dart` | 메뉴 카드(일반 3열 / 실버 1열) — 아이콘·메뉴명·가격·`담기` |
| `lib/models/menu_catalog.dart` | **카페 메뉴 6개 데이터**(이름·가격·분류·아이콘)와 분류 필터 — 메뉴를 고칠 때 이 파일만 본다 |
| `lib/models/menu_item.dart` | `MenuItem` 모델, `MenuCategory`, `formatWon` |
| `lib/models/order_total.dart` | 장바구니 한 줄 `OrderLine`과 금액 계산 순수 함수 `totalPrice`·`cartQuantity`·`cartTotal` |
| `lib/theme/kiosk_style.dart` | 일반/실버 모드의 색·글자 크기·여백 상수(색·크기를 한 파일에서만 정의) |
| `test/widget_test.dart` | 위젯 테스트 **22건** (AC1~AC7, 실버 모드 24pt 검사, 대비·데이터 검사) |
| `test/unit/order_total_test.dart` | **단위 테스트 6건** (AAA 주석) — 화면 없이 금액·장바구니 계산만 확인 |
| `test/golden_test.dart` | 화면 캡처 **6장**을 만들고 비교하는 테스트 3건 |
| `evidence/ac1_initial.png` … `ac6_warning.png` | **위젯 테스트 렌더링 캡처** 6장 (에뮬레이터·실기기 캡처 아님) |
| `evidence/*.txt` | `flutter pub get`·`analyze`·`format`·`test`·`build` 원문 로그와 종료 코드(`*-exit.txt`) |
| `evidence/before-redesign/`, `evidence/*-before-redesign.txt` | 재설계 전 화면 캡처 6장과 로그(기록 보존용) |
| 플랫폼 골격 | `android/ ios/ web/ windows/ linux/ macos/` — `week5/` 구조를 복사하고 이름을 `silvermode_kiosk`/`silverModeKiosk`로 정리 |

## 2. 화면과 메뉴

| 화면 | 내용 | 캡처 |
| --- | --- | --- |
| 1 메뉴 선택(일반) | '스마트 키오스크' + 부제 + 남색 '어르신 쉬운 화면 (실버 모드)' · 3단계 탭 · 카테고리 칩 · 메뉴 카드 3열×2행 · 장바구니 요약 | `ac1_initial.png`, `ac2_cart.png` |
| 2 수량 확인 | 메뉴명·단가·수량(-/+)·줄 금액, '합계 N원', '메뉴 더 담기'·'결제하기' | `ac3_step2.png` |
| 3 결제 완료 | '주문이 완료되었습니다'·주문번호·주문 내역·총 결제 금액·'처음으로' | `ac4_step3.png` |
| 실버 모드 | '어르신 쉬운 화면' + '일반 화면으로' · 1단계 안내 · 1열 큰 메뉴 목록 · 수량 확인·직원 도움 요청 | `ac5_silver.png` |
| 실버 모드(복귀 안내) | 남은 10초에 '곧 처음 화면으로 돌아갑니다 / 10초 남았습니다' | `ac6_warning.png` |

메뉴 6개(사진에 적힌 값 그대로): 따뜻한 아메리카노 3,000원 · 고소한 카페라떼 3,500원 · 옛날 콩 미숫가루 4,000원(이상 커피/음료) · 달콤한 단팥빵 2,500원 · 부드러운 카스테라 3,500원(이상 베이커리) · 따뜻한 영양 곰탕 8,000원(식사류).

## 3. 10주차 과제 명세 대응

| 명세 항목 | 어디에 |
| --- | --- |
| PRD: 사용자·문제·핵심 가치·기능·첫 화면·완료 기준 | `docs/PRD.md` 1~6장 |
| 문제의 근거: 사실·가정·미정·확인할 질문과 실제 확인 범위 | `docs/PRD.md` 2장·7장·8장 (출처 없는 수치는 사실로 쓰지 않음, 시니어 사용자 0명 명시) |
| 첫 화면 구상: 정보·조작·반응과 PRD 요구 연결 | `docs/first-screen.md` 1장·3장 |
| 구현: 자기 앱의 실행 가능한 첫 화면과 핵심 행동 | `lib/` (담기 → 장바구니 요약 → 수량 확인 → 결제 완료) |
| 확인 기록: 완료 기준별 기대·실제, 분석·검사·직접 실행 구분 | `docs/first-screen.md` 5장 |
| 개인 저장소·커밋 링크, 미완료·미실행과 다음 작업 | `docs/first-screen.md` 5.3·6·7·8장, 이 문서 6장 |
| 가상 PRD·기본 카운터 앱 대신 개인 앱 구현 | 본인 주제(스마트 키오스크) 화면을 직접 구현 |

## 4. 실행 방법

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
flutter test                                          :: 전체 테스트(31개)와 캡처 비교
```

> 이 작업 환경에서는 `/tmp`가 작아 기본 병렬 실행이 실패했던 이력이 있어 `flutter test --concurrency=1`로 확인했습니다.

## 5. 검증 결과 (2026-12-09, Flutter 3.50.2 / Dart 3.14.2)

| 항목 | 결과 |
| --- | --- |
| `flutter pub get` | 성공 (종료 코드 0, 외부 패키지 추가 없음) |
| `flutter analyze` | 오류 0 · 경고 0 · 정보 8(모두 `deprecated_member_use` 정보 메시지) → 종료 코드 1 · `--no-fatal-infos`는 0 |
| `dart format lib test` | 변경 0(정리된 상태) |
| `flutter test --concurrency=1` | **31개 통과**(위젯 22 + 단위 6 + 캡처 3), 실패 0 |
| `flutter build web --release` | 성공 (종료 코드 0, 35.3초, `build/web` 생성) |
| 화면 | AC1 첫 화면 · AC2 담기 누적 · AC3 카테고리 필터 · AC4 수량 확인·합계 · AC5 결제 완료 · AC6 실버 모드(24pt 이상) · AC7 10초 전 안내와 자동 복귀 모두 통과 |

## 6. 남은 일

- 120초 제한시간은 확인했지만 **가짜 시간(위젯 테스트)** 으로만 확인했습니다. 실제로 2분을 기다린 실행은 하지 않았습니다.
- 실버 모드는 메뉴 6개를 1열로 보여 주므로 스크롤이 필요합니다. 4개씩 나눠 보기로 바꿀지 정해야 합니다.
- 일반 모드의 주황 가격 글자는 흰 카드 위에서 3.12:1로 WCAG AA(4.5:1)에 못 미칩니다(사진 색 유지). 진한 주황으로 올릴지 정해야 합니다.
- 결제는 화면 시뮬레이션이며 실제 결제·POS로 이어지지 않습니다. TTS 음성 안내와 대면 창구 안내 화면도 아직 없습니다.
- 직원 도움 요청은 실버 모드에만 있고 화면 안내만 합니다(실제 POS·직원 기기 알림 없음).
- 에뮬레이터·실기기·27인치 키오스크에서 실행해 보지 않았고, 시니어 사용자에게 보여 주지 않았습니다(0명).
