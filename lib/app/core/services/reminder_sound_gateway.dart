import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../data/models/reminder.dart';

abstract class ReminderSoundGateway {
  Future<bool> isSupported();

  Future<ReminderSound?> pickAndImport();

  Future<void> delete(String uri);

  Future<void> cleanup(Set<String> keep);

  Future<void> preview(String? uri);

  Future<void> stopPreview();
}

class DeviceReminderSoundGateway implements ReminderSoundGateway {
  static const MethodChannel _channel = MethodChannel('food_tracker/sounds');

  @override
  Future<bool> isSupported() async {
    if (!Platform.isAndroid) return false;
    return await _channel.invokeMethod<bool>('supported') ?? false;
  }

  @override
  Future<ReminderSound?> pickAndImport() async {
    final picked = await FilePicker.pickFile(type: FileType.audio);
    if (picked == null) return null;
    final temporary = await getTemporaryDirectory();
    final extension = p.extension(picked.name).toLowerCase();
    final copy = File(p.join(temporary.path, 'sound_${DateTime.now().microsecondsSinceEpoch}$extension'));
    final sink = copy.openWrite();
    try {
      await sink.addStream(picked.xFile.openRead());
    } finally {
      await sink.close();
    }
    try {
      final uri = await _channel.invokeMethod<String>('import', {'path': copy.path, 'name': picked.name});
      if (uri == null || uri.isEmpty) return null;
      return ReminderSound(uri: uri, name: p.basenameWithoutExtension(picked.name));
    } finally {
      if (await copy.exists()) await copy.delete();
    }
  }

  @override
  Future<void> delete(String uri) => _channel.invokeMethod<void>('delete', {'uri': uri});

  @override
  Future<void> cleanup(Set<String> keep) async {
    if (!Platform.isAndroid) return;
    await _channel.invokeMethod<void>('cleanup', {'keep': keep.toList()});
  }

  @override
  Future<void> preview(String? uri) => _channel.invokeMethod<void>('preview', {'uri': uri});

  @override
  Future<void> stopPreview() => _channel.invokeMethod<void>('stop');
}
