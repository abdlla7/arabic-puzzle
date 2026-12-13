/// All supported mini-game modes.
enum GameType {
  /// Tap scrambled letter tiles to assemble the full word.
  wordAssembly,

  /// One letter is hidden — fill in the blank.
  missingLetter,

  /// Hear the word via TTS, then pick the matching emoji from 4 options.
  soundToPicture,
}

extension GameTypeX on GameType {
  String get displayName => switch (this) {
        GameType.wordAssembly   => 'ترتيب الحروف',
        GameType.missingLetter  => 'الحرف الناقص',
        GameType.soundToPicture => 'صوت وصورة',
      };

  String get icon => switch (this) {
        GameType.wordAssembly   => '🔤',
        GameType.missingLetter  => '❓',
        GameType.soundToPicture => '🔊',
      };
}
