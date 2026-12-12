import 'dart:io';
import 'dart:typed_data';

import 'package:food_tracker/app/core/services/file_transfer_gateway.dart';

class TransferRecord {
  const TransferRecord(this.path, this.mimeType, this.bytes, {this.subject});

  final String path;
  final String mimeType;
  final Uint8List? bytes;
  final String? subject;
}

class FakeFileTransferGateway implements FileTransferGateway {
  File? nextPick;
  bool saveResult = true;
  bool shareResult = true;
  Object? failWith;
  int pickCalls = 0;
  final List<TransferRecord> saved = [];
  final List<TransferRecord> shared = [];

  @override
  Future<File?> pickFile(Directory into) async {
    pickCalls++;
    return nextPick;
  }

  @override
  Future<bool> save(File file, {required String mimeType}) async {
    final error = failWith;
    if (error != null) throw error;
    saved.add(TransferRecord(file.path, mimeType, _read(file)));
    return saveResult;
  }

  @override
  Future<bool> share(File file, {required String mimeType, String? subject}) async {
    final error = failWith;
    if (error != null) throw error;
    shared.add(TransferRecord(file.path, mimeType, _read(file), subject: subject));
    return shareResult;
  }

  static Uint8List? _read(File file) => file.existsSync() ? file.readAsBytesSync() : null;
}
