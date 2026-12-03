import 'package:flutter/material.dart';

// Static colours look the same in both modes. Instance colours change with
// the theme, so read them with context.colors
class AppColors extends ThemeExtension<AppColors> {
  // Old plate colours, kept until the screens using them are restyled
  static const red = Color(0xFFC92A2A); // destructive, heaviest lifts
  static const blue = Color(0xFF2B52EB); // the action colour
  static const yellow = Color(0xFFF2B705); // training days
  static const green = Color(0xFF17804A); // done, weight lifted
  static const white = Color(0xFFFFFFFF);

  // Text and icons on yellow and white
  static const onAccent = Color(0xFF000000);
  static const onBlue = Color(0xFFFFFFFF);
  static const onRed = Color(0xFFFFFFFF);
  static const onGreen = Color(0xFFFFFFFF);

  // Text and icons on any plate colour
  static Color onFill(Color fill) => switch (fill) {
    blue => onBlue,
    red => onRed,
    green => onGreen,
    _ => onAccent,
  };

  static const transparent = Color(0x00000000);

  // The primary plate. Change both together to recolour every primary action
  static const primary = blue;
  static const onPrimary = onBlue;

  final Color background;
  final Color card; // tiles, sheets, dialogs
  final Color surface; // input fills, rows inside cards
  final Color border;
  final Color ink; // outlines, ink tiles
  final Color onInk;
  final Color text;
  final Color textSecondary;
  final Color tileFill; // gauge fill on a tile
  final Color inkFill; // gauge fill on ink
  final Color track; // a week strip's rest days
  final Color shadow;
  final Color startBlue; // the Start icon only
  final Color primaryText;
  final Color onPrimaryText;
  final Color redText;

  const AppColors._({
    required this.background,
    required this.card,
    required this.surface,
    required this.border,
    required this.ink,
    required this.onInk,
    required this.text,
    required this.textSecondary,
    required this.tileFill,
    required this.inkFill,
    required this.track,
    required this.shadow,
    required this.startBlue,
    required this.primaryText,
    required this.onPrimaryText,
    required this.redText,
  });

  static const light = AppColors._(
    background: Color(0xFFDEDEDE),
    card: Color(0xFFE7E7E7),
    surface: Color(0xFFD3D6D5),
    border: Color(0xFFBFC4C2),
    ink: Color(0xFF273030),
    onInk: Color(0xFFF1F2F1),
    text: Color(0xFF273030),
    textSecondary: Color(0xFF545C5B),
    tileFill: Color(0xFFBFC4C2),
    inkFill: Color(0xFF4A5554),
    track: Color(0xFFDADCDB),
    shadow: Color(0x8C273030),
    startBlue: Color(0xFF3F62A6),
    primaryText: Color(0xFF273030),
    onPrimaryText: Color(0xFFF1F2F1),
    redText: Color(0xFFA92222),
  );

  // Ink and tile swap, so ink tiles are the light ones
  static const dark = AppColors._(
    background: Color(0xFF171B1B),
    card: Color(0xFF232929),
    surface: Color(0xFF2E3535),
    border: Color(0xFF465150),
    ink: Color(0xFFE1E4E3),
    onInk: Color(0xFF1B2020),
    text: Color(0xFFE1E4E3),
    textSecondary: Color(0xFFA8B0AE),
    tileFill: Color(0xFF465150),
    inkFill: Color(0xFFB4BAB8),
    track: Color(0xFF1A1F1F),
    shadow: Color(0xB3000000),
    startBlue: Color(0xFF8DADEB),
    primaryText: Color(0xFFE1E4E3),
    onPrimaryText: Color(0xFF1B2020),
    redText: Color(0xFFF0625A),
  );

  // Palettes are fixed, so there's nothing to copy
  @override
  AppColors copyWith() => this;

  // Blends the two palettes while the theme switch animates
  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;

    return AppColors._(
      background: mix(background, other.background),
      card: mix(card, other.card),
      surface: mix(surface, other.surface),
      border: mix(border, other.border),
      ink: mix(ink, other.ink),
      onInk: mix(onInk, other.onInk),
      text: mix(text, other.text),
      textSecondary: mix(textSecondary, other.textSecondary),
      tileFill: mix(tileFill, other.tileFill),
      inkFill: mix(inkFill, other.inkFill),
      track: mix(track, other.track),
      shadow: mix(shadow, other.shadow),
      startBlue: mix(startBlue, other.startBlue),
      primaryText: mix(primaryText, other.primaryText),
      onPrimaryText: mix(onPrimaryText, other.onPrimaryText),
      redText: mix(redText, other.redText),
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
