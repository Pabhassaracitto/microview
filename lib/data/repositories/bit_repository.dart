import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/core/database/hive_setup.dart';

class BitRepository {
  late Box<Bit> _box;

  BitRepository() {
    _box = Hive.box<Bit>(HiveSetup.bitsBox);
  }

  List<Bit> getAll() {
    return _box.values.toList();
  }

  List<Bit> getByRealm(String realmId) {
    return _box.values.where((bit) => bit.realmId == realmId).toList();
  }

  List<Bit> getByCategory(String categoryId) {
    return _box.values.where((bit) => bit.categoryId == categoryId).toList();
  }

  Bit? getById(String id) {
    return _box.get(id);
  }

  Future<void> add(Bit bit) async {
    await _box.put(bit.id, bit);
  }

  Future<void> addAll(List<Bit> bits) async {
    final entries = {for (var bit in bits) bit.id: bit};
    await _box.putAll(entries);
  }

  Future<void> update(Bit bit) async {
    await _box.put(bit.id, bit);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  List<Bit> getBySource(BitSource source) {
    return _box.values.where((bit) => bit.source == source).toList();
  }

  List<Bit> search(String query) {
    final lowerQuery = query.toLowerCase();
    return _box.values
        .where((bit) =>
            bit.nameVi.toLowerCase().contains(lowerQuery) ||
            (bit.nameEn?.toLowerCase().contains(lowerQuery) ?? false))
        .toList();
  }

  Stream<BoxEvent> watch() {
    return _box.watch();
  }

  int get totalCount => _box.length;
}
