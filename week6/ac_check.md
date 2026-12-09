# AC 검증표 — 6주차 비동기 공지 앱

* 관측 도구: `flutter test` (위젯 테스트가 실제 앱 위젯을 렌더링하고 `Key('status')`·`Key('requests')` 텍스트를 직접 읽음)
* 관측 시각: 2026-12-09 17:44:14 KST / 결과: `All tests passed!` (9개), 로그 `evidence/test.txt`
* **이 표의 “관측”은 위젯 테스트 렌더링에서 읽은 값이다. 에뮬레이터·실기기 화면은 확인하지 않았다(맨 아래 표).**

## 1. AC1–AC5

| AC | 재현 순서 | 기대 행동 | 실제 관측 (위젯 테스트) | 판정 | 증거 |
|---|---|---|---|---|---|
| **AC1** | 실패 스위치 OFF 상태에서 `공지 불러오기` 1회 | 요청 직후 loading, 진행 표시, 버튼 잠금, 이전 결과·오류 제거 | `상태: loading`, `요청 횟수: 1`, `CircularProgressIndicator` 1개, `FilledButton.onPressed == null`(잠김), 스위치도 비활성 | **통과** | `evidence/ac2_loading.png`, `golden_test.dart` ‘AC1 · 요청 직후 loading’ |
| **AC2** | 1초 대기 | success, 공지 본문 표시, 로딩 종료, 버튼 활성화 | `상태: success`, `6주차 실습 자료가 열렸습니다.` 1건, `CircularProgressIndicator` 0개, `onPressed != null` | **통과** | `evidence/ac3_success.png`, `golden_test.dart` ‘AC2 · 1초 뒤 success’ |
| **AC3** | `실패 상황 만들기` ON → 요청 | failure, 안내 문구, `다시 시도` 버튼, 로딩 종료 | `상태: failure`, `공지를 불러오지 못했습니다.` 1건, `다시 시도` 1건, 스피너 0개, 콘솔 `NOTICE_LOAD_FAILED: Exception: NOTICE_UNAVAILABLE` | **통과** | `evidence/ac4_failure.png`, `golden_test.dart` ‘AC3 · 실패 ON 요청’ |
| **AC4** | 실패 스위치 OFF로 바꾸고 재시도 | 새 loading 뒤 success, 이전 오류 제거 | 재시도 직후 `상태: loading`이며 `공지를 불러오지 못했습니다.` 0건(이전 오류 제거), 1초 뒤 `상태: success`, `요청 횟수: 2` | **통과** | `evidence/ac5_retry.png`, `golden_test.dart` ‘AC4 · 실패 OFF로 재시도’ |
| **AC5** | 로딩 중 `공지 불러오기` 연속 클릭 | 버튼 잠김, 요청 횟수 한 번만 증가 | 로딩 중 2회 더 탭 → `상태: loading` 유지, `요청 횟수: 1` 그대로, 완료 뒤에도 `요청 횟수: 1` | **통과** | `evidence/ac5_single.png`, `golden_test.dart` ‘AC5 · 로딩 중 연타’ |
| **초기 상태** | 앱 시작 | idle, 요청 0, 안내 문구 | `상태: idle`, `요청 횟수: 0`, `버튼을 눌러 공지를 불러오세요.` | **통과** | `evidence/ac1_initial.png` |
| **확장** | 로딩 중 화면 제거 | 예외 없음 | `tester.takeException() == null` (제공 테스트 3번째) | **통과** | `evidence/test.txt` |

### 실패 스위치의 실제 의미 (코드를 먼저 읽고 시나리오를 맞춤)

`_failNext`는 요청을 보낼 때 `final fail = _failNext;`로 복사해 쓰고 **요청 뒤에 저절로 꺼지지 않는다.** 부제(“켜면 다음 요청이 실패합니다.”)와 달리 스위치를 켜 둔 동안 모든 요청이 실패한다. 그래서 AC4의 “재시도 성공”은 스위치를 **다시 눌러 OFF로 되돌린 뒤** 재시도하는 순서로 확인했다. 이 동작은 제공 코드의 계약이므로 고치지 않았다(수정 범위: `loadNotice()`의 TODO 3곳).

## 2. 중복 클릭 전후 요청 횟수

| 단계 | 누른 횟수 | `요청 횟수:` 표시 | 근거 |
|---|---|---|---|
| 시작(idle) | 0 | `요청 횟수: 0` | `_requestCount = 0` |
| `공지 불러오기` 1회 | 1 | `요청 횟수: 1` | `loadNotice()` 진입 시 `_requestCount += 1` |
| 로딩 중 2회 더 연타 | 3 (총 탭) | `요청 횟수: 1` 유지 | 함수 첫 줄 `if (_status == LoadStatus.loading) return;` + `onPressed: loading ? null : loadNotice`로 버튼 비활성 |
| 완료(success) 뒤 | 3 | `요청 횟수: 1` | 연타로 들어온 호출은 첫 줄에서 반환, `fetchNotice`는 1회만 실행 |

* 표시 근거는 코드이고, 같은 값이 실행에서도 나왔다: `golden_test.dart`가 연타 뒤 `상태: loading`·`요청 횟수: 1`, 완료 뒤 `요청 횟수: 1`을 `expect`로 확인했다(통과).
* **실행 미확인 항목:** 실제 기기에서 손가락으로 연타했을 때의 입력 처리(테스트는 `tester.tap` 3회)와, 버튼이 비활성일 때의 시각적 피드백은 에뮬레이터/실기기에서 보지 않았다.

## 3. 에뮬레이터·실기기 관측 (별도)

| 항목 | 상태 | 비고 |
|---|---|---|
| 실기기/에뮬레이터에서 AC1–AC5 육안 확인 | **미검증** | 이 작업 환경에는 디스플레이가 없어 `flutter run` 화면을 띄우지 못했다 |
| `evidence/*.png`의 성격 | **위젯 테스트 렌더링 캡처** | 에뮬레이터 캡처가 아니다. `flutter test --update-goldens test/golden_test.dart`가 실제 위젯을 렌더해 만든 PNG |
| 실제 1초 벽시계 대기 | **미검증** | 테스트는 `pump(Duration(seconds: 1))`로 가상 시간을 진행한다 |
| 기기별 글꼴·레이아웃 차이 | **미검증** | 캡처는 NotoSansKR을 테스트에 올려 만든 화면이다 |

실기기 확인은 `cd week6 && flutter run` 후 같은 순서(초기 → 불러오기 → 성공 / 실패 ON → 실패 / OFF → 재시도)로 한 번 실행하면 채울 수 있다.

## 4. 증거 파일 ↔ AC

| 파일 | 보여 주는 것 | AC |
|---|---|---|
| `evidence/ac1_initial.png` | idle, 요청 0, 안내 문구, 활성 버튼 | 초기 상태 |
| `evidence/ac2_loading.png` | loading, 요청 1, 스피너, 회색(잠긴) 버튼 | AC1 |
| `evidence/ac3_success.png` | success, 본문, 요청 1, 스피너 없음 | AC2 |
| `evidence/ac4_failure.png` | failure, 실패 안내, `다시 시도`, 스위치 ON | AC3 |
| `evidence/ac5_retry.png` | 재시도 뒤 success, 요청 2, 이전 오류 없음 | AC4 |
| `evidence/ac5_single.png` | 로딩 중 연타에도 요청 1 유지 | AC5 |
| `evidence/analyze.txt` (+`-exit.txt`) | analyze 원문과 종료 코드 1 | 도구 계약 |
| `evidence/test.txt` (+`-exit.txt`) | 9개 테스트 통과, 종료 코드 0 | AC 검증 근거 |
