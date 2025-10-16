import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:petstore_app/presentation/mobile/pages/pet_detail_page.dart';
import 'package:petstore_app/shared/providers.dart';

class PetListMobilePage extends ConsumerWidget {
  const PetListMobilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final petsAsync = ref.watch(petsByStatusProvider('available'));

    return Scaffold(
      appBar: AppBar(title: const Text('🐶 Petstore Mobile')),
      body: petsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),

        data: (pets) {
          if (pets.isEmpty) {
            return const Center(child: Text('No pets available'));
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(petsByStatusProvider('available'));
              // Wait for provider to reload
              await ref.read(petsByStatusProvider('available').future);
            },
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              itemCount: pets.length,
              itemBuilder: (context, i) {
                final pet = pets[i];

                Color statusColor;
                switch (pet.status) {
                  case 'available':
                    statusColor = Colors.green;
                    break;
                  case 'pending':
                    statusColor = Colors.orange;
                    break;
                  case 'sold':
                    statusColor = Colors.red;
                    break;
                  default:
                    statusColor = Colors.grey;
                }

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    onTap:
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PetDetailPage(pet: pet),
                          ),
                        ),
                    leading: CircleAvatar(
                      backgroundImage:
                          pet.photoUrls != null && pet.photoUrls!.isNotEmpty
                              ? NetworkImage(pet.photoUrls!.first)
                              : null,
                      child:
                          pet.photoUrls == null || pet.photoUrls!.isEmpty
                              ? const Icon(Icons.pets)
                              : null,
                    ),
                    title: Text(pet.name),
                    subtitle: Row(
                      children: [
                        const Text('Status: '),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            pet.status ?? 'Unknown',
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    trailing: ElevatedButton(
                      child: const Text('Buy'),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('You bought "${pet.name}"')),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
