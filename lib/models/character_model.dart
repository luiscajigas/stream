class Character {
  const Character({
    required this.id,
    required this.name,
    required this.race,
    required this.gender,
    required this.ki,
    required this.affiliation,
    required this.imageUrl,
  });

  final int id;
  final String name;
  final String race;
  final String gender;
  final String ki;
  final String affiliation;
  final String imageUrl;

  factory Character.fromJson(Map<String, dynamic> json) {
    final idValue = json['id'];

    return Character(
      id: idValue is int ? idValue : int.tryParse('$idValue') ?? 0,
      name: '${json['name'] ?? ''}'.trim(),
      race: '${json['race'] ?? ''}'.trim(),
      gender: '${json['gender'] ?? ''}'.trim(),
      ki: '${json['ki'] ?? ''}'.trim(),
      affiliation: '${json['affiliation'] ?? ''}'.trim(),
      imageUrl: '${json['image'] ?? ''}'.trim(),
    );
  }
}
