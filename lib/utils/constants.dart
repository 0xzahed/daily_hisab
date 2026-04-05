import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppConstants {
  static const String appName = 'TakaTrack';
  
  static const List<String> categories = [
    'Food',
    'Transport',
    'Rent',
    'Bills',
    'Shopping',
    'Entertainment',
    'Healthcare',
    'Education',
    'Others',
  ];

  static const List<String> transactionTypes = ['Income', 'Expense'];
  
  // Currency
  static const String currencySymbol = '৳'; // Taka symbol
  
  // Currency Formatter
  static String formatCurrency(double amount) {
    final formatter = NumberFormat('#,##,##0.00', 'en_IN');
    return '$currencySymbol${formatter.format(amount)}';
  }
  
  // Colors
  static const Color primaryColor = Color(0xFF6200EE);
  static const Color incomeColor = Color(0xFF4CAF50);
  static const Color expenseColor = Color(0xFFF44336);
  static const Color backgroundColor = Color(0xFFF5F5F5);
}
