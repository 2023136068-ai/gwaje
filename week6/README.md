# 📨 Week 06: 비동기 공지 앱 (loading / success / failure)

* **제출자:** 2023136068 강명진
* **저장소:** https://github.com/2023136068-ai/gwaje (`week6/`)
* **과제:** 6주차 과제 — 로딩·성공·실패가 구분되는 기능과 검증 기록

## 1. 이번 주차에 만든 것

| 파일 | 내용 |
|---|---|
| `lib/main.dart` | 제공된 `starter_main.dart`를 그대로 시작점으로 쓰고 `loadNotice()`의 `TODO_START`·`TODO_SUCCESS`·`TODO_FAILURE` 세 곳만 채웠다. `LoadStatus { idle, loading, success, failure }` 전이, 1초 지연 모의 서비스 `fetchNotice({required bool fail})`, 실패 스위치, 요청 횟수, `mounted` 검사, 중복 요청 차단은 제공 코드 그대로다. |
| `test/notice_test.dart` | 제공된 테스트를 그대로 넣고 import 경로만 `package:week06_notice_app/main.dart`로 맞췄다. 단정문은 손대지 않았다. |
| `test/golden_test.dart` | 같은 화면을 `flutter test`로 렌더해 상태별 PNG를 남기는 보조 테스트(직접 작성). `evidence/*.png`를 만든다. |
| `tool_contract.md` | `도구_계약.md` 양식에 실제 값(경로·명령·종료 코드·로그)을 채운 계약과 실행 기록 |
| `ac_check.md` | AC1–AC5 관측·통과 여부 표, 중복 클릭 전후 요청 횟수 표 |
| `prompt_comparison.md` | 요청 A/B 비교 — 2026-12-09 Pickle(돕는 비서), 모델 표시명 미표기로 받은 두 응답의 원문 발췌·기록표·선택한 요청과 이유, 그리고 조건과 한계. 두 응답 모두 실행하지 않아 AC1–AC5는 `미검증` |
| `learning.md` | await 전후 상태 변화, Future/Stream 차이, 오류 처리, 검증의 한계, 동시성/병렬성, 선택 활동 실행 기록 |
| `evidence/` | 상태별 렌더 캡처 6장, `analyze.txt`, `test.txt`와 종료 코드 파일, 캡처 목록 `README.md` |
| 플랫폼 골격 | 5주차 프로젝트 구조를 복사해 `android/ ios/ web/ windows/ linux/ macos/ .metadata analysis_options.yaml .gitignore`를 두고 이름을 `week06_notice_app` / `week06NoticeApp` / `Week06 Notice App`으로 바꿨다. Android `MainActivity.kt`도 `com/example/week06_notice_app/`으로 옮겼다. |

### 코드에서 바꾼 것 (세 곳)

```dart
// TODO_START — 이전 결과·오류를 지우고 기다림을 표시
setState(() {
  _status = LoadStatus.loading;
  _notice = null;
  _error = null;
});

// TODO_SUCCESS — 받은 본문을 저장
setState(() {
  _notice = text;
  _status = LoadStatus.success;
});

// TODO_FAILURE — 사용자 안내를 저장 (원인 문자열은 debugPrint로 남김)
setState(() {
  _error = '공지를 불러오지 못했습니다.';
  _status = LoadStatus.failure;
});
```

`_error` 문구는 실습 문서(6주차_실습.md “실패 안내: `공지를 불러오지 못했습니다.`”)와 제공된 테스트의 `find.text('공지를 불러오지 못했습니다.')`에 맞춰 정확히 그 문장만 저장한다. `find.text`는 완전 일치라 뒤에 문장을 덧붙이면 테스트가 실패한다(아래 4절 참고). 원인 문자열(`NOTICE_UNAVAILABLE`)은 제공 코드의 `debugPrint('NOTICE_LOAD_FAILED: $error')`로 콘솔에 남는다.

## 2. 실행 방법 (재현)

Flutter SDK가 설치된 PC에서:

```bat
cd week6
flutter pub get
flutter run -d chrome          :: 또는 flutter run -d windows / 실기기
flutter analyze
flutter test
```

이 환경에서 실제로 확인한 버전은 **Flutter 3.50.2 (stable) / Dart 3.14.2 / Linux x86_64**이다.
`assets/fonts/NotoSansKR.ttf`는 `test/golden_test.dart`에서 한글 캡처용으로만 쓰는 폰트 자원이다.

## 3. 명세 ↔ 제출물 대응

| 과제 요구 | 이 제출물에서의 위치 |
|---|---|
| 구현한 `lib/main.dart`와 재현 가능한 실행 방법 | `lib/main.dart`, 이 문서 2절, `pubspec.yaml`·`pubspec.lock` |
| AC1–AC5의 실제 관측과 통과·실패·미검증 표시 | `ac_check.md` (관측값: 상태 enum 이름, 요청 횟수) |
| 로딩·성공·실패·재시도 화면 | `evidence/ac2_loading.png`, `ac3_success.png`, `ac4_failure.png`, `ac5_retry.png` — **위젯 테스트 렌더링 캡처** |
| 중복 클릭 전후 요청 횟수 | `ac_check.md`의 요청 횟수 표, `evidence/ac5_single.png`, `test/golden_test.dart`의 ‘AC5 · 로딩 중 연타’ 테스트 |
| 실제 요청 A/B, 사용 모델, 응답 차이, 선택 이유 | `prompt_comparison.md` — 2026-12-09 Pickle(돕는 비서), 모델 표시명 미표기. 선택한 요청 B와 이유 기록(두 응답의 변경 함수는 사실상 같고 차이는 설명·실패 문구) |
| 도구 계약, analyze 원문과 종료 코드 | `tool_contract.md`, `evidence/analyze.txt`, `evidence/analyze-exit.txt` |
| 자신의 설명: await 전후 상태, 오류 처리, 검증의 한계 | `learning.md` |
| 개인 저장소와 제출 commit 링크 | https://github.com/2023136068-ai/gwaje/tree/main/week6 (commit SHA는 제출 시점 기록) |
| 스크린샷 이름과 AC 번호 연결 | `evidence/README.md` |

## 4. 실행 검증 결과 (2026-12-09, 실제 로그)

| 명령 | 종료 코드 | 결과 | 로그 |
|---|---|---|---|
| `flutter pub get` | 0 | 의존성 27개 준비 | (stdlib pub.dev 캐시) |
| `flutter analyze` | **1** | **error 0 / warning 0 / info 3** — 셋 다 `deprecated_member_use`(`package:flutter/material.dart`가 이 SDK에서 deprecated) | `evidence/analyze.txt`, `evidence/analyze-exit.txt` |
| `flutter analyze --no-fatal-infos` | **0** | 같은 info 3건을 출력하되 종료 코드 0 | `evidence/analyze-no-fatal-infos.txt`, `evidence/analyze-no-fatal-infos-exit.txt` |
| `flutter test` | **0** | **9개 테스트 모두 통과** (제공 3개 + golden 6개) | `evidence/test.txt`, `evidence/test-exit.txt` |

푸시한 커밋(`f8299c3`)을 **새로 클론해 같은 명령을 다시 실행**하여 위 결과가 저장소의 코드에서도 그대로 나오는 것을 확인했다(2026-12-09). 저장된 golden PNG도 재렌더 결과와 일치해 비교가 통과했다.

* analyze 원문(요약 없이):

```text
Analyzing week6...

   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/main.dart:1:1 • deprecated_member_use
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • test/golden_test.dart:5:1 • deprecated_member_use
   info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • test/notice_test.dart:1:1 • deprecated_member_use

3 issues found. (ran in 9.8s)
```

* info 3건의 원인은 코드 결함이 아니라 **Flutter 3.50.2가 `package:flutter/material.dart`를 deprecated로 표시**하기 때문이다. 실습이 `material.dart`를 쓰도록 정해져 있어 import를 바꾸지 않았고, 분석 옵션으로 경고를 숨기지도 않았다. 수업 환경의 SDK(3.13~3.14대)에서는 나오지 않을 수 있다.
* `test/notice_test.dart`의 실패 이력: `TODO_FAILURE`의 안내 문장을 `공지를 불러오지 못했습니다. 다시 시도해 주세요. (Exception: NOTICE_UNAVAILABLE)`처럼 길게 두면 `notice_test.dart:31`의 `find.text('공지를 불러오지 못했습니다.')`가 0건으로 잡혀 실패한다(실제 확인). 그래서 안내 문장을 실습 문서의 문장과 정확히 일치시켰다.

## 5. 캡처에 대한 정직한 표기

`evidence/*.png`는 **에뮬레이터나 실기기 화면 캡처가 아니라, `flutter test`가 실제 앱 위젯(`NoticePage`)을 렌더링해 남긴 위젯 테스트 렌더링 캡처**다.
`test/golden_test.dart`에서 1080×2000 물리 픽셀(DPR 3.0, 논리 360×666.7) 뷰포트에 앱과 같은 테마(`colorSchemeSeed: Colors.teal`, Material 3)로 화면을 띄우고 각 단계의 `상태:`·`요청 횟수:` 텍스트를 `expect`로 확인한 뒤 `matchesGoldenFile`로 PNG를 저장했다. 한글 폰트는 `assets/fonts/NotoSansKR.ttf`를 `FontLoader`로 올려 네모(tofu)가 나오지 않는 것을 이미지로 확인했다.

## 6. 미검증 / 남은 일

| 항목 | 상태 | 채우는 방법 |
|---|---|---|
| 에뮬레이터·실기기에서의 실제 화면 | **미검증** | `cd week6 && flutter run -d chrome`(또는 실기기)로 실행해 같은 순서로 캡처 |
| 요청 A/B 실제 응답과 비교 | **완료(2026-12-09 기록)** | `prompt_comparison.md` 2장. 두 응답 모두 파일 변경·명령 실행 없이 받은 답변이라 AC1–AC5는 `미검증`으로 남아 있음 |
| 학생 PC(Windows·cmd)에서의 analyze 종료 코드 | **미검증** | 이 환경은 Linux·Flutter 3.50.2였다. 수업 환경에서 `flutter analyze`를 다시 실행해 종료 코드를 갱신 |
| 1초 지연의 체감(실제 대기) | **미검증** | 테스트는 가상 시간(`pump(Duration)`)으로 진행하므로 실제 1초 벽시계 대기는 실행 화면에서 확인 |
| 선택 활동(Stream·isolate) | 실행함(아래 `learning.md`) | 이 환경(Dart VM, Linux)에서 `dart run`으로 실행한 출력이며 학생 PC 실행은 아니다 |
