enum Difficulty {
  easy,
  medium,
  hard,
  expert;

  String get label {
    switch (this) {
      case Difficulty.easy:
        return 'Facile';
      case Difficulty.medium:
        return 'Moyen';
      case Difficulty.hard:
        return 'Difficile';
      case Difficulty.expert:
        return 'Expert';
    }
  }

  int get clues {
    switch (this) {
      case Difficulty.easy:
        return 36;
      case Difficulty.medium:
        return 30;
      case Difficulty.hard:
        return 24;
      case Difficulty.expert:
        return 22;
    }
  }

  String get subtitle {
    switch (this) {
      case Difficulty.easy:
        return '36 indices';
      case Difficulty.medium:
        return '30 indices';
      case Difficulty.hard:
        return '24 indices';
      case Difficulty.expert:
        return '22 indices';
    }
  }
}
