import 'package:flutter/material.dart';
import 'package:silvermode_kiosk/screens/kiosk_screen.dart';

void main() {
  runApp(const SilverModeApp());
}

/// SilverMode Kiosk 앱. 첫 화면은 [KioskScreen](실버 모드 메인 화면) 하나다.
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
      title: 'SilverMode Kiosk',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'NotoSansKR',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFD400),
          brightness: Brightness.dark,
        ),
      ),
      home: KioskScreen(
        idleSeconds: idleSeconds,
        warningSeconds: warningSeconds,
      ),
    );
  }
}
