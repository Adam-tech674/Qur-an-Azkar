import 'package:equatable/equatable.dart';

class AzkarModel extends Equatable {
  const AzkarModel({
    required this.id,
    required this.category,
    required this.arabic,
    required this.translation,
    required this.transliteration,
    required this.count,
    required this.reference,
    this.audioUrl,
  });

  final String id;
  final String category;
  final String arabic;
  final String translation;
  final String transliteration;
  final int count;
  final String reference;
  final String? audioUrl;

  factory AzkarModel.fromJson(Map<String, dynamic> json) {
    return AzkarModel(
      id: json['id'] as String,
      category: json['category'] as String,
      arabic: json['arabic'] as String,
      translation: json['translation'] as String,
      transliteration: json['transliteration'] as String,
      count: json['count'] as int,
      reference: json['reference'] as String,
      audioUrl: json['audioUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'arabic': arabic,
      'translation': translation,
      'transliteration': transliteration,
      'count': count,
      'reference': reference,
      'audioUrl': audioUrl,
    };
  }

  @override
  List<Object?> get props => [
        id,
        category,
        arabic,
        translation,
        transliteration,
        count,
        reference,
        audioUrl,
      ];
}
