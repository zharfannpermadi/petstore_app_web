import 'package:flutter/material.dart';
import 'package:petstore_app/domain/entities/pet_entity.dart';

class PetDetailPage extends StatelessWidget {
  final PetEntity pet;
  const PetDetailPage({super.key, required this.pet});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(pet.name)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.pets, size: 100, color: Colors.teal),
            const SizedBox(height: 16),
            Text('ID: ${pet.id ?? '-'}'),
            Text('Status: ${pet.status ?? '-'}'),
            const Spacer(),
            ElevatedButton.icon(
              icon: const Icon(Icons.shopping_cart),
              label: const Text('Buy'),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('You bought ${pet.name}')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
