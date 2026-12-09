// Week 03 앱(main.dart의 MyApp)이 실제로 뜨는지만 확인하는 최소 스모크 테스트입니다.
// Flutter 기본 카운터 테스트는 이 앱과 무관해 실패하므로 앱 홈 화면 기준으로 교체했습니다.

import 'package:flutter_test/flutter_test.dart';

import 'package:week03_goal_lab/main.dart';

void main() {
  testWidgets('Study Goal Lab home renders', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // 앱바 제목과 목록이 비었을 때의 안내 문구가 보이면 홈 화면이 정상적으로 뜬 것.
    expect(find.text('Study Goal Lab'), findsOneWidget);
    expect(find.text('등록된 목표가 없습니다.'), findsOneWidget);
  });
}
