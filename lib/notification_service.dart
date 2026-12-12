import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'expense_manager_alerts';
  static const String _channelName = 'Expense Manager Alerts';
  static const String _channelDescription =
      'Alerts for low balance, large expenses, and expense deletions';

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized || kIsWeb) return;

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const windowsSettings = WindowsInitializationSettings(
      appName: 'Expense Manager',
      appUserModelId: 'Com.Majd.ExpenseManager',
      guid: 'b7e4c9a1-3f2d-4c8a-9e1b-6d5a4c3b2a1f',
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
      windows: windowsSettings,
    );

    await _plugin.initialize(settings: initSettings);

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.requestNotificationsPermission();
    }

    _initialized = true;
  }

  Future<void> showAlert({
    required int id,
    required String title,
    required String body,
  }) async {
    if (kIsWeb) return;
    if (!_initialized) {
      await init();
    }

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
    );

    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const windowsDetails = WindowsNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
      windows: windowsDetails,
    );

    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: details,
    );
  }

  // 1) تنبيه انخفاض الرصيد عند الوصول إلى 500 أو أقل
  Future<void> notifyLowBalance({
    required double currentBalance,
    double threshold = 500.0,
  }) async {
    if (currentBalance > threshold) return;

    await showAlert(
      id: 101,
      title: 'Low Balance Alert',
      body:
          'Your balance is now \$${currentBalance.toStringAsFixed(2)} (at or below \$${threshold.toStringAsFixed(2)}).',
    );
  }

  // 2) تنبيه المصروف الكبير عند تجاوز 3000
  Future<void> notifyLargeExpense({
    required String title,
    required double amount,
    double threshold = 3000.0,
  }) async {
    if (amount <= threshold) return;

    await showAlert(
      id: 102,
      title: 'Large Expense Alert',
      body:
          'You recorded a large expense "$title" of \$${amount.toStringAsFixed(2)} (over \$${threshold.toStringAsFixed(2)}).',
    );
  }

  // 3) تأكيد حذف أو استرداد مصروف
  Future<void> notifyExpenseDeleted({
    required String title,
    required double amount,
    required bool refunded,
  }) async {
    await showAlert(
      id: 103,
      title: refunded ? 'Expense Refunded' : 'Expense Deleted',
      body: refunded
          ? 'Deleted "$title" (\$${amount.toStringAsFixed(2)}) and recorded a refund.'
          : 'Deleted expense "$title" (\$${amount.toStringAsFixed(2)}).',
    );
  }
}
