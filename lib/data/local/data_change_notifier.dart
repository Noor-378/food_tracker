import 'dart:async';

enum DataChange { entries, templates, categories, goals, water, settings, mealPlans, weight, measurements, journal, fasting, shopping, reminders, steps }

class DataChangeNotifier {
  final StreamController<DataChange> _controller = StreamController<DataChange>.broadcast();

  Stream<DataChange> get changes => _controller.stream;

  Stream<DataChange> where(Set<DataChange> kinds) => changes.where(kinds.contains);

  void notify(DataChange change) {
    if (!_controller.isClosed) _controller.add(change);
  }

  Future<void> dispose() => _controller.close();
}
