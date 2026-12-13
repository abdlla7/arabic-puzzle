import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Metadata for a word category shown on the home screen.
class CategoryModel extends Equatable {
  final String id;
  final String name;
  final String emoji;
  final int unlockScore;
  final LinearGradient gradient;
  final Color accentColor;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.emoji,
    required this.unlockScore,
    required this.gradient,
    required this.accentColor,
  });

  bool isUnlocked(int playerScore) => playerScore >= unlockScore;

  @override
  List<Object?> get props => [id, unlockScore];
}
