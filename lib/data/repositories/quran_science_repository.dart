import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/quran_science_model.dart';

final quranScienceProvider = FutureProvider<List<QuranScienceModel>>((ref) async {
  final raw = await rootBundle.loadString('assets/data/quran_science.json');
  final list = (json.decode(raw) as List).cast<Map<String, dynamic>>();
  return list.map((json) => QuranScienceModel.fromJson(json)).toList();
});
