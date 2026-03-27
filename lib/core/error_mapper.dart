import '../core/notification_service.dart';
import 'package:eedu_planner/localization/app_localizations.dart';

class ErrorMapper {
  static String mapException(Object e) {
    final msg = _map(e);
    return msg;
  }

  static String _map(Object e) {
    try {
      final s = e.toString();
      final ctx = NotificationService.messengerKey.currentContext;
      final loc = ctx != null ? AppLocalizations.of(ctx) : null;
      if (s.contains('SocketException') || s.contains('Failed host lookup')) return loc?.networkError ?? 'Network error. Check your connection.';
      if (s.contains('timed out')) return loc?.requestTimedOut ?? 'Request timed out. Please try again.';
      if (s.contains('HttpException')) return loc?.serverError ?? 'Server error. Please try again later.';
      return loc?.somethingWrong ?? 'Something went wrong. Please try again.';
    } catch (_) {
      return 'Something went wrong. Please try again.';
    }
  }

  static void notifyError(Object e) {
    final message = mapException(e);
    NotificationService.showError(message);
  }
}
