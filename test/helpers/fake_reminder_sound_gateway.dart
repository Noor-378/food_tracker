import 'package:food_tracker/app/core/services/reminder_sound_gateway.dart';
import 'package:food_tracker/data/models/reminder.dart';

class FakeReminderSoundGateway implements ReminderSoundGateway {
  bool supported = true;
  ReminderSound? nextPick;
  Object? pickError;
  final List<String> deleted = [];
  final List<String?> previewed = [];
  int stops = 0;
  final List<Set<String>> cleanups = [];

  @override
  Future<bool> isSupported() async => supported;

  @override
  Future<ReminderSound?> pickAndImport() async {
    final error = pickError;
    if (error != null) throw error;
    return nextPick;
  }

  @override
  Future<void> delete(String uri) async => deleted.add(uri);

  @override
  Future<void> cleanup(Set<String> keep) async => cleanups.add(keep);

  @override
  Future<void> preview(String? uri) async => previewed.add(uri);

  @override
  Future<void> stopPreview() async => stops++;
}
