import 'dart:io';
import 'dart:math';

import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;

import 'app_logger.dart';

enum ImagePickSource { camera, gallery }

typedef ImagePickFunction = Future<String?> Function(ImagePickSource source);

class ImageStorageService extends GetxService {
  ImageStorageService({required this.rootDirectory, ImagePickFunction? pick})
      : _pick = pick ?? _pickWithImagePicker;

  static const String imagesFolder = 'images';
  static const int maxImageDimension = 1080;
  static const int imageQuality = 80;

  final Directory rootDirectory;
  final ImagePickFunction _pick;
  final Random _random = Random();

  Directory get imagesDirectory => Directory(p.join(rootDirectory.path, imagesFolder));

  File resolve(String relativePath) => File(p.join(rootDirectory.path, relativePath));

  Future<String?> pickAndStore(ImagePickSource source) async {
    final pickedPath = await _pick(source);
    if (pickedPath == null) return null;
    return storeFile(File(pickedPath));
  }

  Future<String> storeFile(File source) async {
    await imagesDirectory.create(recursive: true);
    final extension = p.extension(source.path).toLowerCase();
    final fileName =
        '${DateTime.now().microsecondsSinceEpoch}_${_random.nextInt(1 << 32)}${extension.isEmpty ? '.jpg' : extension}';
    final relativePath = p.posix.join(imagesFolder, fileName);
    await source.copy(resolve(relativePath).path);
    return relativePath;
  }

  Future<int> deleteUnreferenced(Set<String> referencedPaths) async {
    if (!await imagesDirectory.exists()) return 0;
    var deleted = 0;
    await for (final entity in imagesDirectory.list()) {
      if (entity is! File) continue;
      final relativePath = p.posix.join(imagesFolder, p.basename(entity.path));
      if (referencedPaths.contains(relativePath)) continue;
      try {
        await entity.delete();
        deleted++;
      } catch (error, stackTrace) {
        AppLogger.error(
          source: 'ImageStorageService',
          function: 'deleteUnreferenced',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
    return deleted;
  }

  static Future<String?> _pickWithImagePicker(ImagePickSource source) async {
    final file = await ImagePicker().pickImage(
      source: source == ImagePickSource.camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: maxImageDimension.toDouble(),
      maxHeight: maxImageDimension.toDouble(),
      imageQuality: imageQuality,
    );
    return file?.path;
  }
}
