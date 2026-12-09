import 'package:flutter/material.dart';

/// 한 화면(실버 모드 / 일반 모드)의 색·글자 크기·간격을 한 곳에서 정한다.
///
/// week7 제안서 3장 개발 규칙 1("색·글자 크기·간격은 한 파일의 테마 상수에서만 정의")과
/// "두 모드는 같은 위젯 구조를 쓰고 크기·색만 바꾼다"는 제약을 지키기 위한 파일이다.
/// 화면 코드는 이 상수만 읽고 색·크기를 직접 적지 않는다.
@immutable
class KioskStyle {
  const KioskStyle({
    required this.isSilver,
    required this.backgroundColor,
    required this.cardColor,
    required this.cardBorderColor,
    required this.selectedBorderColor,
    required this.selectedCardColor,
    required this.titleColor,
    required this.bodyColor,
    required this.priceColor,
    required this.mutedColor,
    required this.disabledColor,
    required this.toggleBorderColor,
    required this.staffColor,
    required this.staffTextColor,
    required this.noticeColor,
    required this.noticeTextColor,
    required this.titleSize,
    required this.bodySize,
    required this.menuNameSize,
    required this.priceSize,
    required this.buttonSize,
    required this.pagePadding,
    required this.cardGap,
    required this.cardBorderWidth,
    required this.buttonMinHeight,
  });

  /// 실버 모드인지 여부. 화면 분기와 글자 크기 검사에 쓴다.
  final bool isSilver;

  final Color backgroundColor;
  final Color cardColor;
  final Color cardBorderColor;
  final Color selectedBorderColor;
  final Color selectedCardColor;
  final Color titleColor;
  final Color bodyColor;
  final Color priceColor;
  final Color mutedColor;
  final Color disabledColor;
  final Color toggleBorderColor;
  final Color staffColor;
  final Color staffTextColor;
  final Color noticeColor;
  final Color noticeTextColor;

  /// 제목(화면 이름) 글자 크기.
  final double titleSize;

  /// 안내·요약 문장 글자 크기.
  final double bodySize;

  /// 메뉴 카드의 메뉴명 글자 크기.
  final double menuNameSize;

  /// 메뉴 카드의 가격 글자 크기.
  final double priceSize;

  /// 버튼 글자 크기.
  final double buttonSize;

  final double pagePadding;
  final double cardGap;
  final double cardBorderWidth;

  /// 버튼의 최소 높이(누르기 쉬운 크기).
  final double buttonMinHeight;

  /// 화면 제목 문구 스타일.
  TextStyle get titleStyle => TextStyle(
    fontSize: titleSize,
    fontWeight: FontWeight.w800,
    color: titleColor,
    height: 1.2,
  );

  /// 안내·요약 문장 스타일.
  TextStyle get bodyStyle => TextStyle(
    fontSize: bodySize,
    fontWeight: FontWeight.w700,
    color: bodyColor,
    height: 1.25,
  );

  /// 메뉴 카드의 메뉴명 스타일.
  TextStyle get menuNameStyle => TextStyle(
    fontSize: menuNameSize,
    fontWeight: FontWeight.w800,
    color: titleColor,
    height: 1.2,
  );

  /// 메뉴 카드의 가격 스타일.
  TextStyle get priceStyle => TextStyle(
    fontSize: priceSize,
    fontWeight: FontWeight.w700,
    color: priceColor,
    height: 1.2,
  );

  /// 버튼 글자 스타일.
  TextStyle get buttonStyle => TextStyle(
    fontSize: buttonSize,
    fontWeight: FontWeight.w800,
  );

  /// 실버 모드: 검정 바탕 + 흰색/노란색 글자(고대비), 본문 24pt 이상.
  /// 값은 PRD 5.1 F-102(최소 24pt, 검정 바탕에 노란색/흰색)와 week7 4장 화면 표에서 가져왔다.
  static const KioskStyle silver = KioskStyle(
    isSilver: true,
    backgroundColor: Color(0xFF000000),
    cardColor: Color(0xFF1A1A1A),
    cardBorderColor: Color(0xFFFFD400),
    selectedBorderColor: Color(0xFFFFFFFF),
    selectedCardColor: Color(0xFF333333),
    titleColor: Color(0xFFFFFFFF),
    bodyColor: Color(0xFFFFFFFF),
    priceColor: Color(0xFFFFD400),
    mutedColor: Color(0xFFFFF176),
    disabledColor: Color(0xFF9E9E9E),
    toggleBorderColor: Color(0xFFFFFFFF),
    staffColor: Color(0xFFD32F2F),
    staffTextColor: Color(0xFFFFFFFF),
    noticeColor: Color(0xFFFFD400),
    noticeTextColor: Color(0xFF000000),
    titleSize: 26,
    bodySize: 24,
    menuNameSize: 26,
    priceSize: 24,
    buttonSize: 24,
    pagePadding: 10,
    cardGap: 8,
    cardBorderWidth: 3,
    buttonMinHeight: 52,
  );

  /// 일반 모드: 같은 위젯 구조를 작은 글씨·낮은 대비로 보여 주는 비교 화면.
  /// 실버 모드와의 차이(전환 동작)를 증명하기 위한 것이며, 실제 매장용 일반 모드 디자인이 아니다.
  static const KioskStyle normal = KioskStyle(
    isSilver: false,
    backgroundColor: Color(0xFFEDEDED),
    cardColor: Color(0xFFE2E2E2),
    cardBorderColor: Color(0xFFD6D6D6),
    selectedBorderColor: Color(0xFF9E9E9E),
    selectedCardColor: Color(0xFFD8D8D8),
    titleColor: Color(0xFF6B6B6B),
    bodyColor: Color(0xFF7A7A7A),
    priceColor: Color(0xFF8C8C8C),
    mutedColor: Color(0xFF9A9A9A),
    disabledColor: Color(0xFFC4C4C4),
    toggleBorderColor: Color(0xFFBDBDBD),
    staffColor: Color(0xFFBDBDBD),
    staffTextColor: Color(0xFF6B6B6B),
    noticeColor: Color(0xFFD6D6D6),
    noticeTextColor: Color(0xFF6B6B6B),
    titleSize: 15,
    bodySize: 14,
    menuNameSize: 14,
    priceSize: 13,
    buttonSize: 13,
    pagePadding: 12,
    cardGap: 6,
    cardBorderWidth: 1,
    buttonMinHeight: 30,
  );
}
