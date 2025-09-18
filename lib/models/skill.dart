class Skill {
  String name;

  Skill({required this.name});

  Map<String, dynamic> toJson() => {'name': name};

  factory Skill.fromJson(Map<String, dynamic> json) => Skill(name: json['name']);
}