// 10주차 실버 모드 첫 화면의 화면 증거(PNG)를 만드는 위젯 테스트.
//
// 실제 앱(`SilverModeApp` → `KioskScreen`)을 폰 크기(1080x2001, DPR 3.0 → 논리 360x667)로 띄우고
// AC1(첫 화면) → AC2(메뉴 선택) → AC3(일반 화면 전환) → AC4(직원 도움 요청) → AC5(10초 전 안내·복귀) 순서로
// 화면을 evidence/에 PNG로 저장한다.
//
// 제한시간 타이머가 1초마다 화면을 다시 그리므로 pumpAndSettle 대신 pump를 쓴다(멈추지 않는다).
//
// 이 캡처는 "위젯 테스트 렌더링 캡처"다. 에뮬레이터·실기기 화면 캡처가 아니다.
//
// 실행:
//   flutter test --update-goldens test/golden_test.dart   (PNG 생성/갱신)
//   flutter test test/golden_test.dart                    (생성된 PNG와 비교 검증)

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:silvermode_kiosk/main.dart';
import 'package:silvermode_kiosk/widgets/menu_card.dart';

import 'support/test_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('AC1~AC4 화면을 캡처한다', (tester) async {
    // 테스트 본문(테스트 바인딩이 준비된 뒤)에서 폰트를 등록한다.
    await loadNotoSansKr();
    await loadMaterialIcons();

    // 논리 360x667 @3x. 물리 높이를 정확히 2000으로 두면 이 SDK(Flutter 3.50.2)의
    // 위젯 테스트 렌더러가 아이콘 글리프를 .notdef 네모로 그리는 문제가 있어(2000에서만 발생,
    // 1999·2001에서는 정상) 1px 키운 2001로 캡처한다. 앱 코드·레이아웃·문구·숫자는 그대로다.
    tester.view.physicalSize = const Size(1080, 2001);
    tester.view.devicePixelRatio = 3.0; // 논리 360 x 667
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SilverModeApp());
    await tester.pump();

    // AC1: 앱을 켜면 실버 모드 첫 화면 — 큰 제목, 전환 버튼, 대표 메뉴 4개, 빈 선택 요약.
    expect(find.text('어르신 쉬운 화면'), findsOneWidget);
    expect(find.byType(MenuCard), findsNWidgets(4));
    expect(find.text('아직 고른 메뉴가 없습니다'), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../evidence/ac1_initial.png'),
    );

    // AC2: '불고기 덮밥' 카드를 한 번 탭 → 선택한 메뉴 1개와 가격이 하단 요약에 보인다.
    await tester.tap(find.byKey(const Key('menu-card-bulgogi')));
    await tester.pump();

    expect(find.text('선택한 메뉴: 불고기 덮밥 1개\n9,000원'), findsOneWidget);
    expect(find.text('1개'), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../evidence/ac2_selected.png'),
    );

    // AC3: '일반 화면으로' 전환 → 같은 메뉴가 작은 글씨·낮은 대비로 보인다(선택은 유지).
    await tester.tap(find.byKey(const Key('mode-toggle')));
    await tester.pump();

    expect(find.text('메뉴 선택'), findsOneWidget);
    expect(find.text('어르신 쉬운 화면으로'), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../evidence/ac3_normal_mode.png'),
    );

    // 다시 실버 모드로 돌아와 '직원 도움 요청'을 탭한다.
    await tester.tap(find.byKey(const Key('mode-toggle')));
    await tester.pump();
    expect(find.text('어르신 쉬운 화면'), findsOneWidget);

    // AC4: 직원 도움 요청 → 호출 안내가 뜨고 버튼이 '직원 호출됨'으로 바뀐다.
    await tester.tap(find.byKey(const Key('staff-call-button')));
    await tester.pump();

    expect(find.text('직원을 불렀습니다'), findsOneWidget);
    expect(find.text('잠시만 기다려 주세요'), findsOneWidget);
    expect(find.text('직원 호출됨'), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../evidence/ac4_staff_call.png'),
    );
  });

  // 12주차에 추가한 무입력 제한시간(120초) 화면. 실제로 2분을 기다리지 않고
  // 위젯 테스트의 가짜 시간을 110초·10초 진행시켜 확인한다.
  testWidgets('AC5 10초 전 안내와 처음 화면 복귀를 캡처한다', (tester) async {
    await loadNotoSansKr();
    await loadMaterialIcons();

    tester.view.physicalSize = const Size(1080, 2001);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SilverModeApp());
    await tester.pump();

    // 메뉴를 하나 고른 뒤 110초 동안 아무 입력도 하지 않는다 → 남은 시간 10초.
    await tester.tap(find.byKey(const Key('menu-card-bulgogi')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 110));

    expect(find.byKey(const Key('idle-warning')), findsOneWidget);
    expect(find.text('곧 처음 화면으로 돌아갑니다'), findsOneWidget);
    expect(find.text('10초 남았습니다'), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../evidence/ac5_warning.png'),
    );

    // 남은 10초가 지나면 선택이 지워지고 처음 화면으로 돌아온다.
    await tester.pump(const Duration(seconds: 10));

    expect(find.text('처음 화면으로 돌아왔습니다'), findsOneWidget);
    expect(find.text('아직 고른 메뉴가 없습니다'), findsOneWidget);
    expect(find.text('0개'), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../evidence/ac5_reset.png'),
    );
  });
}
