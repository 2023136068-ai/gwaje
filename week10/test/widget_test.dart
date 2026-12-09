// 실버 모드 키오스크 첫 화면의 완료 기준(AC1~AC4)을 위젯 테스트로 확인한다.
//
// 이 파일은 화면을 실제로 그려서(위젯 트리 렌더링) 문구·개수·글자 크기·상태 변화를 검사한다.
// 화면 캡처(PNG)는 test/golden_test.dart가 만든다.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:silvermode_kiosk/main.dart';
import 'package:silvermode_kiosk/models/menu_item.dart';
import 'package:silvermode_kiosk/theme/kiosk_style.dart';
import 'package:silvermode_kiosk/widgets/menu_card.dart';

import 'support/test_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await loadNotoSansKr();
  });

  /// 앱을 폰 크기(논리 360x667)로 띄운다. 5주차 캡처와 같은 크기다.
  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2001);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const SilverModeApp());
    await tester.pumpAndSettle();
  }

  double fontSizeOf(WidgetTester tester, Finder finder) {
    return tester.widget<Text>(finder).style!.fontSize!;
  }

  group('AC1 — 앱을 켜면 실버 모드 첫 화면', () {
    testWidgets('제목·전환 버튼과 대표 메뉴 4개, 빈 선택 요약이 보인다', (tester) async {
      await pumpApp(tester);

      expect(find.text('어르신 쉬운 화면'), findsOneWidget);
      expect(find.text('일반 화면으로'), findsOneWidget);
      expect(find.text('메뉴를 고르세요'), findsOneWidget);

      // 한 화면의 선택 요소는 메뉴 4개까지.
      expect(find.byType(MenuCard), findsNWidgets(4));
      for (final menu in sampleMenus) {
        expect(find.text(menu.name), findsOneWidget);
      }

      // PRD 9.1에 가격이 있는 메뉴만 숫자를 보여 주고, 없는 메뉴는 '가격 미정'.
      expect(find.text('9,000원'), findsOneWidget);
      expect(find.text('8,500원'), findsOneWidget);
      expect(find.text('가격 미정'), findsNWidgets(2));

      // 빈 상태.
      expect(find.text('아직 고른 메뉴가 없습니다'), findsOneWidget);
      expect(find.text('0개'), findsOneWidget);
    });

    testWidgets('실버 모드에서 보이는 글자는 모두 24pt 이상이다', (tester) async {
      await pumpApp(tester);

      final List<Finder> texts = <Finder>[
        find.text('어르신 쉬운 화면'),
        find.text('일반 화면으로'),
        find.text('메뉴를 고르세요'),
        find.text('불고기 덮밥'),
        find.text('9,000원'),
        find.text('비빔밥'),
        find.text('8,500원'),
        find.text('김치찌개'),
        find.text('돈까스'),
        find.text('가격 미정').first,
        find.text('아직 고른 메뉴가 없습니다'),
        find.text('0개'),
        find.text('빼기'),
        find.text('더하기'),
        find.text('직원 도움 요청'),
      ];

      for (final Finder finder in texts) {
        final String label = (tester.widget<Text>(finder).data) ?? '';
        expect(
          fontSizeOf(tester, finder),
          greaterThanOrEqualTo(24),
          reason: '"$label" 글자가 24pt보다 작다',
        );
      }
    });
  });

  group('AC2 — 메뉴 카드 선택(핵심 행동)', () {
    testWidgets('카드를 누르면 수량 1, 한 번 더 누르면 2, 빼기로 1이 된다', (tester) async {
      await pumpApp(tester);
      final Finder bulgogi = find.byKey(const Key('menu-card-bulgogi'));

      await tester.tap(bulgogi);
      await tester.pump();
      expect(find.text('선택한 메뉴: 불고기 덮밥 1개\n9,000원'), findsOneWidget);
      expect(find.text('1개'), findsOneWidget);
      expect(find.text('아직 고른 메뉴가 없습니다'), findsNothing);

      await tester.tap(bulgogi);
      await tester.pump();
      expect(find.text('선택한 메뉴: 불고기 덮밥 2개\n18,000원'), findsOneWidget);
      expect(find.text('2개'), findsOneWidget);

      await tester.tap(find.byKey(const Key('reduce-button')));
      await tester.pump();
      expect(find.text('선택한 메뉴: 불고기 덮밥 1개\n9,000원'), findsOneWidget);
      expect(find.text('1개'), findsOneWidget);
    });

    testWidgets('더하기 버튼으로도 수량이 늘어난다', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byKey(const Key('menu-card-bibimbap')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('increase-button')));
      await tester.pump();

      expect(find.text('선택한 메뉴: 비빔밥 2개\n17,000원'), findsOneWidget);
      expect(find.text('2개'), findsOneWidget);
    });

    testWidgets('다른 메뉴를 누르면 선택이 옮겨 가고 수량은 1부터 다시 센다', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byKey(const Key('menu-card-bulgogi')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('menu-card-bulgogi')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('menu-card-donkatsu')));
      await tester.pump();

      expect(find.text('선택한 메뉴: 돈까스 1개\n가격 미정'), findsOneWidget);
      expect(find.text('1개'), findsOneWidget);
    });

    testWidgets('가격이 없는 메뉴는 숫자를 만들지 않고 가격 미정으로 표시한다', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byKey(const Key('menu-card-kimchi')));
      await tester.pump();

      expect(find.text('선택한 메뉴: 김치찌개 1개\n가격 미정'), findsOneWidget);
    });

    testWidgets('수량 1에서 빼기를 누르면 0·음수가 아니라 선택이 해제된다', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byKey(const Key('menu-card-bibimbap')));
      await tester.pump();
      expect(find.text('1개'), findsOneWidget);

      await tester.tap(find.byKey(const Key('reduce-button')));
      await tester.pump();

      expect(find.text('아직 고른 메뉴가 없습니다'), findsOneWidget);
      expect(find.text('0개'), findsOneWidget);
      expect(find.textContaining('-'), findsNothing);
    });
  });

  group('AC3 — 일반 화면 전환', () {
    testWidgets('일반 화면으로 바꾸면 같은 메뉴가 작은 글씨로 보이고, 다시 누르면 실버로 돌아온다', (tester) async {
      await pumpApp(tester);
      final double silverMenuNameSize = fontSizeOf(tester, find.text('불고기 덮밥'));

      await tester.tap(find.byKey(const Key('mode-toggle')));
      await tester.pumpAndSettle();

      expect(find.text('메뉴 선택'), findsOneWidget);
      expect(find.text('어르신 쉬운 화면으로'), findsOneWidget);
      expect(find.byType(MenuCard), findsNWidgets(4));
      final double normalMenuNameSize = fontSizeOf(tester, find.text('불고기 덮밥'));
      expect(normalMenuNameSize, lessThan(24));
      expect(normalMenuNameSize, lessThan(silverMenuNameSize));

      await tester.tap(find.byKey(const Key('mode-toggle')));
      await tester.pumpAndSettle();

      expect(find.text('어르신 쉬운 화면'), findsOneWidget);
      expect(fontSizeOf(tester, find.text('불고기 덮밥')), greaterThanOrEqualTo(24));
    });

    testWidgets('모드를 바꿔도 선택한 메뉴와 수량은 그대로 남는다', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byKey(const Key('menu-card-bulgogi')));
      await tester.pump();

      await tester.tap(find.byKey(const Key('mode-toggle')));
      await tester.pumpAndSettle();

      expect(find.text('선택한 메뉴: 불고기 덮밥 1개\n9,000원'), findsOneWidget);
    });
  });

  group('AC4 — 직원 도움 요청', () {
    testWidgets('누르면 화면 안내가 뜨고 버튼이 호출됨으로 바뀐다(중복 없음)', (tester) async {
      await pumpApp(tester);
      expect(find.byKey(const Key('staff-notice')), findsNothing);

      await tester.tap(find.byKey(const Key('staff-call-button')));
      await tester.pump();

      expect(find.byKey(const Key('staff-notice')), findsOneWidget);
      expect(find.text('직원을 불렀습니다'), findsOneWidget);
    expect(find.text('잠시만 기다려 주세요'), findsOneWidget);
      expect(find.text('직원 호출됨'), findsOneWidget);
      expect(find.text('직원 도움 요청'), findsNothing);

      // 한 번 더 눌러도 호출 표시가 늘어나지 않는다.
      await tester.tap(find.byKey(const Key('staff-call-button')));
      await tester.pump();
      expect(find.byKey(const Key('staff-notice')), findsOneWidget);
      expect(find.text('직원 호출됨'), findsOneWidget);
    });
  });

  group('테마와 데이터', () {
    test('실버 모드 글자·배경 대비는 7:1 이상이다', () {
      expect(
        contrastRatio(KioskStyle.silver.titleColor, KioskStyle.silver.backgroundColor),
        greaterThanOrEqualTo(7),
      );
      expect(
        contrastRatio(KioskStyle.silver.bodyColor, KioskStyle.silver.backgroundColor),
        greaterThanOrEqualTo(7),
      );
      expect(
        contrastRatio(KioskStyle.silver.priceColor, KioskStyle.silver.cardColor),
        greaterThanOrEqualTo(7),
      );
    });

    test('일반 모드 대비는 실버 모드보다 낮다', () {
      final double silver = contrastRatio(
        KioskStyle.silver.titleColor,
        KioskStyle.silver.backgroundColor,
      );
      final double normal = contrastRatio(
        KioskStyle.normal.titleColor,
        KioskStyle.normal.backgroundColor,
      );
      expect(normal, lessThan(silver));
    });

    test('가격 표기와 대표 메뉴 4개', () {
      expect(formatWon(9000), '9,000');
      expect(formatWon(18000), '18,000');
      expect(formatWon(8500), '8,500');

      expect(sampleMenus.length, 4);
      expect(sampleMenus[0].priceLabel, '9,000원');
      expect(sampleMenus[1].priceLabel, '8,500원');
      expect(sampleMenus[2].price, isNull);
      expect(sampleMenus[2].priceLabel, '가격 미정');
      expect(sampleMenus[3].priceLabel, '가격 미정');
    });
  });
}
