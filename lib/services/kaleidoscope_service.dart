import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:kaleidoscope/kaleidoscope.dart' as ks;

class KaleidoscopeService {
  KaleidoscopeService._();

  static bool ready = false;

  static Future<void> init() async {
    try {
      await ks.Kaleidoscope.init();
      ready = true;
    } catch (e) {
      debugPrint('Kaleidoscope init skipped: $e');
    }
  }

  static NavigatorObserver observer() {
    if (!ready) return NavigatorObserver();
    try {
      return ks.Kaleidoscope.navigatorObserver();
    } catch (_) {
      return NavigatorObserver();
    }
  }


  static void trackDio(Dio dio) {
    if (!ready) return;
    try {
      dio.interceptors.add(ks.Kaleidoscope.dioInterceptor());
    } catch (e) {
      debugPrint('Kaleidoscope dio interceptor skipped: $e');
    }
  }

  static void openDashboard(BuildContext context) {
    if (!ready) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('Kaleidoscope analytics is not available on this platform.')),
      );
      return;
    }
    try {
      ks.Kaleidoscope.openDashboard(context);
    } catch (e) {
      debugPrint('Kaleidoscope dashboard failed: $e');
    }
  }

  static Widget scope({required String module, required String page, required Widget child}) =>
      ks.AIUsageScope(module: module, page: page, child: child);
}
