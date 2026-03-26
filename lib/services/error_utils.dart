import 'package:supabase_flutter/supabase_flutter.dart';

class ErrorUtils {
  static String getReadableErrorMessage(Object error) {
    final errorStr = error.toString().toLowerCase();

    if (errorStr.contains('socketexception') ||
        errorStr.contains('network') ||
        errorStr.contains('failed host lookup') ||
        errorStr.contains('errno 7') || // Connection refused/reset
        errorStr.contains('errno 110') || // Timeout
        errorStr.contains('clientexception')) {
      return 'No Internet Connection. Please check your Wi-Fi or Mobile Data and try again.';
    }

    if (error is AuthException) {
      if (errorStr.contains('invalid login credentials')) {
        return 'Invalid email or password. Please try again.';
      }
      return error.message;
    }

    if (error is PostgrestException) {
      return 'Sync error: ${error.message}';
    }

    if (errorStr.contains('timeout')) {
      return 'The connection timed out. Please check your network and try again.';
    }

    String finalMsg = error
        .toString()
        .replaceFirst(RegExp(r'^(Exception|Error): '), '')
        .split('\n')[0]; // Take only the first line to avoid stack traces

    if (finalMsg.isEmpty || finalMsg == 'null') {
      return 'An unexpected error occurred. Please try again.';
    }

    return finalMsg;
  }
}
