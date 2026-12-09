import 'package:flutter/material.dart';

/// 한 화면(일반 모드 / 실버 모드)의 색·글자 크기·간격을 한 곳에서 정한다.
///
/// week7 제안서 3장 개발 규칙 1("색·글자 크기·간격은 한 파일의 테마 상수에서만 정의")과
/// "두 모드는 같은 위젯 구조를 쓰고 크기·색만 바꾼다"는 제약을 지키기 위한 파일이다.
/// 화면 코드는 이 상수만 읽고 색·크기를 직접 적지 않는다.
///
/// - [normal]: 사용자가 직접 만든 카페 키오스크 화면(2026-12-09 사진)에 맞춘 일반 모드.
///   흰 카드·주황 강조(#FF5A1F)·남색 버튼(#1F2A44)·연한 회색 배경(#F5F6F8).
/// - [silver]: 검정 바탕에 흰색/노란색 글자, 본문 24pt 이상의 고대비 실버 모드.
@immutable
class KioskStyle {
  const KioskStyle({
    required this.isSilver,
    required this.backgroundColor,
    required this.cardColor,
    required this.borderColor,
    required this.titleColor,
    required this.subtitleColor,
    required this.bodyColor,
    required this.mutedColor,
    required this.accentColor,
    required this.onAccentColor,
    required this.navyColor,
    required this.onNavyColor,
    required this.chipBackground,
    required this.chipBorder,
    required this.chipTextColor,
    required this.chipSelectedBackground,
    required this.chipSelectedTextColor,
    required this.stepBackground,
    required this.stepBorder,
    required this.stepTextColor,
    required this.stepSelectedBackground,
    required this.stepSelectedTextColor,
    required this.noticeColor,
    required this.noticeTextColor,
    required this.shadowColor,
    required this.titleSize,
    required this.subtitleSize,
    required this.bodySize,
    required this.menuNameSize,
    required this.priceSize,
    required this.buttonSize,
    required this.chipSize,
    required this.stepSize,
    required this.pagePadding,
    required this.gap,
    required this.cardGap,
    required this.cardRadius,
    required this.cardHeight,
    required this.addButtonHeight,
    required this.tabHeight,
    required this.chipHeight,
    required this.navButtonHeight,
  });

  /// 실버 모드인지 여부. 화면 분기와 글자 크기 검사에 쓴다.
  final bool isSilver;

  final Color backgroundColor;
  final Color cardColor;
  final Color borderColor;
  final Color titleColor;
  final Color subtitleColor;
  final Color bodyColor;
  final Color mutedColor;

  /// 강조색(담기 버튼·가격·선택된 칩·선택된 단계 탭).
  final Color accentColor;
  final Color onAccentColor;

  /// 남색 버튼(일반 모드의 '어르신 쉬운 화면 (실버 모드)').
  final Color navyColor;
  final Color onNavyColor;

  final Color chipBackground;
  final Color chipBorder;
  final Color chipTextColor;
  final Color chipSelectedBackground;
  final Color chipSelectedTextColor;

  final Color stepBackground;
  final Color stepBorder;
  final Color stepTextColor;
  final Color stepSelectedBackground;
  final Color stepSelectedTextColor;

  /// 복귀 안내·직원 호출 안내 띠.
  final Color noticeColor;
  final Color noticeTextColor;

  final Color shadowColor;

  /// 제목(화면 이름) 글자 크기.
  final double titleSize;

  /// 부제·보조 문장 글자 크기.
  final double subtitleSize;

  /// 안내·요약 문장 글자 크기.
  final double bodySize;

  /// 메뉴 카드의 메뉴명 글자 크기.
  final double menuNameSize;

  /// 메뉴 카드의 가격 글자 크기.
  final double priceSize;

  /// 버튼 글자 크기.
  final double buttonSize;

  /// 카테고리 칩 글자 크기.
  final double chipSize;

  /// 단계 탭 글자 크기.
  final double stepSize;

  final double pagePadding;
  final double gap;
  final double cardGap;
  final double cardRadius;

  /// 메뉴 카드 한 장의 높이(일반 모드는 3열, 실버 모드는 1열 목록).
  final double cardHeight;

  /// 담기 버튼 높이.
  final double addButtonHeight;

  final double tabHeight;
  final double chipHeight;

  /// 하단 이동·결제 버튼 높이.
  final double navButtonHeight;

  /// 화면 제목 문구 스타일.
  TextStyle get titleStyle => TextStyle(
    fontSize: titleSize,
    fontWeight: FontWeight.w800,
    color: titleColor,
    height: 1.15,
  );

  /// 부제 문구 스타일.
  TextStyle get subtitleStyle => TextStyle(
    fontSize: subtitleSize,
    fontWeight: FontWeight.w500,
    color: subtitleColor,
    height: 1.2,
  );

  /// 안내·요약 문장 스타일.
  TextStyle get bodyStyle => TextStyle(
    fontSize: bodySize,
    fontWeight: FontWeight.w700,
    color: bodyColor,
    height: 1.2,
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
    color: accentColor,
    height: 1.2,
  );

  /// 버튼 글자 스타일.
  TextStyle get buttonStyle =>
      TextStyle(fontSize: buttonSize, fontWeight: FontWeight.w800, height: 1.1);

  /// 카테고리 칩 글자 스타일.
  TextStyle get chipStyle =>
      TextStyle(fontSize: chipSize, fontWeight: FontWeight.w700, height: 1.1);

  /// 단계 탭 글자 스타일.
  TextStyle get stepStyle =>
      TextStyle(fontSize: stepSize, fontWeight: FontWeight.w800, height: 1.1);

  /// 카드 그림자(일반 모드의 연한 그림자, 실버 모드는 없음).
  List<BoxShadow> get cardShadow => shadowColor == const Color(0x00000000)
      ? const <BoxShadow>[]
      : <BoxShadow>[
          BoxShadow(
            color: shadowColor,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ];

  /// 일반 모드: 사용자가 만든 카페 키오스크 화면(사진)에 맞춘 밝은 화면.
  static const KioskStyle normal = KioskStyle(
    isSilver: false,
    backgroundColor: Color(0xFFF5F6F8),
    cardColor: Color(0xFFFFFFFF),
    borderColor: Color(0xFFE4E6EB),
    titleColor: Color(0xFF1A1C22),
    subtitleColor: Color(0xFF8A8F98),
    bodyColor: Color(0xFF2B2F36),
    mutedColor: Color(0xFF6B7078),
    accentColor: Color(0xFFFF5A1F),
    onAccentColor: Color(0xFFFFFFFF),
    navyColor: Color(0xFF1F2A44),
    onNavyColor: Color(0xFFFFFFFF),
    chipBackground: Color(0xFFFFFFFF),
    chipBorder: Color(0xFFE4E6EB),
    chipTextColor: Color(0xFF4B5058),
    chipSelectedBackground: Color(0xFFFF5A1F),
    chipSelectedTextColor: Color(0xFFFFFFFF),
    stepBackground: Color(0xFFEFF0F3),
    stepBorder: Color(0xFFE4E6EB),
    stepTextColor: Color(0xFF5A5F68),
    stepSelectedBackground: Color(0xFFFF5A1F),
    stepSelectedTextColor: Color(0xFFFFFFFF),
    noticeColor: Color(0xFFFF5A1F),
    noticeTextColor: Color(0xFFFFFFFF),
    shadowColor: Color(0x14000000),
    titleSize: 18,
    subtitleSize: 10.5,
    bodySize: 13,
    menuNameSize: 14,
    priceSize: 13,
    buttonSize: 13,
    chipSize: 11,
    stepSize: 11.5,
    pagePadding: 12,
    gap: 8,
    cardGap: 10,
    cardRadius: 14,
    cardHeight: 200,
    addButtonHeight: 30,
    tabHeight: 34,
    chipHeight: 28,
    navButtonHeight: 34,
  );

  /// 실버 모드: 검정 바탕 + 흰색/노란색 글자(고대비), 본문 24pt 이상.
  /// 값은 PRD 5.1 F-102(최소 24pt, 검정 바탕에 노란색/흰색)와 week7 4장 화면 표에서 가져왔다.
  static const KioskStyle silver = KioskStyle(
    isSilver: true,
    backgroundColor: Color(0xFF000000),
    cardColor: Color(0xFF1A1A1A),
    borderColor: Color(0xFFFFD400),
    titleColor: Color(0xFFFFFFFF),
    subtitleColor: Color(0xFFFFF176),
    bodyColor: Color(0xFFFFFFFF),
    mutedColor: Color(0xFFFFF176),
    accentColor: Color(0xFFFFD400),
    onAccentColor: Color(0xFF000000),
    navyColor: Color(0xFF262626),
    onNavyColor: Color(0xFFFFFFFF),
    chipBackground: Color(0xFF1A1A1A),
    chipBorder: Color(0xFFFFD400),
    chipTextColor: Color(0xFFFFFFFF),
    chipSelectedBackground: Color(0xFFFFD400),
    chipSelectedTextColor: Color(0xFF000000),
    stepBackground: Color(0xFF1A1A1A),
    stepBorder: Color(0xFFFFD400),
    stepTextColor: Color(0xFFFFFFFF),
    stepSelectedBackground: Color(0xFFFFD400),
    stepSelectedTextColor: Color(0xFF000000),
    noticeColor: Color(0xFFFFD400),
    noticeTextColor: Color(0xFF000000),
    shadowColor: Color(0x00000000),
    titleSize: 26,
    subtitleSize: 24,
    bodySize: 24,
    menuNameSize: 24,
    priceSize: 24,
    buttonSize: 24,
    chipSize: 24,
    stepSize: 24,
    pagePadding: 10,
    gap: 8,
    cardGap: 8,
    cardRadius: 12,
    cardHeight: 116,
    addButtonHeight: 52,
    tabHeight: 44,
    chipHeight: 44,
    navButtonHeight: 52,
  );
}
