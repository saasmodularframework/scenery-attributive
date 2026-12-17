import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

enum SendOutcome {
  sent,
  composed,
  failed,
}

class EmailService {
  static const _serviceId = String.fromEnvironment('EMAILJS_SERVICE_ID');
  static const _templateId = String.fromEnvironment('EMAILJS_TEMPLATE_ID');
  static const _publicKey = String.fromEnvironment('EMAILJS_PUBLIC_KEY');

  static bool get isConfigured => _serviceId.isNotEmpty && _templateId.isNotEmpty && _publicKey.isNotEmpty;

  final Dio _dio = Dio(BaseOptions(connectTimeout: const Duration(seconds: 15), receiveTimeout: const Duration(seconds: 20)));

  Future<SendOutcome> send({required String to, required String subject, required String body}) async {
    if (isConfigured) {
      try {
        await _dio.post<dynamic>(
          'https://api.emailjs.com/api/v1.0/email/send',
          data: {
            'service_id': _serviceId,
            'template_id': _templateId,
            'user_id': _publicKey,
            'template_params': {'to_email': to, 'subject': subject, 'message': body},
          },
        );
        return SendOutcome.sent;
      } catch (e) {
        debugPrint('EmailJS send failed, falling back to mailto: $e');
      }
    }
    return _compose(to, subject, body);
  }

  Future<SendOutcome> _compose(String to, String subject, String body) async {
    final uri = Uri(
      scheme: 'mailto',
      path: to,
      query: 'subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}',
    );
    try {
      final ok = await launchUrl(uri, webOnlyWindowName: '_self');
      return ok ? SendOutcome.composed : SendOutcome.failed;
    } catch (e) {
      debugPrint('mailto launch failed: $e');
      return SendOutcome.failed;
    }
  }
}
