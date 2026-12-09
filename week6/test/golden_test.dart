// 주의: 이 테스트가 만드는 PNG는 에뮬레이터/실기기 화면 캡처가 아니라,
// flutter_test가 실제 앱 위젯(NoticePage)을 렌더링해 남긴 위젯 테스트 렌더링 캡처입니다.
// 실행: flutter test --update-goldens test/golden_test.dart
// (비교만 할 때: flutter test test/golden_test.dart)
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week06_notice_app/main.dart';

/// 한글 자모가 네모(tofu)로 그려지지 않도록 테스트용 한글 폰트를 올립니다.
Future<void> _loadKoreanFont() async {
  final loader = FontLoader('NotoSansKR')
    ..addFont(rootBundle.load('assets/fonts/NotoSansKR.ttf'));
  await loader.load();
}

/// 앱(`NoticeApp`)과 같은 테마에 테스트용 폰트만 얹은 화면입니다.
Widget _app() => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
        fontFamily: 'NotoSansKR',
      ),
      home: const NoticePage(),
    );

void _usePhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2000);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

String _statusLabel(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('status'))).data!;

String _requestLabel(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('requests'))).data!;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadKoreanFont();
  });

  testWidgets('AC1 · idle 첫 화면', (tester) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(_statusLabel(tester), '상태: idle');
    expect(_requestLabel(tester), '요청 횟수: 0');
    expect(find.text('버튼을 눌러 공지를 불러오세요.'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await expectLater(
      find.byType(NoticePage),
      matchesGoldenFile('../evidence/ac1_initial.png'),
    );
  });

  testWidgets('AC1 · 요청 직후 loading(버튼 잠금, 요청 1회)', (tester) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(_app());
    await tester.tap(find.byKey(const Key('load')));
    await tester.pump();
    // 진행 표시가 점이 아니라 호로 보이도록 0.25초만 더 흘립니다(아직 1초 전이라 loading).
    await tester.pump(const Duration(milliseconds: 250));

    expect(_statusLabel(tester), '상태: loading');
    expect(_requestLabel(tester), '요청 횟수: 1');
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byKey(const Key('load')));
    expect(button.onPressed, isNull);

    await expectLater(
      find.byType(NoticePage),
      matchesGoldenFile('../evidence/ac2_loading.png'),
    );

    // 남은 1초 타이머를 흘려보내 pending timer 오류를 만들지 않습니다.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  });

  testWidgets('AC2 · 1초 뒤 success(공지 본문, 버튼 활성화)', (tester) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(_app());
    await tester.tap(find.byKey(const Key('load')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(_statusLabel(tester), '상태: success');
    expect(_requestLabel(tester), '요청 횟수: 1');
    expect(find.text('6주차 실습 자료가 열렸습니다.'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    final button = tester.widget<FilledButton>(find.byKey(const Key('load')));
    expect(button.onPressed, isNotNull);

    await expectLater(
      find.byType(NoticePage),
      matchesGoldenFile('../evidence/ac3_success.png'),
    );
  });

  testWidgets('AC3 · 실패 ON 요청 → failure(안내, 다시 시도)', (tester) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(_app());
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('load')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(_statusLabel(tester), '상태: failure');
    expect(_requestLabel(tester), '요청 횟수: 1');
    expect(find.text('공지를 불러오지 못했습니다.'), findsOneWidget);
    expect(find.text('다시 시도'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await expectLater(
      find.byType(NoticePage),
      matchesGoldenFile('../evidence/ac4_failure.png'),
    );
  });

  testWidgets('AC4 · 실패 OFF로 재시도 → success(이전 오류 제거, 요청 2회)', (tester) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(_app());
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('load')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(_statusLabel(tester), '상태: failure');

    // 실패 스위치는 켜 둔 동안 계속 실패하므로, 끄고 나서 재시도합니다.
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('load')));
    await tester.pump();
    expect(_statusLabel(tester), '상태: loading');
    expect(find.text('공지를 불러오지 못했습니다.'), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(_statusLabel(tester), '상태: success');
    expect(_requestLabel(tester), '요청 횟수: 2');
    expect(find.text('6주차 실습 자료가 열렸습니다.'), findsOneWidget);

    await expectLater(
      find.byType(NoticePage),
      matchesGoldenFile('../evidence/ac5_retry.png'),
    );
  });

  testWidgets('AC5 · 로딩 중 연타해도 요청 횟수 1회 유지', (tester) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(_app());
    await tester.tap(find.byKey(const Key('load')));
    await tester.pump();
    // 로딩 중(버튼 비활성)에 두 번 더 누릅니다.
    await tester.tap(find.byKey(const Key('load')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('load')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(_statusLabel(tester), '상태: loading');
    expect(_requestLabel(tester), '요청 횟수: 1');

    await expectLater(
      find.byType(NoticePage),
      matchesGoldenFile('../evidence/ac5_single.png'),
    );

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(_requestLabel(tester), '요청 횟수: 1');
    expect(_statusLabel(tester), '상태: success');
  });
}
