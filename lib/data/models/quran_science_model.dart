import 'package:equatable/equatable.dart';

class QuranScienceModel extends Equatable {
  const QuranScienceModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.content,
  });

  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String icon;
  final String content;

  factory QuranScienceModel.fromJson(Map<String, dynamic> json) {
    return QuranScienceModel(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      description: json['description'] as String,
      icon: json['icon'] as String,
      content: json['content'] as String,
    );
  }

  @override
  List<Object?> get props => [id, title, subtitle, description, icon, content];
}
