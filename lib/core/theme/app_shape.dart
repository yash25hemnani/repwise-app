import 'package:flutter/material.dart';

// Corners, outlines and the hard shadow, shared by every widget
class AppShape {
  AppShape._();

  static const cardRadius = 10.0;
  static const buttonRadius = 8.0;
  static const sheetRadius = 16.0; // sheets and dialogs
  static const line = 2.0;
  static const shadow = 3.0; // one raised thing per screen

  static const card = BorderRadius.all(Radius.circular(cardRadius));
  // Buttons, fields, chips, thumbs
  static const button = BorderRadius.all(Radius.circular(buttonRadius));
  // Small squares inside a card
  static const small = BorderRadius.all(Radius.circular(6));
}
