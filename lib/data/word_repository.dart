import 'package:flutter/material.dart';
import '../models/word_model.dart';
import '../models/category_model.dart';

/// Single source of truth for all game data.
/// Extend by adding words to [allWords] or new [CategoryModel]s to [categories].
class WordRepository {
  // ── Category definitions ──────────────────────────────────────────────────

  static const List<CategoryModel> categories = [
    CategoryModel(
      id: 'animals', name: 'حيوانات', emoji: '🦁', unlockScore: 0,
      gradient: LinearGradient(colors: [Color(0xFFFF6B6B), Color(0xFFFF9A5C)]),
      accentColor: Color(0xFFFF7E5F),
    ),
    CategoryModel(
      id: 'fruits', name: 'فواكه', emoji: '🍎', unlockScore: 0,
      gradient: LinearGradient(colors: [Color(0xFF34D399), Color(0xFF059669)]),
      accentColor: Color(0xFF34D399),
    ),
    CategoryModel(
      id: 'transport', name: 'مواصلات', emoji: '🚗', unlockScore: 250,
      gradient: LinearGradient(colors: [Color(0xFF60A5FA), Color(0xFF3B82F6)]),
      accentColor: Color(0xFF60A5FA),
    ),
    CategoryModel(
      id: 'professions', name: 'مهن', emoji: '👨‍⚕️', unlockScore: 550,
      gradient: LinearGradient(colors: [Color(0xFFA78BFA), Color(0xFF7C3AED)]),
      accentColor: Color(0xFFA78BFA),
    ),
    CategoryModel(
      id: 'food', name: 'طعام', emoji: '🍞', unlockScore: 900,
      gradient: LinearGradient(colors: [Color(0xFFFFD60A), Color(0xFFF59E0B)]),
      accentColor: Color(0xFFFFD60A),
    ),
    CategoryModel(
      id: 'colors', name: 'ألوان', emoji: '🎨', unlockScore: 1400,
      gradient: LinearGradient(colors: [Color(0xFFF472B6), Color(0xFFEC4899)]),
      accentColor: Color(0xFFF472B6),
    ),
  ];

  // ── Word bank ─────────────────────────────────────────────────────────────

  static const List<WordModel> allWords = [
    // حيوانات
    WordModel(word: 'أسد',    emoji: '🦁', category: 'حيوانات', difficulty: 1),
    WordModel(word: 'قط',     emoji: '🐱', category: 'حيوانات', difficulty: 1),
    WordModel(word: 'كلب',    emoji: '🐶', category: 'حيوانات', difficulty: 1),
    WordModel(word: 'فيل',    emoji: '🐘', category: 'حيوانات', difficulty: 1),
    WordModel(word: 'نمر',    emoji: '🐯', category: 'حيوانات', difficulty: 1),
    WordModel(word: 'حوت',    emoji: '🐋', category: 'حيوانات', difficulty: 1),
    WordModel(word: 'أرنب',   emoji: '🐰', category: 'حيوانات', difficulty: 2),
    WordModel(word: 'ثعلب',   emoji: '🦊', category: 'حيوانات', difficulty: 2),
    WordModel(word: 'زرافة',  emoji: '🦒', category: 'حيوانات', difficulty: 2),
    WordModel(word: 'دلفين',  emoji: '🐬', category: 'حيوانات', difficulty: 2),
    // فواكه
    WordModel(word: 'موز',    emoji: '🍌', category: 'فواكه', difficulty: 1),
    WordModel(word: 'عنب',    emoji: '🍇', category: 'فواكه', difficulty: 1),
    WordModel(word: 'خوخ',    emoji: '🍑', category: 'فواكه', difficulty: 1),
    WordModel(word: 'تفاحة',  emoji: '🍎', category: 'فواكه', difficulty: 2),
    WordModel(word: 'مانجو',  emoji: '🥭', category: 'فواكه', difficulty: 2),
    WordModel(word: 'بطيخ',   emoji: '🍉', category: 'فواكه', difficulty: 2),
    WordModel(word: 'برتقال', emoji: '🍊', category: 'فواكه', difficulty: 3),
    WordModel(word: 'فراولة', emoji: '🍓', category: 'فواكه', difficulty: 3),
    // مواصلات
    WordModel(word: 'قطار',   emoji: '🚂', category: 'مواصلات', difficulty: 2),
    WordModel(word: 'سيارة',  emoji: '🚗', category: 'مواصلات', difficulty: 2),
    WordModel(word: 'حافلة',  emoji: '🚌', category: 'مواصلات', difficulty: 2),
    WordModel(word: 'سفينة',  emoji: '🚢', category: 'مواصلات', difficulty: 2),
    WordModel(word: 'دراجة',  emoji: '🚲', category: 'مواصلات', difficulty: 2),
    WordModel(word: 'طائرة',  emoji: '✈️', category: 'مواصلات', difficulty: 2),
    WordModel(word: 'مروحية', emoji: '🚁', category: 'مواصلات', difficulty: 3),
    // مهن
    WordModel(word: 'طبيب',   emoji: '👨‍⚕️', category: 'مهن', difficulty: 2),
    WordModel(word: 'معلم',   emoji: '👨‍🏫', category: 'مهن', difficulty: 2),
    WordModel(word: 'طيار',   emoji: '👨‍✈️', category: 'مهن', difficulty: 2),
    WordModel(word: 'طاهي',   emoji: '👨‍🍳', category: 'مهن', difficulty: 2),
    WordModel(word: 'شرطي',   emoji: '👮', category: 'مهن', difficulty: 2),
    WordModel(word: 'مهندس',  emoji: '👨‍💻', category: 'مهن', difficulty: 3),
    WordModel(word: 'محامي',  emoji: '⚖️', category: 'مهن', difficulty: 3),
    // طعام
    WordModel(word: 'خبز',    emoji: '🍞', category: 'طعام', difficulty: 1),
    WordModel(word: 'أرز',    emoji: '🍚', category: 'طعام', difficulty: 1),
    WordModel(word: 'حليب',   emoji: '🥛', category: 'طعام', difficulty: 2),
    WordModel(word: 'بيضة',   emoji: '🥚', category: 'طعام', difficulty: 2),
    WordModel(word: 'جبنة',   emoji: '🧀', category: 'طعام', difficulty: 2),
    WordModel(word: 'دجاج',   emoji: '🍗', category: 'طعام', difficulty: 2),
    WordModel(word: 'شوكولاتة', emoji: '🍫', category: 'طعام', difficulty: 3),
    // ألوان
    WordModel(word: 'أحمر',   emoji: '🔴', category: 'ألوان', difficulty: 2),
    WordModel(word: 'أزرق',   emoji: '🔵', category: 'ألوان', difficulty: 2),
    WordModel(word: 'أخضر',   emoji: '🟢', category: 'ألوان', difficulty: 2),
    WordModel(word: 'أصفر',   emoji: '🟡', category: 'ألوان', difficulty: 2),
    WordModel(word: 'أبيض',   emoji: '⬜', category: 'ألوان', difficulty: 2),
    WordModel(word: 'أسود',   emoji: '⬛', category: 'ألوان', difficulty: 2),
    WordModel(word: 'بنفسجي', emoji: '🟣', category: 'ألوان', difficulty: 3),
  ];

  // ── Queries ───────────────────────────────────────────────────────────────

  /// Returns all words for [categoryName], sorted by difficulty.
  List<WordModel> getWords(String categoryName) => allWords
      .where((w) => w.category == categoryName)
      .toList()
    ..sort((a, b) => a.difficulty.compareTo(b.difficulty));

  /// Returns [count] random distractors from the same category, excluding [word].
  List<WordModel> getDistractors(WordModel word, {int count = 3}) {
    final pool = allWords
        .where((w) => w.category == word.category && w.word != word.word)
        .toList()
      ..shuffle();
    return pool.take(count).toList();
  }

  /// Returns [CategoryModel] by its [id], or null if not found.
  CategoryModel? findById(String id) {
    try {
      return categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Returns [CategoryModel] by display [name], or null if not found.
  CategoryModel? findByName(String name) {
    try {
      return categories.firstWhere((c) => c.name == name);
    } catch (_) {
      return null;
    }
  }
}
