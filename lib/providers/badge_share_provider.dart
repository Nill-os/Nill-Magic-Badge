import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';

class BadgeShareProvider with ChangeNotifier {
  static const _fileExtension = '.badgemagic';
  static const _version = 1;

  Future<String> exportBadge({
    required String text,
    required Map<String, dynamic> badgeData,
    required String filename,
  }) async {
    final exportData = {
      'version': _version,
      'text': text,
      'badgeData': badgeData,
      'exportedAt': DateTime.now().toIso8601String(),
    };

    final dir = await getTemporaryDirectory();
    final cleanName = filename.replaceAll(RegExp(r'[^\w\-.]'), '_');
    final file = File('${dir.path}/$cleanName$_fileExtension');
    await file.writeAsString(jsonEncode(exportData));
    return file.path;
  }

  Future<void> shareBadge({
    required String text,
    required Map<String, dynamic> badgeData,
    required String filename,
  }) async {
    final path = await exportBadge(
      text: text,
      badgeData: badgeData,
      filename: filename,
    );
    await Share.shareXFiles(
      [XFile(path)],
      text: 'Badge Magic: $text',
    );
  }

  Future<({String text, Map<String, dynamic> badgeData})?> importBadge() async {
    final result = await FilePicker.pickFiles(
      type: FileType.any,
    );
    if (result == null || result.isEmpty) return null;

    final path = result.single.path;
    if (path == null) return null;

    final file = File(path);
    if (!await file.exists()) return null;

    final raw = await file.readAsString();
    final data = jsonDecode(raw) as Map<String, dynamic>;

    if (!data.containsKey('badgeData') || !data.containsKey('text')) {
      return null;
    }

    return (
      text: data['text'] as String,
      badgeData: data['badgeData'] as Map<String, dynamic>,
    );
  }

  String generateQrPayload({
    required String text,
    required Map<String, dynamic> badgeData,
  }) {
    final compact = {
      'v': _version,
      't': text,
      'd': badgeData,
    };
    final jsonStr = jsonEncode(compact);
    return base64Url.encode(utf8.encode(jsonStr));
  }

  ({String text, Map<String, dynamic> badgeData})? parseQrPayload(
      String payload) {
    try {
      final jsonStr = utf8.decode(base64Url.decode(payload));
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      return (
        text: data['t'] as String,
        badgeData: data['d'] as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
  }
}
