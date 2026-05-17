import '../constants/app_constants.dart';

extension DateExtensions on DateTime {
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  bool get isThisWeek {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    return isAfter(weekAgo) && !isToday && !isYesterday;
  }

  String get groupLabel {
    if (isToday) return AppStrings.today;
    if (isYesterday) return AppStrings.yesterday;
    if (isThisWeek) return AppStrings.thisWeek;
    return AppStrings.older;
  }

  String get chatTimestamp {
    final now = DateTime.now();
    if (isToday) {
      return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
    }
    if (isYesterday) return 'Yesterday';
    if (isThisWeek) {
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[weekday - 1];
    }
    if (now.year == year) return '$day/${month.toString().padLeft(2, '0')}';
    return '$day/${month.toString().padLeft(2, '0')}/$year';
  }
}
