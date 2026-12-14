import 'package:flutter/widgets.dart';

/// Grid spacing kelipatan 4dp dan radius lembut terkunci sesuai
/// `docs/02-DESIGN_SYSTEM.md`.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  static const double pageHorizontal = 16;

  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: pageHorizontal,
    vertical: lg,
  );
}

abstract final class AppRadius {
  static const double sheet = 24;
  static const double toolbar = 20;
  static const double card = 16;
  static const double miniCard = 14;
  static const double chip = 10;
  static const double pill = 999;

  static const BorderRadius sheetBorderRadius = BorderRadius.all(
    Radius.circular(sheet),
  );
  static const BorderRadius sheetTopBorderRadius = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
  static const BorderRadius toolbarBorderRadius = BorderRadius.all(
    Radius.circular(toolbar),
  );
  static const BorderRadius cardBorderRadius = BorderRadius.all(
    Radius.circular(card),
  );
  static const BorderRadius miniCardBorderRadius = BorderRadius.all(
    Radius.circular(miniCard),
  );
  static const BorderRadius chipBorderRadius = BorderRadius.all(
    Radius.circular(chip),
  );
  static const BorderRadius pillBorderRadius = BorderRadius.all(
    Radius.circular(pill),
  );
}

abstract final class AppBreakpoints {
  static const double compact = 600;
  static const double wideWorkspace = 760;
  static const double maxContentWidth = 680;
  static const double maxSheetWidth = 520;
}
