# 증거 화면

이 폴더의 PNG 3장은 `week5/test/golden_test.dart`가 **실제 앱 위젯(`TaskPage`)을 폰 크기로 띄워 렌더링한 캡처**다. **에뮬레이터나 실기기 화면을 저장한 것이 아니다.** 같은 테스트 한 번의 실행 안에서 초기 → 첫 항목 완료 → 같은 항목 취소 순서로 찍혔고, 상태 숫자·버튼 문구·아이콘은 캡처 직전에 `expect`로 검사한다.

- 캡처 환경: Flutter 3.50.2 / Dart 3.14.2, 위젯 테스트 렌더러, `physicalSize = 1080 x 2001`, `devicePixelRatio = 3.0`(논리 360 x 667)
- 캡처 시각: 2026-12-09 (KST)
- 재생성: `cd week5 && flutter test --update-goldens test/golden_test.dart` / 검증: `flutter test test/golden_test.dart`

| 파일 | 언제 찍는가 | 확인하는 AC | 실제로 확인한 것 |
|---|---|---|---|
| `ac1-initial.png` | 앱을 처음 실행해 아직 아무것도 누르지 않은 화면 | AC1(초기값 = 첫 화면), AC3의 시작값 2 | `남은 할 일: 2`, 카드 두 개(`5주차 강의 복습`, `상태 흐름도 작성`)가 모두 회색 빈 동그라미(`Icons.radio_button_unchecked`)와 `완료` 버튼, 취소선 없음 |
| `ac2-done.png` | 첫 항목(`5주차 강의 복습`)의 `완료`를 한 번 누른 화면 | AC2(입력 한 번에 상태·화면 동시 변경), AC3(2→1), 카드 표시가 원본 `_done`을 읽는지 | `남은 할 일: 1`, 첫 카드만 teal 체크 아이콘(`Icons.check_circle`)·`취소` 버튼·제목 취소선, 둘째 카드는 그대로 `완료` |
| `ac2-undone.png` | 이어서 같은 카드의 `취소`를 눌러 되돌린 화면 | AC2의 역동작, AC3(1→2 원복) | `남은 할 일: 2`, 아이콘·버튼 문구·취소선이 첫 화면과 같아짐 |

확인한 것

- 세 캡처의 상단 숫자가 2 → 1 → 2로 이어진다 (AC3).
- `ac1-initial.png`와 `ac2-undone.png`는 **바이트까지 같은 파일**이다(MD5 `ce4379d8…`). 원복 후 카드 표시가 첫 화면과 완전히 같다는 뜻이므로, `_done`과 화면 조건식이 어긋나지 않았다.
- 한글과 아이콘이 네모(두부)가 아니다. 위젯 테스트에는 두 글꼴이 기본 등록되지 않아 `assets/fonts/NotoSansKR.ttf`와 `assets/fonts/MaterialIcons-Regular.otf`를 테스트에서 등록한다(자세한 사정은 `../README.md` 5번).
- `flutter analyze` 결과는 이미지가 아니라 명령 출력이므로 이 폴더에 넣지 않고 `../README.md` 5번과 `../CONTEXT_PACKET.md`의 “실패와 갱신” 표에 적었다.

실기기 화면으로 바꾸고 싶다면: 폰에서 `flutter run` 후 같은 순서(초기 → 첫 항목 완료 → 같은 항목 취소)로 캡처해 위 세 파일명으로 덮어쓰면 된다. 그때는 이 문서와 `../README.md`의 “위젯 테스트 렌더링 캡처” 표기도 함께 바꾼다.
