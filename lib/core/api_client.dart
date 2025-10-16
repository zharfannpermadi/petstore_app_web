import 'package:dio/dio.dart';
import 'package:petstore_app/domain/entities/pet_entity.dart';

class ApiClient {
  static const baseUrl = 'https://petstore3.swagger.io/api/v3';
  final Dio dio;

  ApiClient({Dio? dioClient})
    : dio = dioClient ?? Dio(BaseOptions(baseUrl: baseUrl));

  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) {
    return dio.get(path, queryParameters: queryParameters);
  }

  Future<Response> post(String path, dynamic data) {
    return dio.post(path, data: data);
  }

  Future<Response> put(String path, dynamic data) {
    return dio.put(path, data: data);
  }

  Future<Response> delete(String path) {
    return dio.delete(path, options: Options(responseType: ResponseType.plain));
  }

  // Fetch pets by status
  Future<List<PetEntity>> getPetsByStatus(String status) async {
    final response = await get(
      '/pet/findByStatus',
      queryParameters: {'status': status},
    );
    final List data = response.data is List ? response.data : [];
    return data.map((e) => PetEntity.fromJson(e)).toList();
  }

  // Create a new pet
  Future<PetEntity> createPet(PetEntity pet) async {
    final response = await post('/pet', pet.toJson());
    return PetEntity.fromJson(response.data);
  }

  // Update an existing pet
  Future<PetEntity> updatePet(PetEntity pet) async {
    final response = await put('/pet', pet.toJson());
    return PetEntity.fromJson(response.data);
  }

  // Delete a pet by ID
  Future<void> deletePet(int id) async {
    await delete('/pet/$id');
  }
}
