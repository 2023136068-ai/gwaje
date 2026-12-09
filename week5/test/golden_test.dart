// 5주차 완료·취소 화면의 실행 증거를 만드는 위젯 테스트.
//
// 실제 앱 위젯(`TaskPage`)을 폰 크기(1080x2001, DPR 3.0 → 논리 360x667)로 띄우고,
// AC1(초기 화면) → AC2(첫 항목 완료) → AC2 역동작(같은 항목 취소) 순서로
// 화면을 evidence/에 PNG로 저장한다. 에뮬레이터·실기기 캡처가 아니라
// 위젯 테스트 렌더링 캡처다.
//
// 실행:
//   flutter test --update-goldens test/golden_test.dart   (PNG 생성/갱신)
//   flutter test test/golden_test.dart                    (생성된 PNG와 비교 검증)

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week05_state_lab/main.dart';

/// 한글이 네모(두부)로 보이지 않도록 NotoSansKR을 테스트 렌더러에 등록한다.
Future<void> _loadNotoSansKr() async {
  final loader = FontLoader('NotoSansKR')
    ..addFont(rootBundle.load('assets/fonts/NotoSansKR.ttf'));
  await loader.load();
}

/// 아이콘 글리프가 네모로 그려지지 않도록 Material 아이콘 폰트를 등록한다.
/// (위젯 테스트에는 이 폰트가 기본 등록되지 않는다. FontLoader로는 이 환경에서
/// 적용되지 않아 dart:ui의 loadFontFromList를 쓴다.)
Future<void> _loadMaterialIcons() async {
  final data = await rootBundle.load('assets/fonts/MaterialIcons-Regular.otf');
  await ui.loadFontFromList(
    data.buffer.asUint8List(),
    fontFamily: 'MaterialIcons',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('AC1·AC2·AC3: 초기 → 완료 → 취소 화면을 캡처한다', (tester) async {
    // 테스트 본문(테스트 바인딩이 준비된 뒤)에서 폰트를 등록한다.
    await _loadNotoSansKr();
    await _loadMaterialIcons();

    // 논리 360x667 @3x. 물리 높이를 정확히 2000으로 두면 이 SDK(Flutter 3.50.2)의
    // 위젯 테스트 렌더러가 아이콘 글리프를 .notdef 네모로 그리는 문제가 있어(2000에서만 발생,
    // 1999·2001에서는 정상) 1px 키운 2001로 캡처한다. 앱 코드·레이아웃·문구·숫자는 그대로다.
    tester.view.physicalSize = const Size(1080, 2001);
    tester.view.devicePixelRatio = 3.0; // 논리 360 x 667
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.teal,
          useMaterial3: true,
          fontFamily: 'NotoSansKR',
        ),
        home: const TaskPage(),
      ),
    );
    await tester.pumpAndSettle();

    // AC1: 초기 화면 — 남은 할 일 2, 두 항목 모두 '완료' 버튼과 빈 동그라미.
    expect(find.text('남은 할 일: 2'), findsOneWidget);
    expect(find.widgetWithText(TextButton, '완료'), findsNWidgets(2));
    expect(find.byIcon(Icons.radio_button_unchecked), findsNWidgets(2));
    expect(find.byIcon(Icons.check_circle), findsNothing);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../evidence/ac1-initial.png'),
    );

    // AC2: 첫 카드의 '완료'를 한 번 탭 → 남은 할 일 1, 버튼 문구 '취소'.
    await tester.tap(find.widgetWithText(TextButton, '완료').first);
    await tester.pumpAndSettle();

    expect(find.text('남은 할 일: 1'), findsOneWidget);
    expect(find.widgetWithText(TextButton, '취소'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../evidence/ac2-done.png'),
    );

    // AC3: 같은 버튼('취소')을 다시 탭 → 남은 할 일 2, 버튼 문구 '완료'로 원복.
    await tester.tap(find.widgetWithText(TextButton, '취소').first);
    await tester.pumpAndSettle();

    expect(find.text('남은 할 일: 2'), findsOneWidget);
    expect(find.widgetWithText(TextButton, '완료'), findsNWidgets(2));
    expect(find.widgetWithText(TextButton, '취소'), findsNothing);
    expect(find.byIcon(Icons.check_circle), findsNothing);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../evidence/ac2-undone.png'),
    );
  });
}
