import 'dart:math';

class GameLogic {
  var pcGuess = <int>[0, 0, 0, 0];
  final dispchex = <List<bool>>[];
  var fromlistnum = <List<int>>[];
  var hits = 0;
  var total = 0;
  var gameOver = false;
  var won = false;
  var message = '';
  var guessCount = 0;
  final guessHits = <int>[];
  final guessTotals = <int>[];

  static const maxDigits = 4;
  static const maxGuesses = 8;

  void start() {
  guessHits.clear();
guessTotals.clear();

    pcGuess = <int>[0, 0, 0, 0];
    dispchex.clear();
    fromlistnum.clear();
    gameOver = false;
    won = false;
    message = '';
    guessCount = 0;

    _generatePcGuess();
    message = 'Enter your guess (max $maxDigits digits):';
  }

  void _generatePcGuess() {
    do {
      pcGuess[0] = Random().nextInt(10);
    } while (pcGuess[0] == 0);

    do {
      pcGuess[1] = Random().nextInt(10);
    } while (pcGuess[1] == pcGuess[0]);

    do {
      pcGuess[2] = Random().nextInt(10);
    } while (pcGuess[2] == pcGuess[1] || pcGuess[2] == pcGuess[0]);

    do {
      pcGuess[3] = Random().nextInt(10);
    } while (
        pcGuess[3] == pcGuess[1] ||
        pcGuess[3] == pcGuess[0] ||
        pcGuess[3] == pcGuess[2]);
  }

  String processInput(String raw) {
  
    if (gameOver) return 'Game over. Tap "New Game" to play again.';

    if (raw.isEmpty ||
        raw[0] == '0' ||
        raw[0] == '-' ||
        raw.length != maxDigits ||
        raw.contains(',') ||
        raw[0] == raw[1] ||
        raw[0] == raw[2] ||
        raw[0] == raw[3] ||
        raw[1] == raw[2] ||
        raw[1] == raw[3] ||
        raw[2] == raw[3] ||
        int.tryParse(raw) == null) {
      return 'Retry. Only four digits, first digit can\'t be zero, and no duplicate digits.';
    }

    var listnum = raw.split('').map(int.tryParse).whereType<int>().toList();
    hits = 0;
    total = 0;
    final dispchexrow = <bool>[];

    for (var k = 0; k < 4; k++) {
      if (listnum[k] == pcGuess[k]) {
        hits++;
        dispchexrow.add(true);
      } else {
        dispchexrow.add(false);
      }
      if (pcGuess.contains(listnum[k])) {
        total++;
      }
    }
guessHits.add(hits);
guessTotals.add(total);
    dispchex.add(dispchexrow);
    fromlistnum.add(listnum);
    guessCount++;

    if (hits == maxDigits && total == maxDigits) {
      gameOver = true;
      won = true;
       message = 'The number was ${pcGuess.join('')}';
    return message;
    }

    if (guessCount >= maxGuesses) {
      gameOver = true;
      won = false;
      message =  'Sorry, you did not guess the correct digits: ${pcGuess.join(' ')}';
      return message;
    }

    return 'Hits: $hits  |  Total: $total  (Guess ${guessCount} of $maxGuesses)';
  }
}   
