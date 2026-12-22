/// Configuration publique injectée à la compilation. Ne jamais placer de secret ici.
class ZephyrConfig {
  ZephyrConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'ZEPHYR_API_BASE_URL',
    defaultValue: 'https://zephyr.spectrezones.top',
  );
  /// Numéro international sans +, espaces ni tirets, ou URL wa.me complète.
  static const String supportWhatsApp = String.fromEnvironment('ZEPHYR_SUPPORT_WHATSAPP');
  static String get supportWhatsAppUrl {
    if (supportWhatsApp.startsWith('https://') || supportWhatsApp.startsWith('http://')) return supportWhatsApp;
    final number = supportWhatsApp.replaceAll(RegExp('[^0-9]'), '');
    return number.isEmpty ? '' : 'https://wa.me/$number';
  }
  static const String supportPhone = String.fromEnvironment('ZEPHYR_SUPPORT_PHONE');
  static const String whatsappGroupUrl = String.fromEnvironment('ZEPHYR_WHATSAPP_GROUP');
  static const String telegramGroupUrl = String.fromEnvironment('ZEPHYR_TELEGRAM_GROUP');
  static const String iphonePortalUrl = String.fromEnvironment(
    'ZEPHYR_IPHONE_PORTAL_URL',
    defaultValue: 'https://zephyr.spectrezones.top/iphone',
  );
  static const String publicWebsite = String.fromEnvironment('ZEPHYR_PUBLIC_WEBSITE');
  static const String sourceCodeUrl = String.fromEnvironment('ZEPHYR_SOURCE_CODE_URL');
  static const String hiddifyRepoUrl = 'https://github.com/hiddify/hiddify-app';
}
