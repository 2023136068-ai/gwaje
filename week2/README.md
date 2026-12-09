# 📝 Week 02 Evidence Pack: 첫 Flutter 앱 실행 및 환경 구성 기록

* **제출자:** 강명진 (2023136068)
* **제출일:** 2026년 9월 8일
* **저장소:** https://github.com/2023136068-ai/week2_first_app (이 저장소의 [week2 폴더](../)에도 같은 파일이 들어 있습니다)

---

## 1. 개발환경 체크리스트

- [x] `git --version`이 정상 실행된다.
- [x] `flutter --version`이 정상 실행된다.
- [x] `flutter doctor -v`에서 Android 개발에 필요한 상태를 설명할 수 있다.
- [x] `flutter devices`에서 사용한 실행 대상을 확인했다.

- **`git --version` · `flutter --version` · `flutter doctor -v` · `flutter devices` 실행 화면:** (직접 채우기)
  <!-- 명진 님 확인 필요: flutter doctor -v 명령과 결과 전체가 보이는 캡처를 evidence/ 폴더에 넣고 여기에 링크해 주세요. -->

### 🔍 `flutter doctor -v` 진단 및 판단 근거

* **Visual Studio 경고:** Windows 데스크톱 C++ 빌드 환경 경고는 학습 목표인 Android/Chrome 웹 실행에 영향이 없어 건너뜁니다.
* **Network resources 경고:** 해외 패키지 서버 접속 제한 에러가 발생하여, 국내 미러 서버 환경 변수(`PUB_HOSTED_URL=https://pub.flutter-io.cn`)를 설정해 해결했습니다.

---

## 2. 첫 앱 실행 결과

- **프로젝트 이름:** week2_first_app
- **수정한 문구:** Hello, Flutter!
- **실행 명령:** `flutter run -d chrome`
- **실행 대상 (Device):** Chrome (web)
- **실행 시각:** 2026년 9월 8일
- **실행 화면 증거:**
  ![첫 앱 실행 화면](./evidence/first_run.png)

---

## 3. GitHub 저장소 및 첫 Commit 정보

- **본인 소유 저장소 링크:** https://github.com/2023136068-ai/week2_first_app
- **정상 실행 상태를 기록한 commit id:** `512309f` (`chore: verify first Flutter run`)
  - 이 커밋에 앱 화면을 만든 코드(`lib/main.dart`, `Text('Hello, Flutter!')`)가 들어 있고, 이후 커밋에서 코드는 바뀌지 않았습니다. 화면 증거 사진은 `0c991bc`(`docs: add evidence screenshot`)에 추가되었습니다.

---

## 4. 학습기록

| 항목 | 작성 내용 |
|---|---|
| **목표** | Chrome 웹 브라우저 및 Android 실행 환경에서 첫 Flutter 앱을 성공적으로 띄우고 실행 증거를 남기려 했습니다. |
| **관찰** | `flutter doctor -v` 실행 시 Android toolchain은 정상 동의되었으나 `pub.dev` 네트워크 소켓 연결 에러가 발견되었습니다. |
| **원인** | 해외 패키지 서버(`pub.dev`) 접속 제한으로 인해 필수 기본 패키지(`flutter_lints`) 수신이 멈췄던 것이 원인이었습니다. |
| **행동** | Windows 사용자 환경 변수에 공식 Flutter 미러 서버(`https://pub.flutter-io.cn`)를 설정하고 `flutter clean` 후 `flutter pub get`을 재실행했습니다. |
| **결과** | 패키지가 정상 수신되어 `Got dependencies!`를 확인했고, `flutter run -d chrome`으로 앱 화면 출력에 성공했습니다. |
| **다음** | 3주차에 진행될 Flutter 프로젝트 디렉터리 내부 구조와 요구사항 컨텍스트 설계를 미리 살펴볼 예정입니다. |

---

## 5. 🔍 정적 분석 결과

* **실행 일시:** 2026-12-09 (KST)
* **실행 환경:** Flutter 3.50.2 (stable) / Dart 3.14.2, Linux 컨테이너
* **실행 명령:** `flutter pub get` → `flutter analyze` (week2 디렉터리에서 순서대로 실행)
* **종료 코드:** `flutter pub get` **0**, `flutter analyze` **1**
* **검출 건수:** error **0** / warning **1** / info **1** (합계 2건)

| 구분 | 위치 | 내용 |
|---|---|---|
| warning | `analysis_options.yaml:1:10` | `include_file_not_found` — `package:flutter_lints/flutter.yaml`을 찾을 수 없음 |
| info | `lib/main.dart:1:1` | `deprecated_member_use` — `package:flutter/material.dart`가 deprecated (대체: `package:material_ui/material_ui.dart`) |

* **해석**
  * `pubspec.yaml`의 SDK 제약이 `^3.13.3`이라 이 환경(Dart 3.14.2)에서 의존성 해석이 그대로 성공했습니다(`Changed 25 dependencies!`). SDK 제약 때문에 `pub get`이 실패한 주차는 없습니다.
  * warning은 이 주차 `pubspec.yaml`에서 `flutter_lints` 의존성이 주석 처리되어 있어 `analysis_options.yaml`의 include가 해석되지 않은 것입니다. 지시에 따라 `pubspec.yaml`은 고치지 않았습니다.
  * info는 현재 SDK가 `package:flutter/material.dart`를 deprecated로 표시하는 정상 동작입니다. 코드를 고쳐 없애지 않고 사실대로 적었습니다(코드 수정 없음).
* **원문 기록:** [`evidence/analyze.txt`](./evidence/analyze.txt) · [`evidence/analyze-exit.txt`](./evidence/analyze-exit.txt) · [`evidence/pub-get.txt`](./evidence/pub-get.txt) · [`evidence/pub-get-exit.txt`](./evidence/pub-get-exit.txt) · [`evidence/environment.txt`](./evidence/environment.txt)
* **참고:** `flutter pub get` 실행 중 `pubspec.lock`의 해석 버전만 로컬에서 갱신되었고, 코드와 `pubspec.yaml`은 수정하지 않았습니다. 실기기 화면 실행은 별도입니다.
