import 'package:flutter/material.dart';

class SnackBarManager {
  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static void _show({
    required String message,
    Color backgroundColor = Colors.black87,
    Duration duration = const Duration(seconds: 3),
    SnackBarAction? action,
  }) {
    scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        duration: duration,
        action: action,
      ),
    );
  }

  static void showError({
    required String message,
    Duration duration = const Duration(seconds: 3),
    SnackBarAction? action,
  }) {
    _show(
      message: message,
      backgroundColor: Colors.red,
      duration: duration,
      action: action,
    );
  }

  static void showSuccess({
    required String message,
    Duration duration = const Duration(seconds: 3),
    SnackBarAction? action,
  }) {
    _show(
      message: message,
      backgroundColor: Colors.green,
      duration: duration,
      action: action,
    );
  }

  static void showInfo({
    required String message,
    Duration duration = const Duration(seconds: 3),
    SnackBarAction? action,
  }) {
    _show(
      message: message,
      backgroundColor: Colors.blue,
      duration: duration,
      action: action,
    );
  }

  static void hideCurrentSnackBar() {
    scaffoldMessengerKey.currentState?.hideCurrentSnackBar();
  }

  static void clearSnackBars() {
    scaffoldMessengerKey.currentState?.clearSnackBars();
  }
}
