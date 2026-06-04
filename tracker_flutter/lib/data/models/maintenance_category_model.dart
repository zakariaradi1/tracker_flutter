class MaintenanceCategoryModel {
  final String id;
  final String userId;
  final String name;
  final String? icon;

  const MaintenanceCategoryModel({
    required this.id,
    required this.userId,
    required this.name,
    this.icon,
  });

  factory MaintenanceCategoryModel.fromJson(Map<String, dynamic> json) {
    return MaintenanceCategoryModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      name: json['name'] ?? '',
      icon: json['icon'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'name': name,
      'icon': icon,
    };
  }
}
