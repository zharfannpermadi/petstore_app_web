import '../entities/pet_entity.dart';

abstract class PetRepository {
  Future<List<PetEntity>> getPetsByStatus(String status);
  Future<PetEntity> getPet(int id);
  Future<PetEntity> createPet(PetEntity pet);
  Future<PetEntity> updatePet(PetEntity pet);
  Future<void> deletePet(int id);
}
