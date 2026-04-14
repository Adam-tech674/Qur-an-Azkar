import 'package:equatable/equatable.dart';

class BookmarkEntity extends Equatable {
  const BookmarkEntity({
    required this.id,
    required this.surahNumber,
    required this.ayahNumber,
    required this.note,
    required this.createdAt,
  });

  final int id;
  final int surahNumber;
  final int ayahNumber;
  final String note;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id];
}
