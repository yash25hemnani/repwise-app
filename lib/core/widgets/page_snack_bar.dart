import 'package:flutter/material.dart';
import 'package:repwise/core/widgets/arc_menu.dart';

// Snackbar for pages with the arc menu; sits above the menu button
SnackBar pageSnackBar(String message, {SnackBarAction? action}) => SnackBar(
  content: Text(message),
  action: action,
  // Otherwise one with an action stays until it's tapped
  persist: false,
  margin: const EdgeInsets.fromLTRB(16, 0, 16, ArcMenu.clearance),
);

// Replaces any snackbar already showing
void showPageSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(pageSnackBar(message));
}
