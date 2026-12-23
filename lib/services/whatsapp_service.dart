import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class WhatsAppService {
  static const String storePhone = '967773542908';
  static const MethodChannel _channel = MethodChannel('com.bashar.luxurygifts/whatsapp');

  static Future<bool> sendOrder({
    required String message,
    required List<String> imagePaths,
  }) async {
    try {
      final result = await _channel.invokeMethod<bool>('sendWhatsApp', {
        'phone': storePhone,
        'message': message,
        'imagePaths': imagePaths,
      });
      return result ?? true;
    } catch (_) {
      final encoded = Uri.encodeComponent(message);
      final uri = Uri.parse('https://api.whatsapp.com/send?phone=$storePhone&text=$encoded');
      if (await canLaunchUrl(uri)) {
        return launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      return false;
    }
  }
}
