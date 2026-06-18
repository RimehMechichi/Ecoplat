// lib/core/utils/dates.dart
import 'package:intl/intl.dart';

class AppDateUtils {
  static String formatBookingDate(String isoString) {
    try {
      final dateTime = DateTime.parse(isoString);
      final formatter = DateFormat("d, MMMM yyyy : HH:mm", "fr_FR");
      return formatter.format(dateTime);
    } catch (e) {
      return isoString;
    }
  }
  
  static String formatDate(DateTime date, {String pattern = 'dd/MM/yyyy'}) {
    return DateFormat(pattern).format(date);
  }
  
  static String formatDateTime(DateTime date, {String pattern = 'dd/MM/yyyy HH:mm'}) {
    return DateFormat(pattern).format(date);
  }
  
  static String formatTime(DateTime date, {String pattern = 'HH:mm'}) {
    return DateFormat(pattern).format(date);
  }
  
  static String timeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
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
  
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }
  
  static bool isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return date.year == yesterday.year && date.month == yesterday.month && date.day == yesterday.day;
  }
  
  static String getDayName(DateTime date) {
    return DateFormat('EEEE').format(date);
  }
  
  static String getShortDayName(DateTime date) {
    return DateFormat('EEE').format(date);
  }
  
  static String getMonthName(DateTime date) {
    return DateFormat('MMMM').format(date);
  }
  
  static String getShortMonthName(DateTime date) {
    return DateFormat('MMM').format(date);
  }
}