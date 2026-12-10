import 'package:flutter/material.dart';

/// Official Kingdom Blue color tokens for Light and Dark themes.
@immutable
class KingdomBlueColors extends ThemeExtension<KingdomBlueColors> {
  const KingdomBlueColors({
    required this.background,
    required this.primary,
    required this.secondary,
    required this.accentGold,
    required this.mainText,
    required this.secondaryText,
    required this.surfaceCard,
    required this.dividerBorder,
    required this.selectedBackground,
  });

  final Color background;
  final Color primary;
  final Color secondary;
  final Color accentGold;
  final Color mainText;
  final Color secondaryText;
  final Color surfaceCard;
  final Color dividerBorder;
  final Color selectedBackground;

  static const KingdomBlueColors light = KingdomBlueColors(
    background: Color(0xFFF2F5F9),
    primary: Color(0xFF233E63),
    secondary: Color(0xFF647C9A),
    accentGold: Color(0xFFC7A45A),
    mainText: Color(0xFF17263A),
    secondaryText: Color(0xFF68778A),
    surfaceCard: Color(0xFFFFFFFF),
    dividerBorder: Color(0xFFDCE3EC),
    selectedBackground: Color(0xFFE5ECF5),
  );

  static const KingdomBlueColors dark = KingdomBlueColors(
    background: Color(0xFF151E2B),
    primary: Color(0xFF8EACD2),
    secondary: Color(0xFF7188A5),
    accentGold: Color(0xFFD6B875),
    mainText: Color(0xFFE8EDF5),
    secondaryText: Color(0xFFAAB7C8),
    surfaceCard: Color(0xFF202C3B),
    dividerBorder: Color(0xFF344256),
    selectedBackground: Color(0xFF293B51),
  );

  static KingdomBlueColors of(BuildContext context) {
    return Theme.of(context).extension<KingdomBlueColors>() ?? light;
  }

  @override
  KingdomBlueColors copyWith({
    Color? background,
    Color? primary,
    Color? secondary,
    Color? accentGold,
    Color? mainText,
    Color? secondaryText,
    Color? surfaceCard,
    Color? dividerBorder,
    Color? selectedBackground,
  }) {
    return KingdomBlueColors(
      background: background ?? this.background,
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      accentGold: accentGold ?? this.accentGold,
      mainText: mainText ?? this.mainText,
      secondaryText: secondaryText ?? this.secondaryText,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      dividerBorder: dividerBorder ?? this.dividerBorder,
      selectedBackground: selectedBackground ?? this.selectedBackground,
    );
  }

  @override
  KingdomBlueColors lerp(ThemeExtension<KingdomBlueColors>? other, double t) {
    if (other is! KingdomBlueColors) return this;
    return KingdomBlueColors(
      background: Color.lerp(background, other.background, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      accentGold: Color.lerp(accentGold, other.accentGold, t)!,
      mainText: Color.lerp(mainText, other.mainText, t)!,
      secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      dividerBorder: Color.lerp(dividerBorder, other.dividerBorder, t)!,
      selectedBackground:
          Color.lerp(selectedBackground, other.selectedBackground, t)!,
    );
  }
}
