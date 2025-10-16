class PetEntity {
  final int? id;
  final String name;
  final String? status;
  final List<String>? photoUrls;
  final String? description;

  PetEntity({
    this.id,
    required this.name,
    this.status,
    this.photoUrls,
    this.description,
  });

  factory PetEntity.fromJson(Map<String, dynamic> json) => PetEntity(
    id: json['id'],
    name: json['name'] ?? 'Unknown',
    status: json['status'],
    description: json['description'],
    photoUrls:
        (json['photoUrls'] is List) ? List<String>.from(json['photoUrls']) : [],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'status': status,
    'description': description,
    'photoUrls': photoUrls ?? [],
  };
}
