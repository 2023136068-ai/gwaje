# 13주차 적용 — 내 앱의 사례 한 건을 AAA로

- 제출자: 2023136068 강명진 · 작성: 2026-12-09 · 대상 앱: `week10/` (`silvermode_kiosk`, SilverMode Kiosk)
- 관련 문서: [`../week10/docs/PRD.md`](../week10/docs/PRD.md) · [`../week10/docs/first-screen.md`](../week10/docs/first-screen.md) · 이번 읽기 노트: [`reading.md`](reading.md)
- 실행 환경: Flutter 3.50.2 / Dart 3.14.2 · `TMPDIR=/workspace/tmp/w13` · 화면 크기 논리 360×667(물리 1080×2001, DPR 3.0)
- 로그: [`evidence/test_ac2_menu_tap.txt`](evidence/test_ac2_menu_tap.txt), [`evidence/test_all.txt`](evidence/test_all.txt), [`evidence/test_unit.txt`](evidence/test_unit.txt)

## 1. PRD에서 고른 문장

앱의 **핵심 행동**은 "큰 메뉴 카드 하나를 누르면 고른 메뉴와 수량이 화면 아래에 나타난다"이다. 이번 사례는 그 행동 하나만 본다.

- **PRD 3장 핵심 가치:** "**핵심 행동 하나:** 큰 메뉴 그림(카드) 하나를 손가락으로 누른다 → 고른 메뉴와 수량이 화면 아래에 큰 글씨로 나타난다."
- **PRD 5장 요구 R3:** "그 카드의 테두리가 흰색 굵은 선으로 바뀌고 배경이 밝아진다. 하단 요약에 '선택한 메뉴: 불고기 덮밥 1개 / 9,000원'이 나타난다. 같은 카드를 다시 누르면 수량이 1씩 는다"
- **PRD 6장 완료 기준 AC2:** "'불고기 덮밥' 카드 탭 → 한 번 더 탭 → '빼기' 탭 / 1개 → 2개 → 1개, 요약 문구·금액이 함께 바뀜"

기준이 PRD에 있으므로 새 경계값을 만들지 않았다. 가격이 정해지지 않은 메뉴('가격 미정')를 이번 사례에서 빼 둔 이유도 PRD 7장 결정(확인하지 않은 숫자를 만들지 않음)에 따른 것이다.

## 2. AAA — 준비 · 실행 · 확인

| 단계 | 이 앱에서 한 일 | 화면·코드의 실제 값 |
| --- | --- | --- |
| **Arrange (준비)** | 앱을 켠 직후의 **실버 모드 첫 화면**을 띄운다. 아무 메뉴도 고르지 않은 상태이고, 제한시간은 120초에서 시작한다. 한글 폰트(NotoSansKR)를 먼저 등록해 실제 앱과 같은 글자 폭으로 그린다. | `SilverModeApp()`(기본값 `idleSeconds: 120`, `warningSeconds: 10`) → 내부에서 `KioskScreen(idleSeconds: 120, warningSeconds: 10)`이 만들어진다. 상태: `_isSilverMode = true`, `_selectedMenuId = null`, `_quantity = 0`. 화면: '어르신 쉬운 화면', '메뉴를 고르세요', '120초', 카드 4개, '아직 고른 메뉴가 없습니다', '0개' |
| **Act (실행)** | '불고기 덮밥' 카드를 **한 번** 누른다. (이어서 한 번 더 누르고, '빼기'를 누르는 것까지 같은 테스트가 확인한다.) | `await tester.tap(find.byKey(const Key('menu-card-bulgogi'))); await tester.pump();` — `pump()`로 탭 뒤 화면을 다시 그린다 |
| **Assert (확인)** | 하단 요약이 고른 메뉴·수량·금액으로 바뀌고, 빈 상태 문구가 사라졌는지 본다. | `find.text('선택한 메뉴: 불고기 덮밥 1개\n9,000원')` → `findsOneWidget`, `find.text('1개')` → `findsOneWidget`, `find.text('아직 고른 메뉴가 없습니다')` → `findsNothing` |

**실제 테스트 코드** — `week10/test/widget_test.dart`의 `AC2 — 메뉴 카드 선택(핵심 행동)` 첫 번째 테스트에서 AAA에 해당하는 부분만 옮겼다.

```dart
// Arrange: 실버 모드 첫 화면, 선택 없음 (pumpApp이 360x667로 띄우고 pump 한 번)
await pumpApp(tester);
final Finder bulgogi = find.byKey(const Key('menu-card-bulgogi'));

// Act: '불고기 덮밥' 카드를 한 번 누른다.
await tester.tap(bulgogi);
await tester.pump();

// Assert: 요약 문구·수량이 바뀌고 빈 상태 문구가 사라진다.
expect(find.text('선택한 메뉴: 불고기 덮밥 1개\n9,000원'), findsOneWidget);
expect(find.text('1개'), findsOneWidget);
expect(find.text('아직 고른 메뉴가 없습니다'), findsNothing);

// Act: 같은 카드를 한 번 더 → Assert: 2개 / 18,000원
await tester.tap(bulgogi);
await tester.pump();
expect(find.text('선택한 메뉴: 불고기 덮밥 2개\n18,000원'), findsOneWidget);

// Act: '빼기' → Assert: 1개 / 9,000원
await tester.tap(find.byKey(const Key('reduce-button')));
await tester.pump();
expect(find.text('선택한 메뉴: 불고기 덮밥 1개\n9,000원'), findsOneWidget);
```

원본 코드는 주석이 이렇게 세분돼 있지 않다. 위 주석은 이 문서를 위해 AAA 위치를 표시한 것이고, 실행한 코드는 저장소의 원본 그대로다.

## 3. 실행 방법과 실제 결과

```bash
# 저장소 루트에서
cd week10
flutter pub get
flutter test --concurrency=1 test/widget_test.dart \
  --plain-name "카드를 누르면 수량 1, 한 번 더 누르면 2, 빼기로 1이 된다"
```

(`TMPDIR`를 워크스페이스로 두지 않으면 이 환경의 `/tmp`(128MB)가 부족해 병렬 실행이 실패한다. 그래서 `--concurrency=1`로 실행했다.)

| 시점 | 명령/대상 | 기대 | 실제 | 판정 |
| --- | --- | --- | --- | --- |
| 탭 1회 | `menu-card-bulgogi` 탭 → `pump()` | 요약 '선택한 메뉴: 불고기 덮밥 1개 / 9,000원', 수량 '1개', 빈 상태 문구 없음 | 세 단언 모두 통과 (`+1`) | **통과** |
| 탭 2회 | 같은 카드 다시 탭 | '2개 / 18,000원' | 통과 | **통과** |
| '빼기' | `reduce-button` 탭 | '1개 / 9,000원' (0·음수 아님) | 통과 | **통과** |
| 파일 전체 실행 | `--plain-name "카드를 누르면 수량 1, 한 번 더 누르면 2, 빼기로 1이 된다"` | 해당 테스트 1건 통과 | `00:00 +1: All tests passed!`, 종료 코드 0 | **통과** |
| 전체 회귀 | `flutter test --concurrency=1` | 기존 검사가 깨지지 않음 | **25개 통과**(위젯 19 + 단위 4 + 캡처 2), 실패 0, 종료 코드 0 | **통과** |
| 화면 | `test/golden_test.dart` 캡처 비교 | 탭 1회 상태의 PNG가 저장된 캡처와 같음 | 캡처 비교 2건 통과 | **통과** |

**화면 근거:** `week10/evidence/ac2_selected.png` — 위젯 테스트가 렌더링한 캡처(논리 360×667)다. 제목 '어르신 쉬운 화면', '일반 화면으로' 버튼, '메뉴를 고르세요'와 '120초', 4개 카드 중 '불고기 덮밥'만 흰 테두리로 선택 표시, 하단에 '선택한 메뉴: 불고기 덮밥 1개 / 9,000원'과 '1개', '빼기'·'더하기', 빨간 '직원 도움 요청' 버튼이 보인다. **에뮬레이터·실기기 캡처가 아니라 위젯 테스트 렌더링 캡처**다(`week10/evidence/README.md`에 같은 설명).

> 탭 2회(18,000원) 상태의 캡처는 없다. 그 값은 테스트 단언으로만 확인했고, PNG로 남은 것은 1개 상태뿐이다.

## 4. 단위 테스트와 위젯 테스트 중 어느 쪽을 골랐나

**위젯 테스트를 골랐다.** 이유:

- 이 사례의 요구는 "탭했을 때 **화면의 요약이 바뀐다**"이다. 확인해야 하는 것은 계산값이 아니라 **위젯이 상태를 다시 그려 화면에 반영하는가**다. 위젯 테스트는 실제 위젯 트리를 그린 뒤 탭 이벤트를 보내고, 그려진 글자를 찾아 비교하므로 이 요구와 범위가 같다.
- 단위 테스트로는 `Finder`·탭·렌더링이 없으므로 "카드 탭 → 상태 갱신 → 요약 위젯 다시 그리기"의 어느 한 부분이 끊겨도 알 수 없다.

**반대쪽(단위 테스트)을 택하면 놓치는 것:** 카드 탭이 `_selectedMenuId`/`_quantity`를 바꾸지 않거나, 요약 `Text`가 새 상태로 다시 그려지지 않아도(예: `setState` 누락) 계산 함수가 맞으면 통과해 버린다 — 화면에 아무것도 나타나지 않는 고장을 놓친다.

**그래도 계산은 단위 테스트로 따로 확인했다.** 이번 사례의 금액 18,000원은 `week10/lib/models/order_total.dart`의 순수 함수가 만든다. 13주차에 이 계산을 함수로 떼어 내고 `week10/test/unit/order_total_test.dart` 4건을 더했다(9,000×2=18,000, 수량 1=단가, 가격 미정=null, 수량 0=assert). 두 검사의 역할이 다르다.

| 검사 | 확인하는 것 | 이 사례에서 맡는 부분 | 이번 실행 결과 |
| --- | --- | --- | --- |
| 단위 테스트 (`test/unit/order_total_test.dart`) | 계산 규칙 | 9,000 × 2 = 18,000 | 4건 통과 ([`evidence/test_unit.txt`](evidence/test_unit.txt)) |
| 위젯 테스트 (`test/widget_test.dart` AC2) | 탭 → 화면 표시 | 요약 문구·수량·금액이 화면에 바뀌어 보임 | 1건(파일 지정 실행) · 전체 19건 통과 |

## 5. 수동 검사 — 미실행

- **에뮬레이터·실기기에서 직접 눌러 본 검사는 하지 않았다.** 이 작업 환경에 Android 에뮬레이터·iOS 시뮬레이터·실기기가 없고, 웹 브라우저 화면도 열지 않았다. 위 결과는 모두 `flutter test`가 위젯을 렌더링해 확인한 것이다.
- 자동 위젯 테스트 결과와 수동 검사 결과를 섞지 않는다. 위 3장 표의 '통과'는 **자동 위젯 테스트** 기준이고, 실제 기기에서 손가락으로 눌렀을 때의 반응(터치 영역 크기, 실제 120초 대기)은 **미확인**이다.
- 수동으로 옮길 때의 절차(기기가 생기면 이 순서로):
  1. `cd week10 && flutter run`(웹은 `-d chrome`)으로 앱을 켠다.
  2. 첫 화면에서 '아직 고른 메뉴가 없습니다'와 '0개'를 확인한다(Arrange).
  3. '불고기 덮밥' 카드를 한 번 누른다(Act).
  4. 하단 요약이 '선택한 메뉴: 불고기 덮밥 1개', 금액 '9,000원', 수량 '1개'인지 본다(Assert). 카드 테두리가 흰색으로 바뀌었는지도 함께 본다.
  5. 한 번 더 눌러 '2개 / 18,000원', '빼기'를 눌러 '1개 / 9,000원'을 확인한다.
  6. 화면에 보이는 값이 위 표의 기대와 다르면, 다르게 나온 값·누른 위치·기기 이름을 기록한다.

## 6. 확인 기준 — 방식의 선택 이유, 스킬 경로, 변경 커밋

- **검사 범위 선택(요약):** 화면 반응이 요구인 사례 → 위젯 테스트. 계산 규칙이 요구인 부분(금액) → 단위 테스트. 기기에서 앱 전체를 켜고 보는 확인(실제 120초, 터치 크기) → 통합·수동, **미실행**.
- **기준의 출처:** PRD 5장 R3·6장 AC2(위 1장에 인용). PRD에 없는 경계값은 만들지 않았다.
- **스킬 경로(이번 작업에서 실제로 쓴 것만):**
  - `skills/github/SKILL.md` — 저장소 클론, 커밋, `git pull --rebase`, push, `gh api`로 파일 확인 절차.
  - 그 밖에 **쓰지 않은 것:** `skills/browser/SKILL.md`, `skills/workspace-authoring/SKILL.md`, Antigravity 스킬(`.agents/skills/check-my-feature/SKILL.md`), Gemini 스킬. 이번 작업은 저장소 안의 Flutter 코드와 테스트만 다뤘으므로 해당 스킬들을 쓰지 않았다.
  - 테스트·골든 캡처 절차는 별도 스킬이 아니라 저장소에 이미 있던 `week10/test/golden_test.dart`와 `week10/evidence/README.md`의 방식을 그대로 따랐다.
- **변경 커밋:**
  - `c265a12` — `feat: extract week10 order total into a pure function with unit tests` (순수 함수 `order_total.dart`, 화면 사용처 1곳, 단위 테스트 4건, week10 문서 갱신)
  - 13주차 문서·로그 커밋 SHA는 [`README.md`](README.md) 7장에 적었다.

## 7. 확인하지 못한 것 (채우지 않고 남김)

- **수동 검사(에뮬레이터·실기기·웹 브라우저) 미실행** — 기기와 브라우저 화면이 없다. 재개 조건: `flutter run`이 가능한 기기 또는 브라우저를 쓸 수 있을 때 위 5장 절차로 같은 사례부터.
- **탭 2회·'빼기' 상태의 화면 캡처 없음** — 테스트 단언으로만 확인했다.
- **실제 손가락 터치의 정확도·터치 영역** — 위젯 테스트의 `tap`은 위젯 중심 좌표를 누르는 것이라, 시니어가 실제로 누를 때의 오차는 확인하지 않았다.
- **교재 원문 대조 미완** — [`reading.md`](reading.md) 각주 참고. 교재를 열 수 있게 되면 이 사례의 AAA 표기를 16.3.1 용어와 대조할 예정이다.
