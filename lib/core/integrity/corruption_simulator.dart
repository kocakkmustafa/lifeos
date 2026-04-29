import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CorruptionSimulator {
  static Future<void> simulateSoftCorruption() async {
    if (!kDebugMode) return;
    
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'lifeos_encrypted.sqlite'));
    
    if (await file.exists()) {
      final bytes = await file.readAsBytes();
      // Overwrite header bytes to corrupt the SQLite file
      for (int i = 0; i < 16; i++) {
        bytes[i] = 0xFF;
      }
      await file.writeAsBytes(bytes);
      debugPrint('[Simulator] Corrupted lifeos_encrypted.sqlite header.');
    }
  }

  static Future<void> simulateKeyBreak() async {
    if (!kDebugMode) return;
    
    const storage = FlutterSecureStorage();
    await storage.write(key: 'db_encryption_key', value: 'invalid_key_material_123');
    debugPrint('[Simulator] Injected invalid encryption key into secure storage.');
  }
}
