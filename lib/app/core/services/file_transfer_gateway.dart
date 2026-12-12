import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

abstract class FileTransferGateway {
  Future<File?> pickFile(Directory into);

  Future<bool> save(File file, {required String mimeType});

  Future<bool> share(File file, {required String mimeType, String? subject});
}

class DeviceFileTransferGateway implements FileTransferGateway {
  @override
  Future<File?> pickFile(Directory into) async {
    final picked = await FilePicker.pickFile();
    if (picked == null) return null;
    await into.create(recursive: true);
    final target = File(p.join(into.path, 'picked_${DateTime.now().microsecondsSinceEpoch}'));
    final sink = target.openWrite();
    try {
      await sink.addStream(picked.xFile.openRead());
    } finally {
      await sink.close();
    }
    return target;
  }

  @override
  Future<bool> save(File file, {required String mimeType}) async {
    final fileName = p.basename(file.path);
    final saved = FilePicker.supportsSaveFileFromStream
        ? await FilePicker.saveFileFromStream(
            fileName: fileName,
            mimeType: mimeType,
            data: file.openRead().map(Uint8List.fromList),
          )
        : await FilePicker.saveFile(fileName: fileName, mimeType: mimeType, bytes: await file.readAsBytes());
    return saved != null;
  }

  @override
  Future<bool> share(File file, {required String mimeType, String? subject}) async {
    final result = await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path, mimeType: mimeType)], subject: subject),
    );
    return result.status == ShareResultStatus.success;
  }
}
