# week10 화면 증거와 검사 로그

이 폴더의 PNG 6장은 **위젯 테스트 렌더링 캡처**입니다. 에뮬레이터나 실제 키오스크 기기 화면을 캡처한 것이 아닙니다.
`test/golden_test.dart`가 앱 위젯(`SilverModeApp` → `KioskScreen`)을 논리 360×667(물리 1080×2001, DPR 3.0)로
렌더링해 저장한 파일이며, 같은 테스트를 다시 실행하면 이 PNG와 비교해 화면이 바뀌었는지 검사합니다.
`ac6_warning.png`는 실제로 2분을 기다리지 않고 위젯 테스트의 가짜 시간을 110초 진행시켜 찍은 것입니다(`pump(Duration(...))`).
제한시간 화면의 캡처일 뿐, 실제 기기에서 120초를 기다린 기록이 아닙니다.

| 파일 | 찍은 상태 | 대응 AC |
| --- | --- | --- |
| `ac1_initial.png` | 앱을 켠 직후 — 일반 모드 카페 화면(제목·실버 모드 버튼·3단계 탭·칩·메뉴 6개·빈 장바구니) | AC1 |
| `ac2_cart.png` | 아메리카노를 두 번 담은 상태(장바구니 2개 · 6,000원) | AC2 |
| `ac3_step2.png` | 2 수량 확인 단계(수량 2·줄 금액 6,000원·합계 6,000원) | AC4 |
| `ac4_step3.png` | 3 결제 완료 단계('주문이 완료되었습니다'·주문번호 1번·총 6,000원) | AC5 |
| `ac5_silver.png` | 실버 모드 메뉴 화면(24pt 이상 큰 글씨·1열 목록·수량 확인·직원 도움 요청) | AC6 |
| `ac6_warning.png` | 실버 모드에서 110초 입력이 없어 남은 시간이 10초가 된 상태(노란 복귀 안내 띠) | AC7 |

## 로그

| 파일 | 명령 | 종료 코드 | 요약 |
| --- | --- | --- | --- |
| `pub_get.txt` | `flutter pub get` | 0 (`pub_get-exit.txt`) | 의존성 설치 완료(외부 패키지 추가 없음) |
| `analyze.txt` | `flutter analyze` | 1 (`analyze-exit.txt`) | 오류 0 · 경고 0 · 정보 8 (모두 `deprecated_member_use`: 이 SDK가 `package:flutter/material.dart` 대신 `package:material_ui/material_ui.dart`를 쓰라고 알리는 정보 메시지) |
| `analyze_no_fatal_infos.txt` | `flutter analyze --no-fatal-infos` | 0 (`analyze_no_fatal_infos-exit.txt`) | 같은 결과, 정보 메시지를 실패로 세지 않음 |
| `format.txt` | `dart format lib test` | 0 (`format-exit.txt`) | 11개 파일 검사, 변경 0 |
| `golden_update.txt` | `flutter test --update-goldens test/golden_test.dart` | 0 (`golden_update-exit.txt`) | 위 PNG 6장 생성·갱신 |
| `test.txt` | `flutter test --concurrency=1` | 0 (`test-exit.txt`) | **31개 통과** (위젯 22 + 단위 6 + 캡처 3), 실패 0 |
| `build_web.txt` | `flutter build web --release` | 0 (`build_web-exit.txt`) | 웹 릴리스 빌드 성공(35.3초) — 앱이 실제 실행 대상으로 컴파일됨 |

`flutter test`를 기본(병렬) 설정으로 실행하면 이 작업 환경의 `/tmp`가 부족해 테스트 컴파일러가
`No space left on device`로 실패합니다. 그래서 `--concurrency=1`로 한 파일씩 실행해 31개 통과를 확인했습니다.
일반 PC에서는 기본 설정으로도 같은 테스트가 실행됩니다.

## 재설계 전 기록

카페 화면으로 다시 만들기 전(실버 모드 4개 메뉴 화면)의 캡처 6장은 `before-redesign/`에, 그때의 검사 로그는
같은 폴더의 `*-before-redesign.txt`로 남겨 두었습니다. 지금 앱 화면과는 다르므로 화면 근거로 쓰지 않습니다.
