// lib/core/extensions/date_extensions.dart
import 'package:intl/intl.dart';

extension DateTimeExtension on DateTime {
  String formatDate({String pattern = 'dd/MM/yyyy'}) {
    return DateFormat(pattern).format(this);
  }
  
  String formatDateTime({String pattern = 'dd/MM/yyyy HH:mm'}) {
    return DateFormat(pattern).format(this);
  }
  
  String formatTime({String pattern = 'HH:mm'}) {
    return DateFormat(pattern).format(this);
  }
  
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(this);
    
    if (difference.inDays > 365) {
      return 'il y a ${(difference.inDays / 365).floor()} an${(difference.inDays / 365).floor() > 1 ? 's' : ''}';
    } else if (difference.inDays > 30) {
      return 'il y a ${(difference.inDays / 30).floor()} mois';
    } else if (difference.inDays > 0) {
      return 'il y a ${difference.inDays} jour${difference.inDays > 1 ? 's' : ''}';
    } else if (difference.inHours > 0) {
      return 'il y a ${difference.inHours} heure${difference.inHours > 1 ? 's' : ''}';
    } else if (difference.inMinutes > 0) {
      return 'il y a ${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''}';
    } else {
      return 'à l\'instant';
    }
  }
  
  bool isToday() {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }
  
  bool isYesterday() {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year && month == yesterday.month && day == yesterday.day;
  }
  
  String get dayName {
    return DateFormat('EEEE').format(this);
  }
  
  String get shortDayName {
    return DateFormat('EEE').format(this);
  }
  
  String get monthName {
    return DateFormat('MMMM').format(this);
  }
  
  String get shortMonthName {
    return DateFormat('MMM').format(this);
  }
}

extension StringToDateTimeExtension on String {
  DateTime? toDateTime({String pattern = 'dd/MM/yyyy'}) {
    try {
      return DateFormat(pattern).parse(this);
    } catch (e) {
      return null;
    }
  }
}