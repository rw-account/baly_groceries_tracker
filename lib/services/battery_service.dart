// lib/services/battery_service.dart

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_settings/app_settings.dart';
import '../../../core/utils/context_extensions.dart';
import '../../core/utils/ui_helpers.dart';
import 'notification_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Business Logic: Battery Service
// ─────────────────────────────────────────────────────────────────────────────

class BatteryService {
  BatteryService._();

  static const MethodChannel _batteryChannel =
      MethodChannel('com.baly_groceries_tracker.app/battery_optimization');

  // SharedPreferences Keys
  static const String _lastPromptKey = 'battery_prompt_last_shown';
  static const String _firstLaunchKey = 'app_first_launch_date';

  // Timing Constraints
  static const int _initialDelayDays = 3;
  static const int _reminderDays = 7;

  /// Registers the first launch date of the app (should be called in main.dart).
  static Future<void> initFirstLaunchDate(SharedPreferences prefs) async {
    try {
      if (!prefs.containsKey(_firstLaunchKey)) {
        await prefs.setInt(
          _firstLaunchKey,
          DateTime.now().millisecondsSinceEpoch,
        );
      }
    } catch (e) {
      debugPrint('Failed to initialize first launch date: $e');
    }
  }

  /// Checks if the app is exempt from battery optimizations.
  /// Returns true on iOS or unsupported platforms to avoid unnecessary prompts.
  static Future<bool> isIgnoringBatteryOptimizations() async {
    try {
      final bool? result = await _batteryChannel
          .invokeMethod<bool>('isIgnoringBatteryOptimizations');
      return result ?? false;
    } catch (_) {
      return true; // Assume true for iOS or unavailable platforms
    }
  }

  /// Determines if the battery optimization prompt should be shown to the user.
  static Future<bool> shouldShowBatteryPrompt() async {
    if (await isIgnoringBatteryOptimizations()) return false;

    final prefs = await SharedPreferences.getInstance();
    final int? firstLaunchMillis = prefs.getInt(_firstLaunchKey);
    if (firstLaunchMillis == null) return false; // Not initialized yet

    final DateTime nowDateOnly = DateUtils.dateOnly(DateTime.now());
    final DateTime firstLaunchDateOnly = DateUtils.dateOnly(
      DateTime.fromMillisecondsSinceEpoch(firstLaunchMillis),
    );

    final int daysSinceFirstLaunch =
        nowDateOnly.difference(firstLaunchDateOnly).inDays;

    if (daysSinceFirstLaunch < _initialDelayDays) return false;

    final int? lastPromptMillis = prefs.getInt(_lastPromptKey);
    if (lastPromptMillis != null) {
      final DateTime lastPromptDateOnly = DateUtils.dateOnly(
        DateTime.fromMillisecondsSinceEpoch(lastPromptMillis),
      );
      final int daysSinceLastPrompt =
          nowDateOnly.difference(lastPromptDateOnly).inDays;

      if (daysSinceLastPrompt < _reminderDays) return false;
    }

    return true;
  }

  /// Records that the prompt was shown today.
  static Future<void> markPromptAsShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastPromptKey, DateTime.now().millisecondsSinceEpoch);
  }

  /// Attempts to remove battery restrictions.
  /// Returns true if successful, false otherwise.
  static Future<bool> removeBatteryRestrictions() async {
    try {
      await Permission.ignoreBatteryOptimizations.request();
      return true;
    } catch (e) {
      try {
        await AppSettings.openAppSettings(
          type: AppSettingsType.batteryOptimization,
        );
        return true;
      } catch (e) {
        debugPrint('Failed to open specific battery settings: $e');
        try {
          await AppSettings.openAppSettings();
          return true;
        } catch (e) {
          debugPrint('Failed to open general app settings: $e');
          return false;
        }
      }
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// UI Orchestration: Battery Dialog
// ─────────────────────────────────────────────────────────────────────────────

/// Checks conditions and displays the battery optimization dialog if needed.
Future<void> checkAndShowBatteryDialog(BuildContext context) async {
  // 1. Check notification permission status
  bool isNotificationGranted = true;

  final androidInfo = await DeviceInfoPlugin().androidInfo;
  // On Android 13+ (API 33+), check runtime permission
  if (androidInfo.version.sdkInt >= 33) {
    final PermissionStatus notificationStatus = await Permission.notification.status;
    final NotificationPermissionState permissionState =
        NotificationService.resolvePermissionState(notificationStatus);
    isNotificationGranted = (permissionState == NotificationPermissionState.granted);
  }

  if (!isNotificationGranted || !context.mounted) {
    return;
  }

  // 2. Check if the prompt should be shown via the service
  final bool shouldShow = await BatteryService.shouldShowBatteryPrompt();
  if (!shouldShow || !context.mounted) return;

  // 3. Show the dialog and wait for user response
  final bool? shouldProceed = await _showBatteryDialog(context);

  // 4. Mark the prompt as shown regardless of the user's choice
  await BatteryService.markPromptAsShown();

  if (shouldProceed != true || !context.mounted) return;

  // 5. Attempt to remove battery restrictions
  final bool success = await BatteryService.removeBatteryRestrictions();

  // 6. Show error fallback if removing restrictions failed
  if (!success && context.mounted) {
    showErrorSnackBar(context, context.loc.batterySnackBarError);
  }
}

/// Builds and shows the battery optimization AlertDialog.
Future<bool?> _showBatteryDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog.adaptive(
      title: Text(ctx.loc.batteryOptimizationWarningTitle),
      content: Text(ctx.loc.batteryOptimizationWarningContent),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(ctx.loc.batteryDialogNotNow),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: FilledButton.styleFrom(
            minimumSize: const Size(80, 40),
            padding: const EdgeInsets.symmetric(horizontal: 16),
          ),
          child: Text(ctx.loc.batteryDialogRemoveRestrictions),
        ),
      ],
    ),
  );
}
