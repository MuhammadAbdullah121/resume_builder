class Project {
  String title;
  String description;
  String link;

  Project({required this.title, required this.description, required this.link});

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'link': link,
  };

  factory Project.fromJson(Map<String, dynamic> json) => Project(
    title: json['title'],
    description: json['description'],
    link: json['link'],
  );
}