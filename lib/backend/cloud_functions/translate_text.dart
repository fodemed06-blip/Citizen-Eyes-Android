import '/backend/cloud_functions/cloud_functions.dart';

Future<String?> translateText(String text, String targetLang) async {
  if (text.trim().isEmpty) return null;
  final result = await makeCloudCall('translateText', {
    'text': text,
    'targetLang': targetLang,
  });
  final translated = result['translatedText'];
  return (translated is String && translated.isNotEmpty) ? translated : null;
}
