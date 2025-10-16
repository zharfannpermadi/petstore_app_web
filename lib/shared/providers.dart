// lib/shared/providers.dart
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:petstore_app/core/api_client.dart';
import 'package:petstore_app/domain/entities/pet_entity.dart';

import '../data/repositories/pet_repository_impl.dart';
import '../domain/repositories/pet_repository.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());
final petRepositoryProvider = Provider<PetRepository>(
  (ref) => PetRepositoryImpl(ref.read(apiClientProvider)),
);

final petsByStatusProvider = FutureProvider.family<List<PetEntity>, String>((
  ref,
  status,
) async {
  final repo = ref.read(petRepositoryProvider);
  return repo.getPetsByStatus(status);
});

final petStatusFilterProvider = StateProvider<String>((ref) => 'available');
