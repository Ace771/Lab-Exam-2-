import 'dart:developer';

class AppLogger {
  static void info(String message) {
    log(message, name: 'HRIS_INFO');
  }

  static void error(String message) {
    log(message, name: 'HRIS_ERROR');
  }
}