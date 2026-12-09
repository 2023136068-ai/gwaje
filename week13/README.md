# 🧪 Week 13: 테스트 이론과 내 앱에 적용 — 스마트 키오스크 (SilverMode Kiosk)

- **제출자:** 2023136068 강명진
- **저장소:** https://github.com/2023136068-ai/gwaje (`week13/`)
- **과제:** 《플러터 엔지니어링》 16.2~16.3을 읽고 **테스트 범위(16.2)** 와 **AAA(16.3.1)** 를 내 앱의 사례 한 건에 적용해, PRD 문장·시작 상태·실행 방법·실행 근거·확인 기준(검사 방식 선택 이유, 스킬 경로, 변경 커밋)을 정리한다. 제출 기한은 14주차 수업 전.
- **대상 앱:** [`../week10/`](../week10/) `silvermode_kiosk` — 카페 키오스크 화면과 '어르신 쉬운 화면(실버 모드)'. 이번 주에는 화면을 새로 만들지 않고, 금액 계산을 순수 함수로 떼어 내 **단위 테스트를 더했다**(처음 4건 → 장바구니 합계 검사 추가로 현재 6건).
- **확인 환경:** Flutter 3.50.2 / Dart 3.14.2 · 2026-12-09 · `TMPDIR=/workspace/tmp/align`(이 환경의 `/tmp`가 128MB라 병렬 테스트가 실패해 `--concurrency=1`로 실행). 카페 키오스크 재설계 뒤 앱 기준으로 테스트·캡처를 다시 실행해 갱신했다.

## 1. 산출물

| 파일 | 내용 |
| --- | --- |
| [`reading.md`](reading.md) | ① 단위·위젯·통합 테스트의 **대상·실행 환경·속도·실패 시 알려 주는 것·이 앱에서의 예** 비교표 ② AAA 설명과 이 앱 사례의 문장화 ③ **교재 원문 미인용 각주** |
| [`application.md`](application.md) | 사례 한 건(**`담기` 탭 → 장바구니 요약 갱신**, PRD R4·AC2)의 PRD 문장 인용 → Arrange/Act/Assert → 실제 실행 결과(테스트 이름·통과 수·캡처) → 단위/위젯 선택 이유 → 수동 검사 미실행 → 확인 기준·스킬 경로·커밋 |
| `evidence/*.txt` | 이번 작업에서 실제로 실행한 로그 원문과 종료 코드: `test_all.txt`(31개), `test_unit.txt`(단위 6건), `test_ac2_menu_tap.txt`(사례 지정 실행), `analyze.txt`, `format.txt` |
| [`../week10/lib/models/order_total.dart`](../week10/lib/models/order_total.dart) | **신규** 순수 함수 `int totalPrice(MenuItem item, int quantity)` + `cartQuantity()`·`cartTotal()`(카페 재설계에서 장바구니 합계로 확장) |
| [`../week10/test/unit/order_total_test.dart`](../week10/test/unit/order_total_test.dart) | **신규** 단위 테스트(처음 4건 → 장바구니 합계 검사 추가로 **6건**, Arrange/Act/Assert 주석) |
| [`../week10/lib/screens/kiosk_screen.dart`](../week10/lib/screens/kiosk_screen.dart) | 기존 금액 계산을 `totalPrice()`·`cartTotal()` 호출로 바꾼 곳(장바구니 요약·2단계 합계) |
| [`../week10/README.md`](../week10/README.md), [`../week10/docs/first-screen.md`](../week10/docs/first-screen.md), [`../week10/evidence/README.md`](../week10/evidence/README.md) | 테스트 개수·구조 서술을 실제 값(현재 **31**)으로 갱신 |
| `../week10/evidence/ac2_cart.png` | 사례의 화면 근거(아메리카노 2개 · 6,000원) — **위젯 테스트 렌더링 캡처**(에뮬레이터·실기기 캡처 아님) |

강의자료(슬라이드 html/pdf)·장표별 설명 파일은 저장소에 넣지 않았다.

## 2. 과제 명세 대응

| 명세 항목 | 어디에 |
| --- | --- |
| **책에서 확인** — 테스트 범위(16.2), AAA 순서(16.3.1) | [`reading.md`](reading.md) 1장(범위 비교표)·2장(AAA) · 각주 1(교재 원문 미인용 명시) |
| **내 앱의 사례** — PRD 문장, 시작 상태, 실행 방법 | [`application.md`](application.md) 1장(PRD R4·AC2 인용)·2장(Arrange)·3장(실행 명령) |
| **실행 근거** — 기대·실제 결과와 판정, 화면 또는 출력 | [`application.md`](application.md) 3장 표 · `evidence/test_ac2_menu_tap.txt` · `week10/evidence/ac2_cart.png` |
| **확인 기준** — 검사 방식의 선택 이유 | [`application.md`](application.md) 4장(위젯 테스트를 고른 이유, 단위 테스트가 맡는 부분, 반대쪽을 택하면 놓치는 것) |
| **확인 기준** — 스킬 경로 | 이 문서 5장 · [`application.md`](application.md) 6장 |
| **확인 기준** — 변경 커밋 | 이 문서 7장 · [`application.md`](application.md) 6장 |
| 수동 검사와 자동 테스트의 구분 | [`application.md`](application.md) 5장(수동 **미실행**) · 이 문서 3장 |
| 실행 못 한 것은 채우지 않고 시도·오류 지점·재개 조건 기록 | [`application.md`](application.md) 7장 · 이 문서 3장·8장 |

## 3. 검증 상태

| 항목 | 결과 | 근거 |
| --- | --- | --- |
| 단위 테스트 `test/unit/order_total_test.dart` | **6건 통과**, 실패 0, 종료 코드 0 | [`evidence/test_unit.txt`](evidence/test_unit.txt) |
| 사례 지정 실행(AC2 담기 테스트 1건) | **1건 통과**, 종료 코드 0 | [`evidence/test_ac2_menu_tap.txt`](evidence/test_ac2_menu_tap.txt) |
| 전체 `flutter test --concurrency=1` | **31개 통과** (위젯 22 + 단위 6 + 캡처 3), 실패 0, 종료 코드 0 | [`evidence/test_all.txt`](evidence/test_all.txt) |
| `flutter analyze` | **오류 0 · 경고 0 · 정보 8**, 종료 코드 **1** (정보 8건은 모두 기존 `deprecated_member_use` — 이 SDK가 `material_ui`를 쓰라고 알리는 정보이며 오류·경고가 아니다) | [`evidence/analyze.txt`](evidence/analyze.txt) |
| `dart format` | 11개 파일 검사, 변경 0, 종료 코드 0 | [`evidence/format.txt`](evidence/format.txt) |
| 화면 | 위젯 테스트 렌더링 캡처 `ac2_cart.png` — 캡처 비교(골든) 3건도 통과해 화면이 바뀌지 않았음을 확인 | `week10/evidence/ac2_cart.png`, `evidence/test_all.txt` |
| **수동 검사**(에뮬레이터·실기기·웹 브라우저) | **미실행** — 이 환경에 기기·브라우저 화면이 없다. 재개 조건과 절차는 `application.md` 5·7장 | — |
| **통합 테스트** | **없음(0건)** — 기기에서 앱 전체를 띄우는 검사는 하지 않았다 | [`reading.md`](reading.md) 1장 |
| **교재 원문** | **미확인** — Google Books 링크만 확인, 페이지·문장 인용 없음(일반 정의 + Flutter 공식 문서로 정리) | [`reading.md`](reading.md) 각주 1 |

> 위 '통과'는 모두 **자동 테스트** 결과다. 실제 기기에서 손가락으로 눌러 본 결과와 섞지 않았다.

## 4. 실행 방법

Flutter SDK가 설치된 PC에서:

```bash
cd week10
flutter pub get
flutter test --concurrency=1                                   # 전체 31개
flutter test --concurrency=1 test/unit/order_total_test.dart   # 단위 테스트 6건
flutter analyze
```

이 작업 환경에서는 `/tmp`가 128MB라 기본(병렬) 실행이 실패하므로 `TMPDIR`를 워크스페이스로 두고 `--concurrency=1`을 썼다. 일반 PC에서는 기본 설정으로도 같은 테스트가 돈다.

## 5. 스킬 경로

이번 작업에서 **실제로 쓴 절차만** 적는다.

- `skills/github/SKILL.md` — 저장소 클론, `git config` 설정, 커밋, `git pull --rebase origin main`, push, `gh api`로 파일 존재 확인.
- 테스트 실행·골든 캡처 절차는 별도 스킬 문서를 쓰지 않고, 저장소에 이미 있던 `week10/test/golden_test.dart`와 `week10/evidence/README.md`의 방식을 그대로 따랐다.
- **쓰지 않은 것(명시):** `skills/browser/SKILL.md`, `skills/workspace-authoring/SKILL.md`, Antigravity 스킬(`.agents/skills/check-my-feature/SKILL.md`), Gemini 스킬. 이번 과제는 저장소 안의 Flutter 코드와 테스트만 다뤘으므로 위 스킬들을 사용하지 않았다.

## 6. 이번 코드 변경 (week10 최소 수정)

| 파일 | 변경 | 이유 |
| --- | --- | --- |
| `lib/models/order_total.dart` | 신규 — `int totalPrice(MenuItem item, int quantity)`, 뒤에 `cartQuantity()·cartTotal()` 추가 | 화면·타이머를 읽지 않는 **순수 계산 함수**를 두어 단위 테스트 대상으로 삼는다 |
| `lib/screens/kiosk_screen.dart` | 금액 계산을 `cartTotal()`·`totalPrice()` 호출로 교체(장바구니 요약·합계) | 계산 규칙을 한 곳에서만 정의. 화면·문구·색·레이아웃은 바꾸지 않았다 |
| `test/unit/order_total_test.dart` | 신규 — 4건 → 6건 | 3,000×2=6,000 / 수량 1=단가 / 수량 0=assert / 빈 장바구니 0 / 서로 다른 메뉴 합 3개·8,500원 / 줄 금액·불변 |
| `README.md`, `docs/first-screen.md`, `evidence/README.md` | 테스트 개수·파일 목록·구조 서술 갱신(현재 31) | 문서와 실제 값이 어긋나지 않게 |

- **건드리지 않은 것:** `week2`~`week12` 폴더, PRD 본문(메뉴·화면은 10주차 재설계 문서에서 갱신), 화면 위젯·문구, 테마, 기존 테스트의 단언. (`git show --stat`으로 확인)
- 결과: `flutter test` 31개 통과. 캡처 비교 3건도 통과해 화면 PNG가 그대로임을 확인했다. `flutter analyze`는 오류 0·경고 0·정보 8(종료 코드 1)이다.

## 7. 변경 커밋

| 커밋 | 내용 |
| --- | --- |
| [`c265a12`](https://github.com/2023136068-ai/gwaje/commit/c265a120cb7e799f4d72a5ad4e42ac5feaff703b) | `feat: extract week10 order total into a pure function with unit tests` — `order_total.dart`, 화면 사용처, 단위 테스트, week10 문서 갱신 |
| [`71eddcf`](https://github.com/2023136068-ai/gwaje/commit/71eddcf) | 13주차 문서·로그 — `week13/README.md`·`reading.md`·`application.md`·`evidence/*.txt` |
| [`c155998`](https://github.com/2023136068-ai/gwaje/commit/c155998) | `feat: redesign week10 kiosk to match cafe layout` — 카페 화면 재설계(사례의 화면 근거가 이 화면이다) |
| 루트 README | 13주차 줄 추가와 저장소 설명 갱신 |

## 8. 남은 일과 한계

- **수동 검사 미실행:** 에뮬레이터·실기기·웹 브라우저에서 직접 눌러 보지 않았다. 실제 120초 대기, 시니어의 실제 터치 정확도도 미확인이다. 기기가 생기면 `application.md` 5장 절차로 같은 사례부터 재개한다.
- **교재 원문 미확인:** 16.2·16.3.1의 문장·페이지를 인용하지 않았다. 교재를 열 수 있게 되면 `reading.md`의 표와 AAA 용어를 원문과 대조해 고친다.
- **통합 테스트 0건:** 이 앱은 외부 서비스 연동(POS·결제)이 없어 아직 통합 테스트로 볼 연결이 없다. 실제 기기에서 앱 전체를 띄우는 검사가 다음 후보다.
- **화면 근거의 한계:** `ac2_cart.png`는 위젯 테스트가 렌더링한 캡처다. 담기 1개(3,000원) 상태 전용 캡처는 없고 테스트 단언으로만 확인했다.
- **앱 쪽 남은 기능:** TTS, 대면 창구 안내, 결제 카드 투입구 안내(결제는 화면 시뮬레이션)는 여전히 미구현이다(13주차 범위 아님).
