import 'package:flutter/material.dart';

/// Every color in the app, taken from the iOS v4 "Design tokens" board.
/// Screens and components use these names instead of raw hex values.
class AppColors {
  AppColors._();

  // Backgrounds
  static const background = Color(0xFFEEF6F1); // mint screen background
  static const surface = Color(0xFFFFFFFF); // cards, fields, sheets
  static const fill = Color(0xFFEEF2F6); // tracks, pressed rows
  static const separator = Color(0xFFD9DEE5); // field borders
  static const hairline = Color(0xFFE3E8EF); // pale edges and meters

  static const rowLine = Color(0x293C4650); // 0.5px line between rows
  static const track = Color(0x24767680); // segmented and search tracks
  static const frost = Color(0xC7EEF6F1); // blurred bars
  static const frostLine = Color(0x333C5046);

  // The mint wash at the top of the tab screens (Dashboard, History).
  static const washTop = Color(0xFFBDF3D6);
  static const washMid = Color(0xFFD9F8E7);

  // Text
  static const ink = Color(0xFF0B1F17); // main text and amounts
  static const inkSecondary = Color(0xFF4B5565); // meta text, captions
  static const inkTertiary = Color(0xFF5D6878); // placeholders, disabled

  // Brand green
  static const green = Color(0xFF00C27A); // primary buttons
  static const greenPressed = Color(0xFF00A86B);
  static const greenLight = Color(0xFF14D38B); // top of the button gradient
  static const greenDark = Color(0xFF00B874); // bottom of the button gradient
  static const buttonGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [greenLight, greenDark],
  );
  static const addTop = Color(0xFF2BE3A0); // top of the Add button
  static const link = Color(0xFF067647); // text buttons, active tab
  static const greenSoft = Color(0xFFDCFAE6); // secondary buttons, chips
  static const greenSoftText = Color(0xFF05603A);
  static const meterOk = Color(0xFF079455);

  // Penny (the AI)
  static const pennyLight = Color(0xFF8566FF); // top of the Penny gradient
  static const pennyEdge = Color(0x476D4AFF);
  static const pennyGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [pennyLight, penny],
  );
  static const penny = Color(0xFF6D4AFF);
  static const pennyText = Color(0xFF5925DC);
  static const pennySoft = Color(0xFFF1EDFF);

  // Status
  static const warning = Color(0xFFF79009);
  static const warningText = Color(0xFFB54708);
  static const warningSoft = Color(0xFFFFFAEB);
  static const warningEdge = Color(0xFFFEC84B);
  static const danger = Color(0xFFD92D20);
  static const dangerText = Color(0xFFB42318);
  static const dangerSoft = Color(0xFFFEE4E2);
  static const dangerEdge = Color(0xFFFECDCA);
  static const info = Color(0xFF1570EF);
  static const infoSoft = Color(0xFFEFF8FF);
  static const infoEdge = Color(0xFFB2DDFF);
  static const successSoft = Color(0xFFECFDF3);
  static const successEdge = Color(0xFFABEFC6);
  static const focus = Color(0xFF1570EF);

  // Dark camera screens (Scan, Review photo area)
  static const camera = Color(0xFF141513);
  static const cameraPanel = Color(0xFF2B2A27);
  static const onCameraMuted = Color(0xFFD0D5DD);
}
