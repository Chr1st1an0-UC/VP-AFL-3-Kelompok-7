import 'package:flutter/foundation.dart';

import '../pet.dart';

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