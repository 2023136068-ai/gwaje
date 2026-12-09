// 카페 키오스크 재설계 후의 완료 기준을 위젯 테스트로 확인한다.
//
// 이 파일은 화면을 실제로 그려서(위젯 트리 렌더링) 문구·개수·글자 크기·상태 변화를 검사한다.
// 화면 캡처(PNG)는 test/golden_test.dart가 만든다.
//
// 구조: 일반 모드(앱 시작 화면, 사용자가 만든 카페 화면) → 1 메뉴 선택 → 2 수량 확인 → 3 결제 완료,
//       실버 모드(큰 글씨·고대비) 전환/복귀, 무입력 120초 제한시간.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:silvermode_kiosk/main.dart';
import 'package:silvermode_kiosk/models/menu_catalog.dart';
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
  /// [idleSeconds]·[warningSeconds]는 제한시간을 짧게 줄여 확인할 때 쓴다(기본 120·10초).
  Future<void> pumpApp(
    WidgetTester tester, {
    int idleSeconds = 120,
    int warningSeconds = 10,
  }) async {
    tester.view.physicalSize = const Size(1080, 2001);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      SilverModeApp(idleSeconds: idleSeconds, warningSeconds: warningSeconds),
    );
    // 제한시간 타이머가 1초마다 화면을 다시 그리므로 pumpAndSettle 대신 pump를 쓴다.
    await tester.pump();
  }

  double fontSizeOf(WidgetTester tester, Finder finder) {
    return tester.widget<Text>(finder).style!.fontSize!;
  }

  /// 지금 화면에 그려진 모든 Text의 글자 크기가 [min] 이상인지 검사한다.
  void expectAllTextAtLeast(WidgetTester tester, double min) {
    final Iterable<Text> texts = tester.widgetList<Text>(find.byType(Text));
    expect(texts, isNotEmpty);
    for (final Text text in texts) {
      final double? size = text.style?.fontSize;
      expect(size, isNotNull, reason: '"${text.data}" 글자에 크기가 지정되지 않았다');
      expect(
        size,
        greaterThanOrEqualTo(min),
        reason: '"${text.data}" 글자가 ${min}pt보다 작다',
      );
    }
  }

  group('AC1 — 앱을 켜면 카페 키오스크 화면(일반 모드)', () {
    testWidgets('제목·실버 모드 버튼·3단계 탭·카테고리 칩·메뉴 6개·빈 장바구니가 보인다', (tester) async {
      await pumpApp(tester);

      // 머리말.
      expect(find.text('스마트 키오스크'), findsOneWidget);
      expect(find.text('편리한 키오스크, 안전한 주문'), findsOneWidget);
      expect(find.text('어르신 쉬운 화면 (실버 모드)'), findsOneWidget);

      // 3단계 탭.
      expect(find.text('1 메뉴 선택'), findsOneWidget);
      expect(find.text('2 수량 확인'), findsOneWidget);
      expect(find.text('3 결제 완료'), findsOneWidget);
      expect(find.byKey(const Key('step-tab-1')), findsOneWidget);
      expect(find.byKey(const Key('step-tab-2')), findsOneWidget);
      expect(find.byKey(const Key('step-tab-3')), findsOneWidget);

      // 카테고리 칩 4개.
      expect(find.text('전체'), findsOneWidget);
      expect(find.text('커피/음료'), findsOneWidget);
      expect(find.text('베이커리'), findsOneWidget);
      expect(find.text('식사류'), findsOneWidget);

      // 메뉴 6개와 담기 버튼 6개.
      expect(find.byType(MenuCard), findsNWidgets(6));
      expect(find.text('담기'), findsNWidgets(6));
      for (final MenuItem menu in cafeMenu) {
        expect(find.text(menu.name), findsOneWidget);
        expect(find.byKey(Key('add-button-${menu.id}')), findsOneWidget);
      }

      // 사진에 적힌 가격 그대로(카페라떼와 카스테라는 둘 다 3,500원).
      expect(find.text('3,000원'), findsOneWidget);
      expect(find.text('3,500원'), findsNWidgets(2));
      expect(find.text('4,000원'), findsOneWidget);
      expect(find.text('2,500원'), findsOneWidget);
      expect(find.text('8,000원'), findsOneWidget);

      // 장바구니는 비어 있다.
      expect(find.text('장바구니 0개 · 0원'), findsOneWidget);
      expect(find.byKey(const Key('cart-summary')), findsOneWidget);
    });

    testWidgets('일반 모드 글자는 실버 모드보다 작다(비교 화면의 구분)', (tester) async {
      await pumpApp(tester);

      expect(fontSizeOf(tester, find.text('따뜻한 아메리카노')), lessThan(24));
      expect(fontSizeOf(tester, find.text('스마트 키오스크')), lessThan(24));
    });
  });

  group('AC2 — 담기로 장바구니에 담기', () {
    testWidgets('아메리카노 담기 → 총 1개·3,000원, 한 번 더 → 2개·6,000원', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.byKey(const Key('add-button-americano')));
      await tester.pump();
      expect(find.text('장바구니 1개 · 3,000원'), findsOneWidget);

      await tester.tap(find.byKey(const Key('add-button-americano')));
      await tester.pump();
      expect(find.text('장바구니 2개 · 6,000원'), findsOneWidget);
    });

    testWidgets('다른 메뉴를 담으면 수량과 금액이 함께 는다', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.byKey(const Key('add-button-americano')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('add-button-danpat')));
      await tester.pump();

      expect(find.text('장바구니 2개 · 5,500원'), findsOneWidget);
    });

    testWidgets('카드 본문을 눌러도 담긴다', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.byKey(const Key('menu-card-gomtang')));
      await tester.pump();

      expect(find.text('장바구니 1개 · 8,000원'), findsOneWidget);
    });
  });

  group('AC3 — 카테고리 칩 필터', () {
    testWidgets('베이커리를 고르면 단팥빵·카스테라 2개만, 전체로 돌아오면 6개', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.byKey(const Key('category-chip-bakery')));
      await tester.pump();

      expect(find.byType(MenuCard), findsNWidgets(2));
      expect(find.text('달콤한 단팥빵'), findsOneWidget);
      expect(find.text('부드러운 카스테라'), findsOneWidget);
      expect(find.text('따뜻한 아메리카노'), findsNothing);

      await tester.tap(find.byKey(const Key('category-chip-all')));
      await tester.pump();
      expect(find.byType(MenuCard), findsNWidgets(6));
    });

    testWidgets('커피/음료는 3개, 식사류는 1개다', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.byKey(const Key('category-chip-coffee')));
      await tester.pump();
      expect(find.byType(MenuCard), findsNWidgets(3));

      await tester.tap(find.byKey(const Key('category-chip-meal')));
      await tester.pump();
      expect(find.byType(MenuCard), findsNWidgets(1));
      expect(find.text('따뜻한 영양 곰탕'), findsOneWidget);
    });
  });

  group('AC4 — 2 수량 확인 단계', () {
    testWidgets('담은 항목·수량·합계가 보이고 수량을 바꾸면 합계가 따라온다', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.byKey(const Key('add-button-americano')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('add-button-americano')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('add-button-danpat')));
      await tester.pump();

      await tester.tap(find.byKey(const Key('go-step2')));
      await tester.pump();

      // 2단계 화면.
      expect(find.text('따뜻한 아메리카노'), findsOneWidget);
      expect(find.text('달콤한 단팥빵'), findsOneWidget);
      expect(find.text('담기'), findsNothing);
      expect(
        tester.widget<Text>(find.byKey(const Key('line-qty-americano'))).data,
        '2',
      );
      expect(find.text('6,000원'), findsOneWidget);
      expect(find.text('2,500원'), findsOneWidget);
      expect(find.text('합계 8,500원'), findsOneWidget);

      // 수량 +1 → 3개, 합계 11,500원.
      await tester.tap(find.byKey(const Key('qty-plus-americano')));
      await tester.pump();
      expect(
        tester.widget<Text>(find.byKey(const Key('line-qty-americano'))).data,
        '3',
      );
      expect(find.text('합계 11,500원'), findsOneWidget);

      // 수량 -1 → 2개로 돌아온다.
      await tester.tap(find.byKey(const Key('qty-minus-americano')));
      await tester.pump();
      expect(find.text('합계 8,500원'), findsOneWidget);

      // 탭으로 1단계에 돌아가면 장바구니는 그대로다.
      await tester.tap(find.byKey(const Key('step-tab-1')));
      await tester.pump();
      expect(find.text('장바구니 3개 · 8,500원'), findsOneWidget);
    });

    testWidgets('수량 1에서 빼면 줄이 사라지고, 모두 비면 빈 안내가 나온다', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.byKey(const Key('add-button-danpat')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('go-step2')));
      await tester.pump();

      await tester.tap(find.byKey(const Key('qty-minus-danpat')));
      await tester.pump();

      expect(find.text('장바구니가 비어 있습니다'), findsOneWidget);
      expect(find.byKey(const Key('empty-back-button')), findsOneWidget);

      // 탭으로 1단계 장바구니 요약도 0이다.
      await tester.tap(find.byKey(const Key('step-tab-1')));
      await tester.pump();
      expect(find.text('장바구니 0개 · 0원'), findsOneWidget);
    });

    testWidgets('결제 전에는 3단계 탭을 눌러도 결제 완료 화면으로 가지 않는다', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.byKey(const Key('step-tab-3')));
      await tester.pump();

      expect(find.text('담기'), findsNWidgets(6));
      expect(find.text('주문이 완료되었습니다'), findsNothing);
    });
  });

  group('AC5 — 3 결제 완료 단계', () {
    testWidgets('결제하기를 누르면 주문 완료·주문 내역·총액이 보이고, 처음으로 돌아온다', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.byKey(const Key('add-button-americano')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('add-button-americano')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('go-step2')));
      await tester.pump();

      await tester.tap(find.byKey(const Key('pay-button')));
      await tester.pump();

      expect(find.text('주문이 완료되었습니다'), findsOneWidget);
      expect(find.text('주문번호 1번'), findsOneWidget);
      expect(find.text('따뜻한 아메리카노 × 2'), findsOneWidget);
      expect(find.text('총 결제 금액'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('order-total'))).data,
        '6,000원',
      );

      await tester.tap(find.byKey(const Key('start-over')));
      await tester.pump();

      expect(find.text('담기'), findsNWidgets(6));
      expect(find.text('장바구니 0개 · 0원'), findsOneWidget);
      expect(find.text('주문이 완료되었습니다'), findsNothing);
    });
  });

  group('AC6 — 실버 모드 전환과 복귀', () {
    testWidgets('전환하면 큰 글씨 화면이 되고, 담은 내용은 그대로 유지된다', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.byKey(const Key('add-button-latte')));
      await tester.pump();

      await tester.tap(find.byKey(const Key('mode-toggle')));
      await tester.pump();

      expect(find.text('어르신 쉬운 화면'), findsOneWidget);
      expect(find.text('일반 화면으로'), findsOneWidget);
      expect(find.text('스마트 키오스크'), findsNothing);
      // 실버 모드도 같은 카페 메뉴 6개를 쓴다.
      expect(find.byType(MenuCard), findsNWidgets(6));
      expect(find.text('따뜻한 아메리카노'), findsOneWidget);
      expect(find.text('장바구니 1개 · 3,500원'), findsOneWidget);

      // 실버 모드에서는 화면에 보이는 모든 글자가 24pt 이상이다.
      expectAllTextAtLeast(tester, 24);

      await tester.tap(find.byKey(const Key('mode-toggle')));
      await tester.pump();

      expect(find.text('스마트 키오스크'), findsOneWidget);
      expect(find.text('장바구니 1개 · 3,500원'), findsOneWidget);
    });

    testWidgets('실버 모드에서도 담기 → 수량 확인 → 결제 완료로 진행된다', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byKey(const Key('mode-toggle')));
      await tester.pump();

      // 실버 모드는 1열 목록이라 마지막 메뉴(곰탕)는 스크롤해야 보인다 — 스크롤 동작까지 확인한다.
      await tester.scrollUntilVisible(
        find.byKey(const Key('add-button-gomtang')),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('add-button-gomtang')));
      await tester.pump();
      expect(find.text('장바구니 1개 · 8,000원'), findsOneWidget);

      await tester.tap(find.byKey(const Key('go-step2')));
      await tester.pump();
      expect(find.text('1단계 · 메뉴 선택'), findsNothing);
      expect(find.text('2단계 · 수량 확인'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('line-qty-gomtang'))).data,
        '1개',
      );
      expect(find.text('합계 8,000원'), findsOneWidget);
      expectAllTextAtLeast(tester, 24);

      await tester.tap(find.byKey(const Key('pay-button')));
      await tester.pump();
      expect(find.text('주문이 완료되었습니다'), findsOneWidget);
      expect(find.text('3단계 · 결제 완료'), findsOneWidget);
      expectAllTextAtLeast(tester, 24);

      await tester.tap(find.byKey(const Key('start-over')));
      await tester.pump();
      expect(find.text('장바구니 0개 · 0원'), findsOneWidget);
    });

    testWidgets('실버 모드의 직원 도움 요청은 안내만 띄우고 제한시간을 멈춘다', (tester) async {
      await pumpApp(tester, idleSeconds: 3, warningSeconds: 2);
      await tester.tap(find.byKey(const Key('mode-toggle')));
      await tester.pump();

      await tester.tap(find.byKey(const Key('staff-call-button')));
      await tester.pump();

      expect(find.byKey(const Key('staff-notice')), findsOneWidget);
      expect(find.text('직원을 불렀습니다'), findsOneWidget);
      expect(find.text('잠시만 기다려 주세요'), findsOneWidget);
      expect(find.text('직원 호출됨'), findsOneWidget);

      await tester.pump(const Duration(seconds: 10));
      expect(find.text('직원을 불렀습니다'), findsOneWidget);
      expect(find.text('처음 화면으로 돌아왔습니다'), findsNothing);
    });
  });

  group('AC7 — 무입력 제한시간(120초)과 처음 화면 복귀', () {
    testWidgets('처음에는 복귀 안내가 없고, 10초가 되면 안내가 뜬다(9초에는 아직 아니다)', (tester) async {
      await pumpApp(tester);

      expect(find.byKey(const Key('idle-warning')), findsNothing);
      expect(find.byKey(const Key('remaining-time')), findsNothing);

      // 120초 → 31초: 아직 안내도, 남은 시간 표시도 없다.
      await tester.pump(const Duration(seconds: 89));
      expect(find.byKey(const Key('remaining-time')), findsNothing);
      expect(find.byKey(const Key('idle-warning')), findsNothing);

      // 30초부터는 머리말에 남은 시간이 보인다(복귀 안내는 아직).
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('30초 남음'), findsOneWidget);
      expect(find.byKey(const Key('idle-warning')), findsNothing);

      // 10초가 되면 같은 자리에 안내 띠가 뜬다.
      await tester.pump(const Duration(seconds: 20));
      expect(find.byKey(const Key('idle-warning')), findsOneWidget);
      expect(find.text('곧 처음 화면으로 돌아갑니다'), findsOneWidget);
      expect(find.text('10초 남았습니다'), findsOneWidget);
    });

    testWidgets('입력이 있으면 제한시간이 120초부터 다시 세어진다', (tester) async {
      await pumpApp(tester);

      await tester.pump(const Duration(seconds: 95));
      expect(find.text('25초 남음'), findsOneWidget);

      await tester.tap(find.byKey(const Key('add-button-americano')));
      await tester.pump();
      expect(find.byKey(const Key('remaining-time')), findsNothing);

      await tester.pump(const Duration(seconds: 95));
      expect(find.text('25초 남음'), findsOneWidget);
    });

    testWidgets('0초가 되면 장바구니가 비워지고 처음 화면(일반 모드)으로 돌아온다', (tester) async {
      await pumpApp(tester, idleSeconds: 5, warningSeconds: 2);

      await tester.tap(find.byKey(const Key('add-button-americano')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('add-button-americano')));
      await tester.pump();
      expect(find.text('장바구니 2개 · 6,000원'), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      expect(find.text('2초 남았습니다'), findsOneWidget);
      expect(find.text('장바구니 2개 · 6,000원'), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      expect(find.text('장바구니 0개 · 0원'), findsOneWidget);
      expect(find.text('처음 화면으로 돌아왔습니다'), findsOneWidget);
      expect(find.text('스마트 키오스크'), findsOneWidget);
      expect(find.byKey(const Key('idle-warning')), findsNothing);

      // 돌아온 직후에는 남은 시간을 숨긴다.
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const Key('remaining-time')), findsNothing);

      // 다시 누르면 안내가 원래대로 돌아오고 제한시간은 5초부터 다시 세어진다.
      await tester.tap(find.byKey(const Key('add-button-americano')));
      await tester.pump();
      expect(find.text('처음 화면으로 돌아왔습니다'), findsNothing);
      expect(find.text('장바구니 1개 · 3,000원'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('2초 남았습니다'), findsOneWidget);
    });

    testWidgets('실버 모드에서 시간이 지나도 일반 모드 처음 화면으로 돌아온다', (tester) async {
      await pumpApp(tester, idleSeconds: 3, warningSeconds: 2);

      await tester.tap(find.byKey(const Key('mode-toggle')));
      await tester.pump();
      expect(find.text('어르신 쉬운 화면'), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      expect(find.text('스마트 키오스크'), findsOneWidget);
      expect(find.text('어르신 쉬운 화면'), findsNothing);
      expect(find.text('처음 화면으로 돌아왔습니다'), findsOneWidget);
    });

    testWidgets('실버 모드 10초 전 안내도 24pt 이상이다', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byKey(const Key('mode-toggle')));
      await tester.pump();

      await tester.pump(const Duration(seconds: 110));

      expect(find.byKey(const Key('idle-warning')), findsOneWidget);
      expect(
        fontSizeOf(tester, find.text('곧 처음 화면으로 돌아갑니다')),
        greaterThanOrEqualTo(24),
      );
      expect(
        fontSizeOf(tester, find.text('10초 남았습니다')),
        greaterThanOrEqualTo(24),
      );
    });
  });

  group('테마와 데이터', () {
    test('실버 모드 글자·배경 대비는 7:1 이상이다', () {
      expect(
        contrastRatio(
          KioskStyle.silver.titleColor,
          KioskStyle.silver.backgroundColor,
        ),
        greaterThanOrEqualTo(7),
      );
      expect(
        contrastRatio(
          KioskStyle.silver.bodyColor,
          KioskStyle.silver.backgroundColor,
        ),
        greaterThanOrEqualTo(7),
      );
      expect(
        contrastRatio(
          KioskStyle.silver.accentColor,
          KioskStyle.silver.cardColor,
        ),
        greaterThanOrEqualTo(7),
      );
    });

    test('일반 모드(사진 색)의 주황 가격 글자는 3:1 이상이고 실버 모드보다 낮다', () {
      // 사진의 주황(#FF5A1F)을 그대로 쓴 일반 모드 가격 글자는 흰 카드 위에서 약 3:1이다.
      // WCAG AAA(7:1)에는 못 미치므로, 24pt 이상 고대비를 요구하는 실버 모드가 그 역할을 맡는다.
      final double normalPrice = contrastRatio(
        KioskStyle.normal.accentColor,
        KioskStyle.normal.cardColor,
      );
      expect(normalPrice, greaterThanOrEqualTo(3));
      expect(
        normalPrice,
        lessThan(
          contrastRatio(
            KioskStyle.silver.accentColor,
            KioskStyle.silver.cardColor,
          ),
        ),
      );
      expect(
        contrastRatio(
          KioskStyle.normal.titleColor,
          KioskStyle.normal.cardColor,
        ),
        greaterThanOrEqualTo(7),
      );
    });

    test('가격 표기와 카페 메뉴 6개 데이터', () {
      expect(formatWon(3000), '3,000');
      expect(formatWon(11500), '11,500');
      expect(formatWon(8000), '8,000');

      expect(cafeMenu.length, 6);
      expect(cafeMenu[0].name, '따뜻한 아메리카노');
      expect(cafeMenu[0].priceLabel, '3,000원');
      expect(cafeMenu[2].name, '옛날 콩 미숫가루');
      expect(cafeMenu[5].priceLabel, '8,000원');

      expect(menusIn(null).length, 6);
      expect(menusIn(MenuCategory.coffee).length, 3);
      expect(menusIn(MenuCategory.bakery).length, 2);
      expect(menusIn(MenuCategory.meal).length, 1);
    });
  });
}
