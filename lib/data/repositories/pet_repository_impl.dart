import 'package:petstore_app/core/api_client.dart';
import 'package:petstore_app/domain/entities/pet_entity.dart';

import '../../domain/repositories/pet_repository.dart';
import '../models/pet_model.dart';

class PetRepositoryImpl implements PetRepository {
  final ApiClient api;

  PetRepositoryImpl(this.api);

  @override
  Future<PetEntity> createPet(PetEntity pet) async {
    final model = PetModel(
      id: pet.id,
      name: pet.name,
      status: pet.status,
      photoUrls: pet.photoUrls,
      description: pet.description,
    );
    final resp = await api.post('/pet', model.toJson());
    final data = Map<String, dynamic>.from(resp.data);
    return PetEntity(
      id: data['id'],
      name: data['name'] ?? pet.name,
      status: data['status'] ?? pet.status,
      photoUrls:
          (data['photoUrls'] is List)
              ? List<String>.from(data['photoUrls'])
              : pet.photoUrls ?? [],
      description: data['description'] ?? pet.description,
    );
  }

  @override
  Future<void> deletePet(int id) async {
    await api.delete('/pet/$id');
  }

  @override
  Future<PetEntity> getPet(int id) async {
    final resp = await api.get('/pet/$id');
    final model = PetModel.fromJson(Map<String, dynamic>.from(resp.data));
    return PetEntity(
      id: model.id,
      name: model.name,
      status: model.status,
      photoUrls: model.photoUrls,
      description: model.description,
    );
  }

  @override
  Future<List<PetEntity>> getPetsByStatus(String status) async {
    final resp = await api.get(
      '/pet/findByStatus',
      queryParameters: {'status': status},
    );
    final List data = resp.data as List;
    return data.map((e) {
      final m = PetModel.fromJson(Map<String, dynamic>.from(e));
      return PetEntity(
        id: m.id,
        name: m.name,
        status: m.status,
        photoUrls: m.photoUrls,
        description: m.description,
      );
    }).toList();
  }

  @override
  Future<PetEntity> updatePet(PetEntity pet) async {
    final model = PetModel(
      id: pet.id,
      name: pet.name,
      status: pet.status,
      photoUrls: pet.photoUrls,
      description: pet.description,
    );
    final resp = await api.put('/pet', model.toJson());
    final m = PetModel.fromJson(Map<String, dynamic>.from(resp.data));
    return PetEntity(
      id: m.id,
      name: m.name,
      status: m.status,
      photoUrls: m.photoUrls,
      description: m.description,
    );
  }
}
