import '../../../data/repositories/food_entry_repository.dart';
import 'app_logger.dart';
import 'image_storage_service.dart';

class MaintenanceService {
  MaintenanceService(this._entries, this._images);

  final FoodEntryRepository _entries;
  final ImageStorageService _images;

  Future<int> removeOrphanedImages() async {
    try {
      final referenced = await _entries.referencedImagePaths();
      return await _images.deleteUnreferenced(referenced);
    } catch (error, stackTrace) {
      AppLogger.error(
        source: 'MaintenanceService',
        function: 'removeOrphanedImages',
        error: error,
        stackTrace: stackTrace,
      );
      return 0;
    }
  }
}
