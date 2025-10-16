import 'package:json_annotation/json_annotation.dart';

part 'pet_model.g.dart';

@JsonSerializable()
class PetModel {
  int? id;
  String name;
  String? status;
  List<String>? photoUrls;
  String? description;

  PetModel({
    this.id,
    required this.name,
    this.status,
    this.photoUrls,
    this.description,
  });

  factory PetModel.fromJson(Map<String, dynamic> json) {
    return PetModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      name: json['name'] ?? 'Unknown',
      status: json['status'] ?? '',
      description: json['description'] ?? '',
      photoUrls:
          (json['photoUrls'] is List)
              ? List<String>.from(
                (json['photoUrls'] as List).whereType<String>(),
              )
              : [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'status': status,
    'description': description,
    'photoUrls': photoUrls ?? [],
  };
}
