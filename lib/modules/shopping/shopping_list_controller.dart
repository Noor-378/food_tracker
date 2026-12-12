import 'dart:async';

import 'package:get/get.dart';

import '../../app/core/helpers/validators.dart';
import '../../app/core/services/app_logger.dart';
import '../../app/core/utils/app_formatters.dart';
import '../../app/core/widgets/app_feedback.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/models/shopping.dart';
import '../../data/repositories/shopping_repository.dart';

class ShoppingItemInput {
  const ShoppingItemInput({this.id, required this.name, this.quantity = '', this.unit = '', this.category = ''});

  final int? id;
  final String name;
  final String quantity;
  final String unit;
  final String category;
}

class ShoppingRow {
  const ShoppingRow.header(this.label, {this.purchasedSection = false}) : item = null;

  const ShoppingRow.item(ShoppingItem this.item)
      : label = null,
        purchasedSection = false;

  final String? label;
  final ShoppingItem? item;
  final bool purchasedSection;

  bool get isHeader => item == null;
}

class ShoppingListController extends GetxController {
  ShoppingListController({required this.listId, required this._shopping, required this._notifier});

  static const String headerId = 'header';
  static const String itemsId = 'items';
  static const int maxUnitLength = 30;
  static const int maxCategoryLength = 100;
  static const double maxQuantity = 100000;

  final int listId;
  final ShoppingRepository _shopping;
  final DataChangeNotifier _notifier;

  bool isLoading = true;
  bool notFound = false;
  String? errorKey;
  ShoppingList? list;
  List<ShoppingItem> items = const [];
  List<ShoppingRow> rows = const [];
  List<String> categories = const [];
  StreamSubscription<DataChange>? _subscription;
  int _generation = 0;

  int get purchasedCount => items.where((item) => item.purchased).length;

  bool get hasPurchased => items.any((item) => item.purchased);

  double get progress => items.isEmpty ? 0 : purchasedCount / items.length;

  @override
  void onInit() {
    super.onInit();
    _subscription = _notifier.changes.listen((change) {
      if (change == DataChange.shopping) unawaited(load(showLoading: false));
    });
    unawaited(load());
  }

  Future<void> load({bool showLoading = true}) async {
    final generation = ++_generation;
    if (showLoading) {
      isLoading = true;
      update([headerId, itemsId]);
    }
    try {
      final loaded = await _shopping.getList(listId);
      final loadedItems = loaded == null ? const <ShoppingItem>[] : await _shopping.items(listId);
      if (generation != _generation) return;
      list = loaded;
      notFound = loaded == null;
      _setItems(loadedItems);
      errorKey = null;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ShoppingListController', function: 'load', error: error, stackTrace: stackTrace);
      if (generation == _generation) errorKey = 'error_database';
    } finally {
      if (generation == _generation) {
        isLoading = false;
        update([headerId, itemsId]);
      }
    }
  }

  void _setItems(List<ShoppingItem> value) {
    items = value;
    rows = buildRows(value);
    final labels = <String>{};
    for (final item in value) {
      final label = item.categoryLabel;
      if (label != null) labels.add(label);
    }
    categories = labels.toList()..sort();
  }

  static List<ShoppingRow> buildRows(List<ShoppingItem> items) {
    final grouped = <String?, List<ShoppingItem>>{};
    final purchased = <ShoppingItem>[];
    for (final item in items) {
      if (item.purchased) {
        purchased.add(item);
      } else {
        grouped.putIfAbsent(item.categoryLabel, () => []).add(item);
      }
    }
    final labels = grouped.keys.whereType<String>().toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return [
      for (final label in labels) ...[
        ShoppingRow.header(label),
        for (final item in grouped[label]!) ShoppingRow.item(item),
      ],
      if (grouped.containsKey(null)) ...[
        if (labels.isNotEmpty) const ShoppingRow.header(null),
        for (final item in grouped[null]!) ShoppingRow.item(item),
      ],
      if (purchased.isNotEmpty) ...[
        const ShoppingRow.header(null, purchasedSection: true),
        for (final item in purchased) ShoppingRow.item(item),
      ],
    ];
  }

  Future<void> togglePurchased(ShoppingItem item) async {
    final id = item.id;
    if (id == null) return;
    final previous = items;
    final purchased = !item.purchased;
    _generation++;
    _setItems([for (final current in items) current.id == id ? current.copyWith(purchased: purchased) : current]);
    update([headerId, itemsId]);
    try {
      await _shopping.setPurchased(id, purchased);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ShoppingListController', function: 'togglePurchased', error: error, stackTrace: stackTrace);
      _setItems(previous);
      update([headerId, itemsId]);
      AppFeedback.error('error_database'.tr);
    }
  }

  String? validateName(String? value) => Validators.requiredText(value, maxLength: ShoppingItem.maxNameLength);

  String? validateQuantity(String? value) => Validators.optionalPositive(value, max: maxQuantity);

  String? validateUnit(String? value) => Validators.optionalText(value, maxLength: maxUnitLength);

  String? validateCategory(String? value) => Validators.optionalText(value, maxLength: maxCategoryLength);

  String? validateListName(String? value) => Validators.requiredText(value, maxLength: ShoppingList.maxNameLength);

  bool _isValid(ShoppingItemInput input) =>
      validateName(input.name) == null &&
      validateQuantity(input.quantity) == null &&
      validateUnit(input.unit) == null &&
      validateCategory(input.category) == null;

  Future<bool> saveItem(ShoppingItemInput input) async {
    if (!_isValid(input)) return false;
    final existing = input.id == null ? null : items.firstWhereOrNull((item) => item.id == input.id);
    final item = ShoppingItem(
      id: input.id,
      listId: listId,
      name: input.name.trim(),
      quantity: Validators.parseNumber(input.quantity),
      unit: input.unit.trim().isEmpty ? null : input.unit.trim(),
      categoryLabel: input.category.trim().isEmpty ? null : input.category.trim(),
      purchased: existing?.purchased ?? false,
      sourceTemplateId: existing?.sourceTemplateId,
      sortOrder: existing?.sortOrder ?? 0,
    );
    try {
      if (input.id == null) {
        await _shopping.addItem(item);
      } else {
        await _shopping.updateItem(item);
      }
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ShoppingListController', function: 'saveItem', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return false;
    }
  }

  Future<ShoppingItem?> deleteItem(ShoppingItem item) async {
    final id = item.id;
    if (id == null) return null;
    try {
      final deleted = await _shopping.deleteItem(id);
      if (deleted != null) {
        AppFeedback.withAction(
          message: 'feedback_deleted'.tr,
          actionLabel: 'action_undo'.tr,
          onAction: () => restore([deleted]),
        );
      }
      return deleted;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ShoppingListController', function: 'deleteItem', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return null;
    }
  }

  Future<List<ShoppingItem>> clearPurchased() async {
    try {
      final removed = await _shopping.clearPurchased(listId);
      if (removed.isNotEmpty) {
        AppFeedback.withAction(
          message: 'shopping_cleared'.trParams({'count': '${removed.length}'}),
          actionLabel: 'action_undo'.tr,
          onAction: () => restore(removed),
        );
      }
      return removed;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ShoppingListController', function: 'clearPurchased', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return const [];
    }
  }

  Future<void> restore(List<ShoppingItem> removed) async {
    try {
      await _shopping.restoreItems(removed);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ShoppingListController', function: 'restore', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
    }
  }

  Future<void> uncheckAll() async {
    if (!hasPurchased) return;
    try {
      await _shopping.setAllPurchased(listId, false);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ShoppingListController', function: 'uncheckAll', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
    }
  }

  Future<bool> rename(String name) async {
    if (validateListName(name) != null) return false;
    try {
      await _shopping.renameList(listId, name);
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ShoppingListController', function: 'rename', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return false;
    }
  }

  static String amountText(ShoppingItem item) {
    final quantity = item.quantity;
    final unit = item.unit;
    if (quantity == null) return unit ?? '';
    final number = AppFormatters.number(quantity, maxDecimals: 2);
    return unit == null ? number : '$number $unit';
  }

  String shareText() {
    final buffer = StringBuffer(list?.name ?? '');
    for (final row in rows) {
      final item = row.item;
      if (item == null) {
        final label = row.purchasedSection ? 'shopping_purchased'.tr : (row.label ?? 'shopping_other'.tr);
        buffer
          ..writeln()
          ..writeln()
          ..write(label);
        continue;
      }
      final amount = amountText(item);
      buffer
        ..writeln()
        ..write('${item.purchased ? '[x]' : '[ ]'} ${item.name}${amount.isEmpty ? '' : ' - $amount'}');
    }
    return buffer.toString().trim();
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
