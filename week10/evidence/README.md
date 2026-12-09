# week10 화면 증거와 검사 로그

이 폴더의 PNG 6장은 **위젯 테스트 렌더링 캡처**입니다. 에뮬레이터나 실제 키오스크 기기 화면을 캡처한 것이 아닙니다.
`test/golden_test.dart`가 앱 위젯(`SilverModeApp` → `KioskScreen`)을 논리 360×667(물리 1080×2001, DPR 3.0)로
렌더링해 저장한 파일이며, 같은 테스트를 다시 실행하면 이 PNG와 비교해 화면이 바뀌었는지 검사합니다.
`ac5_*.png`는 실제로 2분을 기다리지 않고 위젯 테스트의 가짜 시간을 110초·10초 진행시켜 찍은 것입니다(`pump(Duration(...))`).
제한시간 화면의 캡처일 뿐, 실제 기기에서 120초를 기다린 기록이 아닙니다.

| 파일 | 찍은 상태 | 대응 AC |
| --- | --- | --- |
| `ac1_initial.png` | 앱을 켠 직후 실버 모드 첫 화면 (메뉴 4개, 빈 선택 요약) | AC1 |
| `ac2_selected.png` | '불고기 덮밥' 카드를 한 번 눌러 수량 1이 된 상태 | AC2 |
| `ac3_normal_mode.png` | '일반 화면으로'를 눌러 작은 글씨·낮은 대비 화면으로 바뀐 상태(선택 유지) | AC3 |
| `ac4_staff_call.png` | '직원 도움 요청'을 눌러 호출 안내가 뜨고 버튼이 '직원 호출됨'이 된 상태 | AC4 |
| `ac5_warning.png` | 메뉴를 고른 뒤 110초 동안 입력이 없어 남은 시간이 10초가 된 상태(노란 복귀 안내 띠) | AC5 |
| `ac5_reset.png` | 120초가 지나 처음 화면으로 돌아온 상태(선택 없음·수량 0개·'처음 화면으로 돌아왔습니다') | AC5 |

## 로그

| 파일 | 명령 | 종료 코드 | 요약 |
| --- | --- | --- | --- |
| `pub_get.txt` | `flutter pub get` | 0 | 의존성 27개 설치 |
| `analyze.txt` | `flutter analyze` | 1 | 오류 0 · 경고 0 · 정보 6 (모두 `deprecated_member_use`: 이 SDK가 `package:flutter/material.dart` 대신 `package:material_ui/material_ui.dart`를 쓰라고 알리는 정보 메시지) |
| `analyze_no_fatal_infos.txt` | `flutter analyze --no-fatal-infos` | 0 | 같은 결과, 정보 메시지를 실패로 세지 않음 |
| `format.txt` | `dart format lib test` | 0 | 4개 파일 형식 정리 |
| `test.txt` | `flutter test --concurrency=1` | 0 | 21개 통과 (위젯 테스트 19 + 캡처 테스트 2) — 13주차에 단위 테스트 4건을 더해 지금은 25개다(`../../week13/evidence/test_all.txt`) |
| `golden_update.txt` | `flutter test --update-goldens test/golden_test.dart` | 0 | 위 PNG 4장 생성·갱신 |
| `build_web.txt` | `flutter build web --release` | 0 | 웹 릴리스 빌드 성공(37.9초) — 앱이 실제 실행 대상으로 컴파일됨 |

`flutter test`를 기본(병렬) 설정으로 실행하면 이 작업 환경의 `/tmp`(128MB)가 부족해 테스트 컴파일러가
`No space left on device`로 실패합니다. 그래서 `--concurrency=1`로 한 파일씩 실행해 21개 통과를 확인했습니다(13주차 재실행에서는 25개 — `../../week13/evidence/test_all.txt`).
일반 PC에서는 기본 설정으로도 같은 테스트가 실행됩니다.
