# 증거 폴더 — 6주차 공지 앱

## 이 캡처들의 성격 (먼저 읽기)

`*.png`는 **에뮬레이터나 실기기 화면 캡처가 아니라, `flutter test`가 실제 앱 위젯(`NoticePage`)을 렌더링해 남긴 위젯 테스트 렌더링 캡처**입니다(위젯 테스트 렌더링 캡처, 에뮬레이터 아님).
`test/golden_test.dart`가 1080×2000 물리 픽셀(DPR 3.0 → 논리 360×666.7) 뷰포트에 앱과 같은 테마(`colorSchemeSeed: Colors.teal`, Material 3)로 화면을 띄우고, 각 단계에서 `Key('status')`·`Key('requests')` 텍스트와 스피너·버튼 상태를 `expect`로 확인한 뒤 `matchesGoldenFile`로 저장했습니다. 한글은 `assets/fonts/NotoSansKR.ttf`를 `FontLoader`로 올려 그렸고, 생성된 PNG를 직접 열어 한글이 네모가 아닌 것을 확인했습니다.

재생성:

```bat
cd week6
flutter test --update-goldens test/golden_test.dart
flutter test test/golden_test.dart          :: 저장된 PNG와 다시 비교
```

## 파일 목록

| 파일 | 보여 주는 화면 | 연결 AC | 테스트에서 함께 확인한 값 |
|---|---|---|---|
| `ac1_initial.png` | idle 첫 화면(요청 전) | 초기 상태 | `상태: idle`, `요청 횟수: 0`, 안내 문구, 스피너 없음 |
| `ac2_loading.png` | 요청 직후 로딩 | **AC1** | `상태: loading`, `요청 횟수: 1`, 스피너 1개, 버튼 `onPressed == null`, 스위치 비활성 |
| `ac3_success.png` | 1초 뒤 성공 | **AC2** | `상태: success`, `6주차 실습 자료가 열렸습니다.`, 스피너 0개, 버튼 활성 |
| `ac4_failure.png` | 실패 ON 요청의 실패 | **AC3** | `상태: failure`, `공지를 불러오지 못했습니다.`, `다시 시도`, 스피너 0개 |
| `ac5_retry.png` | 실패 OFF로 재시도 성공 | **AC4** | 재시도 직후 `loading`(이전 오류 0건) → `success`, `요청 횟수: 2` |
| `ac5_single.png` | 로딩 중 연타 | **AC5** | `상태: loading`, `요청 횟수: 1` (연타 2회에도 증가 없음) |

`ac5_single.png`은 `ac2_loading.png`과 거의 같아 보입니다(둘 다 “로딩 중, 요청 1”). 차이는 **그 화면에 이르기 전에 버튼을 두 번 더 눌렀다는 것**이고, 그래서 이 캡처의 값 `요청 횟수: 1`이 AC5의 근거입니다. 숫자가 늘지 않은 사실은 `test/golden_test.dart`의 `expect(_requestLabel(tester), '요청 횟수: 1')`로 확인합니다.

## 로그 파일

| 파일 | 내용 |
|---|---|
| `analyze.txt` | `flutter analyze` 출력 원문 (2026-12-09 17:38:18 KST) |
| `analyze-exit.txt` | 위 명령의 종료 코드 `1` (info 3건, error 0) |
| `analyze-no-fatal-infos.txt` / `-exit.txt` | `flutter analyze --no-fatal-infos` 출력과 종료 코드 `0` |
| `test.txt` | `flutter test` 출력 원문 (2026-12-09 17:44:14 KST), `00:01 +9: All tests passed!` |
| `test-exit.txt` | 위 명령의 종료 코드 `0` |

## 아직 없는 증거 (필요하면 채우기)

| 항목 | 상태 | 채우는 방법 |
|---|---|---|
| 에뮬레이터/실기기 화면 캡처 | **미검증** | `cd week6 && flutter run` 후 초기 → 불러오기 → 성공 / 실패 ON → 실패 / OFF → 재시도 순서로 캡처해 `ac1_initial_device.png` 같은 이름으로 추가 |
| 실제 벽시계 1초 대기 확인 | **미검증** | 위 실행에서 로딩이 눈으로 1초 보이는지 확인 |
| 손가락 연타 | **미검증** | 기기에서 로딩 중 버튼을 여러 번 눌러 `요청 횟수`가 1에서 늘지 않는지 확인 |
