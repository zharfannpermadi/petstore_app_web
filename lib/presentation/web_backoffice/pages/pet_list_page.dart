import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:petstore_app/domain/entities/pet_entity.dart';

import '../../../shared/providers.dart';

class PetListPage extends ConsumerWidget {
  const PetListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedStatus = ref.watch(petStatusFilterProvider);
    final petsAsync = ref.watch(petsByStatusProvider(selectedStatus));

    return Scaffold(
      appBar: AppBar(title: const Text('🐾 Petstore Backoffice')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const Text(
                  'Filter by Status:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: selectedStatus,
                  items: const [
                    DropdownMenuItem(
                      value: 'available',
                      child: Text('Available'),
                    ),
                    DropdownMenuItem(value: 'pending', child: Text('Pending')),
                    DropdownMenuItem(value: 'sold', child: Text('Sold')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      ref.read(petStatusFilterProvider.notifier).state = value;
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Reload pets',
                  onPressed: () {
                    ref.invalidate(petsByStatusProvider(selectedStatus));
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: petsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                data: (pets) {
                  if (pets.isEmpty) {
                    return const Center(child: Text('No pets found.'));
                  }
                  return _PetTable(pets: pets, ref: ref);
                },
                error: (err, stack) => Center(child: Text('Error: $err')),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Add Pet'),
          content: TextField(
            controller: nameCtrl,
            decoration: const InputDecoration(labelText: 'Pet name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;
                final currentStatus = ref.read(petStatusFilterProvider);

                final repo = ref.read(petRepositoryProvider);
                final randomId = Random().nextInt(1000000);

                // create pet entity
                final newPet = PetEntity(
                  id: randomId,
                  name: name,
                  status: currentStatus,
                  photoUrls: ['string'],
                  description: "",
                );

                try {
                  await repo.createPet(newPet);
                  ref.invalidate(petsByStatusProvider(currentStatus));

                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Pet "$name" added to $currentStatus list!',
                        ),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error creating pet: $e')),
                    );
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}

class _PetTable extends StatelessWidget {
  final List<PetEntity> pets;
  final WidgetRef ref;
  const _PetTable({required this.pets, required this.ref});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: DataTable(
        columns: const [
          DataColumn(label: Text('ID')),
          DataColumn(label: Text('Name')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('Actions')),
        ],
        rows:
            pets.map((p) {
              return DataRow(
                cells: [
                  DataCell(Text('${p.id ?? '-'}')),
                  DataCell(Text(p.name)),
                  DataCell(Text(p.status ?? '-')),
                  DataCell(
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showEditDialog(context, ref, p),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deletePet(context, ref, p),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
      ),
    );
  }

  void _showEditDialog(BuildContext context, WidgetRef ref, PetEntity pet) {
    final nameCtrl = TextEditingController(text: pet.name);
    String selectedStatus = pet.status ?? 'available';

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text('Edit Pet'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Pet name'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: const [
                    DropdownMenuItem(
                      value: 'available',
                      child: Text('Available'),
                    ),
                    DropdownMenuItem(value: 'pending', child: Text('Pending')),
                    DropdownMenuItem(value: 'sold', child: Text('Sold')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      selectedStatus = value;
                    }
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final name = nameCtrl.text.trim();

                  if (name.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Pet name cannot be empty')),
                    );
                    return;
                  }

                  final repo = ref.read(petRepositoryProvider);
                  final currentStatus = ref.read(petStatusFilterProvider);

                  final updated = PetEntity(
                    id: pet.id,
                    name: name,
                    status: selectedStatus,
                    photoUrls: pet.photoUrls ?? ['string'],
                    description: pet.description,
                  );

                  try {
                    await repo.updatePet(updated);
                    ref.invalidate(petsByStatusProvider(currentStatus));

                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Updated pet "$name" successfully'),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error updating pet: $e')),
                      );
                    }
                  }
                },
                child: const Text('Update'),
              ),
            ],
          ),
    );
  }

  Future<void> _deletePet(
    BuildContext context,
    WidgetRef ref,
    PetEntity pet,
  ) async {
    final repo = ref.read(petRepositoryProvider);

    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (_) => AlertDialog(
            title: Text('Delete ${pet.name}?'),
            content: const Text('Are you sure you want to delete this pet?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
            ],
          ),
    );

    if (confirmed == true && pet.id != null) {
      try {
        await repo.deletePet(pet.id!);

        // 🟢 Get current status filter from provider
        final currentStatus = ref.read(petStatusFilterProvider);

        // 🟢 Invalidate provider to trigger re-fetch
        ref.invalidate(petsByStatusProvider(currentStatus));

        // 🟢 Show confirmation snackbar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Deleted ${pet.name} successfully')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting ${pet.name}: $e')),
        );
      }
    }
  }
}
