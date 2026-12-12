import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/services/app_logger.dart';
import 'package:food_tracker/app/core/services/image_storage_service.dart';
import 'package:food_tracker/app/core/services/maintenance_service.dart';
import 'package:food_tracker/data/repositories/food_entry_repository.dart';

import '../helpers/test_environment.dart';

class _FailingEntries extends Fake implements FoodEntryRepository {
  @override
  Future<Set<String>> referencedImagePaths() => Future.error(StateError('db closed'));
}

void main() {
  late Directory sourceDirectory;

  setUp(() {
    sourceDirectory = Directory.systemTemp.createTempSync('picked_');
    addTearDown(() => sourceDirectory.deleteSync(recursive: true));
  });

  File createPicked(String name) => File('${sourceDirectory.path}/$name')..writeAsBytesSync([1, 2, 3]);

  test('stores a copy under images with a relative path', () async {
    final images = createTestImages();
    final relative = await images.storeFile(createPicked('photo.PNG'));
    expect(relative, startsWith('images/'));
    expect(relative, endsWith('.png'));
    expect(images.resolve(relative).readAsBytesSync(), [1, 2, 3]);
  });

  test('each stored file gets a unique name', () async {
    final images = createTestImages();
    final picked = createPicked('a.jpg');
    final first = await images.storeFile(picked);
    final second = await images.storeFile(picked);
    expect(first, isNot(second));
  });

  test('pickAndStore stores the picked file and returns null when cancelled', () async {
    final picked = createPicked('meal.jpg');
    final sources = <ImagePickSource>[];
    final images = createTestImages(pick: (source) async {
      sources.add(source);
      return source == ImagePickSource.camera ? picked.path : null;
    });
    final stored = await images.pickAndStore(ImagePickSource.camera);
    expect(stored, isNotNull);
    expect(images.resolve(stored!).existsSync(), isTrue);
    expect(await images.pickAndStore(ImagePickSource.gallery), isNull);
    expect(sources, [ImagePickSource.camera, ImagePickSource.gallery]);
  });

  test('deleteUnreferenced removes only orphaned files', () async {
    final images = createTestImages();
    final kept = await images.storeFile(createPicked('keep.jpg'));
    final orphan = await images.storeFile(createPicked('orphan.jpg'));
    final deleted = await images.deleteUnreferenced({kept});
    expect(deleted, 1);
    expect(images.resolve(kept).existsSync(), isTrue);
    expect(images.resolve(orphan).existsSync(), isFalse);
  });

  test('deleteUnreferenced handles a missing images folder', () async {
    expect(await createTestImages().deleteUnreferenced({}), 0);
  });

  test('maintenance removes images no entry or template references', () async {
    final environment = await TestEnvironment.create();
    final used = await environment.images.storeFile(createPicked('used.jpg'));
    final unused = await environment.images.storeFile(createPicked('unused.jpg'));
    await environment.entries.add(sampleEntry(imagePath: used));

    final removed = await MaintenanceService(environment.entries, environment.images).removeOrphanedImages();

    expect(removed, 1);
    expect(environment.images.resolve(used).existsSync(), isTrue);
    expect(environment.images.resolve(unused).existsSync(), isFalse);
  });

  test('maintenance logs and survives repository failures', () async {
    final logs = <String>[];
    final original = AppLogger.sink;
    AppLogger.sink = logs.add;
    addTearDown(() => AppLogger.sink = original);

    final removed = await MaintenanceService(_FailingEntries(), createTestImages()).removeOrphanedImages();

    expect(removed, 0);
    expect(logs.single, contains('Service: MaintenanceService'));
  });
}
