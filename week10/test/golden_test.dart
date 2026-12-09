// 카페 키오스크 재설계 화면의 증거(PNG)를 만드는 위젯 테스트.
//
// 실제 앱(`SilverModeApp` → `KioskScreen`)을 폰 크기(1080x2001, DPR 3.0 → 논리 360x667)로 띄우고
// 아래 6장을 evidence/에 PNG로 저장한다.
//
//   ac1_initial.png : 앱을 켠 직후 — 일반 모드 카페 화면(메뉴 6개·빈 장바구니)
//   ac2_cart.png    : 아메리카노를 두 번 담은 뒤 — 장바구니 2개 · 6,000원
//   ac3_step2.png   : 2 수량 확인 단계
//   ac4_step3.png   : 3 결제 완료 단계
//   ac5_silver.png  : 실버 모드 메뉴 화면
//   ac6_warning.png : 실버 모드에서 무입력 10초 전 복귀 안내
//
// 제한시간 타이머가 1초마다 화면을 다시 그리므로 pumpAndSettle 대신 pump를 쓴다(멈추지 않는다).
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

  /// 폰 크기(논리 360x667 @3x)로 앱을 띄운다.
  ///
  /// 물리 높이를 정확히 2000으로 두면 이 SDK(Flutter 3.50.2)의 위젯 테스트 렌더러가
  /// 아이콘 글리프를 .notdef 네모로 그리는 문제가 있어(2000에서만 발생, 1999·2001에서는 정상)
  /// 1px 키운 2001로 캡처한다. 앱 코드·레이아웃·문구·숫자는 그대로다.
  Future<void> pumpApp(WidgetTester tester) async {
    await loadNotoSansKr();
    await loadMaterialIcons();
    tester.view.physicalSize = const Size(1080, 2001);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const SilverModeApp());
    await tester.pump();
  }

  testWidgets('AC1~AC4 일반 모드 화면을 캡처한다', (tester) async {
    await pumpApp(tester);

    // AC1: 앱을 켜면 카페 키오스크 화면 — 제목·실버 모드 버튼·3단계 탭·칩·메뉴 6개·빈 장바구니.
    expect(find.text('스마트 키오스크'), findsOneWidget);
    expect(find.byType(MenuCard), findsNWidgets(6));
    expect(find.text('장바구니 0개 · 0원'), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../evidence/ac1_initial.png'),
    );

    // AC2: 아메리카노를 두 번 담는다 → 장바구니 2개 · 6,000원.
    await tester.tap(find.byKey(const Key('add-button-americano')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('add-button-americano')));
    await tester.pump();

    expect(find.text('장바구니 2개 · 6,000원'), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../evidence/ac2_cart.png'),
    );

    // AC3: 2 수량 확인 단계.
    await tester.tap(find.byKey(const Key('go-step2')));
    await tester.pump();

    expect(find.text('합계 6,000원'), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../evidence/ac3_step2.png'),
    );

    // AC4: 결제하기 → 3 결제 완료 단계.
    await tester.tap(find.byKey(const Key('pay-button')));
    await tester.pump();

    expect(find.text('주문이 완료되었습니다'), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../evidence/ac4_step3.png'),
    );
  });

  testWidgets('AC5 실버 모드 메뉴 화면을 캡처한다', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byKey(const Key('mode-toggle')));
    await tester.pump();

    expect(find.text('어르신 쉬운 화면'), findsOneWidget);
    expect(find.text('1단계 · 메뉴 선택'), findsOneWidget);
    expect(find.byType(MenuCard), findsNWidgets(6));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../evidence/ac5_silver.png'),
    );
  });

  testWidgets('AC6 10초 전 복귀 안내를 캡처한다', (tester) async {
    await pumpApp(tester);

    // 실버 모드로 들어가 메뉴를 하나 담고, 110초 동안 아무 입력도 하지 않는다 → 남은 10초.
    await tester.tap(find.byKey(const Key('mode-toggle')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('add-button-latte')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 110));

    expect(find.byKey(const Key('idle-warning')), findsOneWidget);
    expect(find.text('곧 처음 화면으로 돌아갑니다'), findsOneWidget);
    expect(find.text('10초 남았습니다'), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../evidence/ac6_warning.png'),
    );
  });
}
