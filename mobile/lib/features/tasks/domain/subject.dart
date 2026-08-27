class Subject {
  final String id;
  final String name;
  final String color;

  Subject({
    required this.id,
    required this.name,
    required this.color,
  });

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'] as String,
      name: json['name'] as String,
      color: json['color'] as String? ?? '#4F46E5',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'color': color,
    };
  }
}
