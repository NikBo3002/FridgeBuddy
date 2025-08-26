class Ingredient {
  final String name;
  final String expirationDate;
  final String additionalInfo;
  final String? icon;

  Ingredient({
    required this.name,
    required this.expirationDate,
    required this.additionalInfo,
    this.icon,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'expirationDate': expirationDate,
    'additionalInfo': additionalInfo,
    'icon': icon,
  };

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      name: json['name'] as String,
      expirationDate: json['expirationDate'] as String,
      additionalInfo: json['additionalInfo'] as String,
      icon: json['icon'] as String?,
    );
  }
}