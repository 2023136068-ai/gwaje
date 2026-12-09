import 'package:flutter/material.dart';
import 'package:silvermode_kiosk/screens/kiosk_screen.dart';

void main() {
  runApp(const SilverModeApp());
}

/// 카페 키오스크 앱. 첫 화면은 [KioskScreen](일반 모드 카페 화면) 하나다.
///
/// 일반 모드에서 '어르신 쉬운 화면 (실버 모드)' 버튼을 누르면 같은 앱이 큰 글씨·고대비
/// 실버 모드로 바뀐다.
class SilverModeApp extends StatelessWidget {
  const SilverModeApp({
    super.key,
    this.idleSeconds = 120,
    this.warningSeconds = 10,
  });

  /// 제한시간(초). 테스트에서는 짧은 값으로 바꿔 확인한다.
  final int idleSeconds;

  /// 복귀 안내를 시작하는 남은 시간(초).
  final int warningSeconds;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '스마트 키오스크',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'NotoSansKR',
        scaffoldBackgroundColor: const Color(0xFFF5F6F8),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF5A1F),
          brightness: Brightness.light,
        ),
      ),
      home: KioskScreen(
        idleSeconds: idleSeconds,
        warningSeconds: warningSeconds,
      ),
    );
  }
}
