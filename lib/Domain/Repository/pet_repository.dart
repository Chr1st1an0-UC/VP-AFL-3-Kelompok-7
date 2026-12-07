import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../pet.dart';
import '../../Model/Service/storage_service.dart';

abstract class PetRepository implements Listenable {
  Future<void> load();

  List<Pet> get pets;

  String? get selectedPetId;
  Pet? get selectedPet;

  Pet? findById(String id);

  bool isNameTaken(String name);

  Future<void> selectPet(String id);
  Future<void> addPet(Pet pet);
  Future<void> updatePet(Pet pet);
  Future<void> updatePets(List<Pet> updated);
  Future<void> removePet(String id);
}

class PetRepositoryImpl extends ChangeNotifier implements PetRepository {
  PetRepositoryImpl(this._storage);

  final StorageService _storage;

  static const _storageKey = 'pets_state';

  List<Pet> _pets = [];
  String? _selectedPetId;

  @override
  List<Pet> get pets => List.unmodifiable(_pets);

  @override
  String? get selectedPetId => _selectedPetId;

  @override
  Pet? get selectedPet => findById(_selectedPetId ?? '');

  @override
  Pet? findById(String id) {
    for (final p in _pets) {
      if (p.id == id) return p;
    }
    return null;
  }

  @override
  bool isNameTaken(String name) {
    final target = name.trim().toLowerCase();
    return _pets.any((p) => p.name.toLowerCase() == target);
  }

  @override
  Future<void> load() async {
    final raw = await _storage.read(_storageKey);
    if (raw != null) {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      _pets = (json['pets'] as List)
          .map((e) => Pet.fromJson(e as Map<String, dynamic>))
          .toList();
      _selectedPetId = json['selectedPetId'] as String?;
      _ensureValidSelection();
    }
    notifyListeners();
  }

  @override
  Future<void> selectPet(String id) async {
    if (findById(id) == null) return;
    _selectedPetId = id;
    await _commit();
  }

  @override
  Future<void> addPet(Pet pet) async {
    _pets = [..._pets, pet];
    _selectedPetId ??= pet.id;
    await _commit();
  }

  @override
  Future<void> updatePet(Pet pet) => updatePets([pet]);

  @override
  Future<void> updatePets(List<Pet> updated) async {
    final byId = {for (final p in updated) p.id: p};
    _pets = [for (final p in _pets) byId[p.id] ?? p];
    await _commit();
  }

  @override
  Future<void> removePet(String id) async {
    _pets = _pets.where((p) => p.id != id).toList();
    _ensureValidSelection();
    await _commit();
  }

  void _ensureValidSelection() {
    if (_selectedPetId == null || findById(_selectedPetId!) == null) {
      _selectedPetId = _pets.isEmpty ? null : _pets.first.id;
    }
  }

  Future<void> _commit() async {
    notifyListeners();
    await _storage.write(
      _storageKey,
      jsonEncode({
        'pets': _pets.map((p) => p.toJson()).toList(),
        'selectedPetId': _selectedPetId,
      }),
    );
  }
}