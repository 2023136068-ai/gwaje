import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// 위젯 테스트·캡처에서 한글이 네모(두부)로 보이지 않도록 NotoSansKR을 등록한다.
/// (앱 테마가 fontFamily: 'NotoSansKR'을 쓰므로 테스트에서도 같은 이름으로 등록해야
/// 실제 글자 폭·줄바꿈이 앱과 같아진다.)
Future<void> loadNotoSansKr() async {
  final loader = FontLoader('NotoSansKR')
    ..addFont(rootBundle.load('assets/fonts/NotoSansKR.ttf'));
  await loader.load();
}

/// Material 아이콘 글리프가 네모로 그려지지 않도록 등록한다.
/// 위젯 테스트에는 이 폰트가 기본 등록되지 않으며, FontLoader로는 이 환경에서
/// 적용되지 않아 dart:ui의 loadFontFromList를 쓴다(5주차 캡처에서 확인한 방법).
Future<void> loadMaterialIcons() async {
  final data = await rootBundle.load('assets/fonts/MaterialIcons-Regular.otf');
  await ui.loadFontFromList(
    data.buffer.asUint8List(),
    fontFamily: 'MaterialIcons',
  );
}

/// 두 색의 명암 대비(WCAG 대비율). 1~21 사이 값이다.
double contrastRatio(Color a, Color b) {
  final double la = a.computeLuminance();
  final double lb = b.computeLuminance();
  final double lighter = la > lb ? la : lb;
  final double darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}
