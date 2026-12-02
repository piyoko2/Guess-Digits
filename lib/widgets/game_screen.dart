import 'package:flutter/material.dart';
import '../logic.dart';
import '../theme.dart';
import 'splash_screen.dart';   

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final GameLogic game = GameLogic();
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  final _eliminated = <int>{};
  final _checkboxState = List.generate(10, (_) => List.filled(4, true));  
  final _notepad = List.generate(12, (_) => List.generate(4, (_) => <int>[]));
int? _selectedCell; // row * 4 + col   
final _posCandidates = List.generate(4, (_) => <int>[]);
final _posStruck = List.generate(4, (_) => List.filled(10, false));
final _posManualRows = List.generate(11, (_) => <int>[-1, -1, -1, -1]);   
int? _posSelectedCell;  
final _generated = <int>[];
final _generatedStruck = <bool>[];
bool _showSplash = true;       
   

  @override
  void initState() {
    super.initState();
    game.start();
    _checkboxState[0][0] = false; 
  }

 void _submitGuess() {
  final value = _controller.text.trim();
  if (value.isEmpty) return;

  _controller.clear();
  final result = game.processInput(value);
  setState(() {});
  _focusNode.requestFocus();

  if (game.gameOver) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.background,
        title: Text(
          game.won ? 'You Win!' : 'Game Over',
          style: AppTheme.title,
        ),
        content: Text(game.message, style: AppTheme.body),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              _newGame();
            },
            child: const Text('New Game'),
          ),
        ],
      ),
    );
  }
}   
  bool _hasSameDigitsAsGuess(int num) {
  final digits = num.toString().padLeft(4, '0').split('').map(int.parse).toList()..sort();
  for (var g = 0; g < game.fromlistnum.length; g++) {
    final guessDigits = [...game.fromlistnum[g]]..sort();
    if (digits.join() == guessDigits.join()) return true;
  }
  return false;
}

List<int>? _confirmedDigits() {
  // Returns the 4 confirmed digits if any guess had total=4 and hits=0
  for (var g = 0; g < game.fromlistnum.length; g++) {
    if (game.guessTotals[g] == 4 && game.guessHits[g] == 0) {
      return [...game.fromlistnum[g]]..sort();
    }
  }
  return null;
}

bool _isPermutationOfConfirmed(int num) {
  final confirmed = _confirmedDigits();
  if (confirmed == null) return false;
  final digits = num.toString().padLeft(4, '0').split('').map(int.parse).toList()..sort();
  return digits.join() == confirmed.join();
}   
void _togglePosCandidate(int digit) {
  if (_posSelectedCell == null || _posSelectedCell! < 0 || _posSelectedCell! > 3) return;
  final pos = _posSelectedCell!;
  setState(() {
    if (_posCandidates[pos].contains(digit)) {
      _posCandidates[pos].remove(digit);
    } else {
      _posCandidates[pos].add(digit);
    }
  });
}

void _togglePosStruck(int pos, int digit) {
  setState(() {
    _posStruck[pos][digit] = !_posStruck[pos][digit];
  });
}
void _generateCombinations() {
  setState(() {
    _generated.clear();
    _generatedStruck.clear();

    // Build pools from notepad row 0 and row 1
    final pools = <List<int>>[
      for (var pos = 0; pos < 4; pos++)
        _notepad[0][pos].toSet().union(_notepad[1][pos].toSet()).toList()
    ];

    // If any pool is empty, bail
    if (pools.any((p) => p.isEmpty)) return;

    // Cartesian product
    void _recurse(int pos, List<int> current) {
      if (pos == 4) {
        _generated.add(current[0] * 1000 + current[1] * 100 + current[2] * 10 + current[3]);
        _generatedStruck.add(false);
        return;
      }
      for (var d in pools[pos]) {
        current[pos] = d;
        _recurse(pos + 1, current);
      }
    }

    _recurse(0, <int>[0, 0, 0, 0]);
  });
}

void _toggleGeneratedStruck(int index) {
  setState(() {
    _generatedStruck[index] = !_generatedStruck[index];
  });
}
 bool _isAlreadyGuessed(int num) {
  final str = num.toString().padLeft(4, '0');
  for (var g = 0; g < game.fromlistnum.length; g++) {
    if (game.fromlistnum[g].join('') == str) return true;
  }
  return false;
} 
    void _fillFromCheckboxes() {
  setState(() {
    for (var pos = 0; pos < 4; pos++) {
      _posCandidates[pos].clear();
      for (var d = 0; d <= 9; d++) {
        if (_checkboxState[d][pos] && !_eliminated.contains(d))  {
          _posCandidates[pos].add(d);
        }
      }
    }
  });
}   
void _setManualDigit(int digit) {
  if (_posSelectedCell == null || _posSelectedCell! < 100) return;
  final encoded = _posSelectedCell! - 100;
  final row = encoded ~/ 4;
  final col = encoded % 4;
  setState(() {
    while (_posManualRows.length <= row) {
      _posManualRows.add(<int>[-1, -1, -1, -1]);
    }
    if (_posManualRows[row][col] == digit) {
      _posManualRows[row][col] = -1;
    } else {
      _posManualRows[row][col] = digit;
    }
  });
}

bool _isPosDigitSelected(int d) {
  if (_posSelectedCell == null) return false;
  if (_posSelectedCell! >= 0 && _posSelectedCell! <= 3) {
    return _posCandidates[_posSelectedCell!].contains(d);
  }
  if (_posSelectedCell! >= 100) {
    final encoded = _posSelectedCell! - 100;
    final row = encoded ~/ 4;
    final col = encoded % 4;
    if (row < _posManualRows.length) {
      return _posManualRows[row][col] == d;
    }
  }
  return false;
}

Widget _buildPosTracker() {
  return Container(
    width: 240,
    decoration: BoxDecoration(
      color: const Color(0xFFFFF9F0),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: const Color(0xFFD4C9A8), width: 1),
    ),
    child: Column(
      children: [
        // Frozen top row
        _buildPosTopRow(),
        Container(height: 1, color: const Color(0xFFB8D4E8)),
        // Scrollable manual rows
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                for (var row = 0; row < _posManualRows.length; row++) ...[
                  Container(height: 1, color: const Color(0xFFB8D4E8)),
                  Row(
                    children: [
                      for (var col = 0; col < 4; col++) ...[
                        if (col > 0)
                          Container(width: 1, height: 40, color: const Color(0xFFF0E0B8)),
                        Expanded(
                          child: _buildPosManualCell(row, col),
                        ),
                      ],
                      Container(width: 1, height: 40, color: const Color(0xFFF0E0B8)),
                    ],
                  ),
                ],
                Container(height: 1, color: const Color(0xFFB8D4E8)),
              ],
            ),
          ),
        ),
        // Digit strip
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: const BoxDecoration(
            color: Color(0xFFF5F0E5),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(7)),
          ),
          child: _buildPosDigitStrip(),
        ),
      ],
    ),
  );
}

Widget _buildPosTopRow() {
  return Row(
    children: [
      for (var pos = 0; pos < 4; pos++) ...[
        if (pos > 0)
          Container(width: 1, height: 48, color: const Color(0xFFF0E0B8)),
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _posSelectedCell = pos),
            child: Container(
              height: 48,
              color: _posSelectedCell == pos
                  ? const Color(0x1A6200EE)
                  : Colors.transparent,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Wrap(
                  spacing: 2,
                  runSpacing: 2,
                  children: [
                    for (var d = 0; d <= 9; d++)
                      if (_posCandidates[pos].contains(d))
                        GestureDetector(
                          onTap: () => _togglePosStruck(pos, d),
                          child: Text(
                            '$d',
                            style: TextStyle(
                              fontSize: 16,
                              color: !_checkboxState[d][pos]
                                  ? const Color(0xFFFF5252)
                                  : const Color(0xFF333333),
                              decoration: _posStruck[pos][d]
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
      Container(width: 1, height: 48, color: const Color(0xFFF0E0B8)),
    ],
  );
}

Widget _buildPosManualCell(int row, int col) {
  final digit = _posManualRows[row][col];
  final isSelected = _posSelectedCell == 100 + row * 4 + col;

  return GestureDetector(
    onTap: () => setState(() => _posSelectedCell = 100 + row * 4 + col),
    child: Container(
      height: 48,
      color: isSelected
          ? const Color(0x1A6200EE)
          : Colors.transparent,
      child: Center(
        child: digit == -1
            ? const SizedBox.shrink()
            : Text(
                '$digit',
                style: const TextStyle(fontSize: 28, color: Color(0xFF333333)),
              ),
      ),
    ),
  );
}

Widget _buildPosDigitStrip() {
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var d = 0; d <= 4; d++)
            _buildPosStripButton(d),
        ],
      ),
      const SizedBox(height: 4),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var d = 5; d <= 9; d++)
            _buildPosStripButton(d),
        ],
      ),
    ],
  );
}

Widget _buildPosStripButton(int d) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2),
    child: GestureDetector(
      onTap: () {
        if (_posSelectedCell != null && _posSelectedCell! >= 0 && _posSelectedCell! <= 3) {
          _togglePosCandidate(d);
        } else {
          _setManualDigit(d);
        }
      },
      child: Container(
        width: 16,
        height: 20,
        decoration: BoxDecoration(
          color: _isPosDigitSelected(d)
              ? const Color(0xFF6200EE)
              : const Color(0xFFE8E8E8),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Center(
          child: Text(
            '$d',
            style: TextStyle(
              fontSize: 12,
              color: _isPosDigitSelected(d)
                  ? Colors.white
                  : const Color(0xFF333333),
            ),
          ),
        ),
      ),
    ),
  );
}   
  void _newGame() {
    _controller.clear();
    setState(() {
      game.start();
      _eliminated.clear();
    _generated.clear();
_generatedStruck.clear(); 
    
      for (var d = 0; d < 10; d++) {
        for (var p = 0; p < 4; p++) {
          _checkboxState[d][p] = true;
        }
      }
     _checkboxState[0][0] = false; 
      _selectedCell = null;
      for (var r = 0; r < 12; r++) {
      for (var c = 0; c < 4; c++) {
        _notepad[r][c].clear();
      }
    }
    for (var p = 0; p < 4; p++) {
  _posCandidates[p].clear();
  for (var d = 0; d < 10; d++) {
    _posStruck[p][d] = false;
  }
}
for (var i = 0; i < _posManualRows.length; i++) {
  _posManualRows[i] = <int>[-1, -1, -1, -1];
}   

_posSelectedCell = null;   
    });
  }

  void _toggleDigit(int d) {
    setState(() {
      if (_eliminated.contains(d)) {
        _eliminated.remove(d);
      } else {
        _eliminated.add(d);
      }
      
    });
  }
  void _toggleNotepadDigit(int digit) {
  
  if (_selectedCell == null) return;
  setState(() {
    final row = _selectedCell! ~/ 4;
    final col = _selectedCell! % 4;
    final cell = _notepad[row][col];
// Don't let a lone -1 stick around
if (cell.length == 1 && cell[0] == -1 && digit != -1) {
  cell.clear();
}   
    if (cell.contains(digit)) {
      cell.remove(digit);
    } else if (cell.length < 2) {
      cell.add(digit);
    }
  });
}

void _clearNotepadCell(int row, int col) {
  setState(() {
    _notepad[row][col].clear();
  });
}

Widget _buildNotepadCell(int row, int col) {
  final cell = _notepad[row][col];
  final isSelected = _selectedCell == row * 4 + col;

  return GestureDetector(
    onTap: () => setState(() => _selectedCell = row * 4 + col),
    child: Stack(
      children: [
        // Highlight selected cell
        Container(
          color: isSelected ? const Color(0x1A6200EE) : Colors.transparent,
        ),
        // Digit display
        Center(
          child: _buildCellContent(cell),
        ),
        // Clear button (only if cell has content)
        if (cell.isNotEmpty)
          Positioned(
            top: 2,
            right: 2,
            child: GestureDetector(
              onTap: () => _clearNotepadCell(row, col),
              child: const Icon(Icons.close, size: 14, color: Color(0xFF999999)),
            ),
          ),
      ],
    ),
  );
}

Widget _buildCellContent(List<int> cell) {
  if (cell.isEmpty) return const SizedBox.shrink();

  if (cell.length == 1) {
    return Text(
      '${cell[0]}',
      style: const TextStyle(fontSize: 32, color: Color(0xFF333333)),
    );
  }

  // 2 digits: fraction stack
  final hasBottom = cell[1] != -1;
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text('${cell[0]}', style: const TextStyle(fontSize: 14, color: Color(0xFF333333))),
      Container(height: 1, width: 16, color: const Color(0xFF333333)),
    if (hasBottom)   
      Text('${cell[1]}', style: const TextStyle(fontSize: 14, color: Color(0xFF333333))),
    ],
  );
}
 Widget _buildGeneratedList() {
  if (_generated.isEmpty) return const SizedBox.shrink();

  final confirmed = _confirmedDigits();

  return Container(
    width: 80,
    child: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < _generated.length; i++)
            GestureDetector(
              onTap: () => _toggleGeneratedStruck(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Text(
                      '${_generated[i]}'.padLeft(4,'0'),
                      style: TextStyle(
                        fontSize: 16,
                        color: _getColorForGenerated(i, confirmed),
                      ),
                    ),
                    if (_shouldStrike(i, confirmed))
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 8,
                        child: Container(height: 3, color: const Color(0xFFFFFFFF)),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

Color _getColorForGenerated(int i, List<int>? confirmed) {
  // Already guessed exactly → red
  if (_isAlreadyGuessed(_generated[i])) return const Color(0xFFFF5252);

  // Confirmed digits exist: highlight valid permutations in green
  if (confirmed != null && _isPermutationOfConfirmed(_generated[i])) {
    return const Color(0xFF4CAF50);
  }

  // Same digits as a guess (but not all 4 confirmed) → yellow
  if (_hasSameDigitsAsGuess(_generated[i])) return const Color(0xFFFFC107);

  return const Color(0xFFFFFFFF);
}

bool _shouldStrike(int i, List<int>? confirmed) {
  // Manual strike always wins
  if (_generatedStruck[i]) return true;

  // If confirmed digits exist, auto-strike everything that ISN'T a permutation
  if (confirmed != null && !_isPermutationOfConfirmed(_generated[i])) {
    return true;
  }

  return false;
}   
Widget _buildDigitStrip() {
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      // Row 1: 1-4
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var d = 0; d <= 4; d++)
            _buildStripButton(d),
        ],
      ),
      const SizedBox(height: 4),
      // Row 2: 5-9 + blank
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var d = 5; d <= 9; d++)
            _buildStripButton(d),
          _buildStripButton(-1),  // ← blank button
        ],
      ),
    ],
  );
}

Widget _buildStripButton(int d) {
  final isBlank = d == -1;
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2),
    child: GestureDetector(
      onTap: () => _toggleNotepadDigit(d),
      child: Container(
        width: 16,
        height: 20,
        decoration: BoxDecoration(
          color: _isDigitInSelectedCell(d)
              ? const Color(0xFF6200EE)
              : const Color(0xFFE8E8E8),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Center(
          child: Text(
            isBlank ? '·' : '$d',
            style: TextStyle(
              fontSize: 12,
              color: _isDigitInSelectedCell(d)
                  ? Colors.white
                  : const Color(0xFF333333),
            ),
          ),
        ),
      ),
    ),
  );
}   

bool _isDigitInSelectedCell(int d) {
  if (_selectedCell == null) return false;
  final row = _selectedCell! ~/ 4;
  final col = _selectedCell! % 4;
  return _notepad[row][col].contains(d);
}

Widget _buildNotepad() {
  return Container(
    width: 200,
    decoration: BoxDecoration(
      color: const Color(0xFFFFF9F0),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: const Color(0xFFD4C9A8), width: 1),
    ),
    child: Column(
      children: [
        // Grid of cells
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                for (var row = 0; row < 12; row++) ...[
                  // Blue horizontal line
                  Container(height: 1, color: const Color(0xFFB8D4E8)),
                  Row(
                    children: [
                      for (var col = 0; col < 4; col++) ...[
                        // Yellow vertical line
                        if (col > 0)
                          Container(width: 1, height: 40, color: const Color(0xFFF0E0B8)),
                        SizedBox(
                            width: 48,
                            height: 48,
                            child: _buildNotepadCell(row, col),
                          ),
                        //),
                      ],
                      // Trailing vertical line
                      Container(width: 1, height: 40, color: const Color(0xFFF0E0B8)),
                    ],
                  ),
                ],
                // Final blue line
                Container(height: 1, color: const Color(0xFFB8D4E8)),
              ],
            ),
          ),
        ),
        // Digit strip
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: const BoxDecoration(
            color: Color(0xFFF5F0E5),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(7)),
          ),
          child: _buildDigitStrip(),
        ),
      ],
    ),
  );
}   
 // Replace _toggleRow with:
void _toggleRow(int d) {
  _toggleDigit(d);  // grays out the row, preserves checkbox state
}   

bool _rowAllChecked(int d) => _checkboxState[d].every((v) => v);

bool _rowAnyChecked(int d) => _checkboxState[d].any((v) => v);



  void _toggleCheckbox(int digit, int pos) {
    setState(() {
      _checkboxState[digit][pos] = !_checkboxState[digit][pos];
    });
  }

 Widget _buildHitGrid() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var d = 0; d <= 9; d++)
        Row(
          children: [
            // Master checkbox — toggles all 4 in the row
            GestureDetector(
              onTap: () => _toggleRow(d),
              child: SizedBox(
                width: 24,
                height: 24,
                child: Icon(
                  _rowAllChecked(d)
                      ? Icons.check_box
                      : (_rowAnyChecked(d)
                          ? Icons.indeterminate_check_box
                          : Icons.check_box_outline_blank),
                  size: 18,
                  color: _eliminated.contains(d)
                      ? AppTheme.textSecondary
                      : AppTheme.tileTrue,
                ),
              ),
            ),
            // Digit label
            SizedBox(
              width: 24,
              child: Text(
                '$d',
                style: AppTheme.small.copyWith(
                  color: _eliminated.contains(d)
                      ? AppTheme.textSecondary
                      : AppTheme.textPrimary,
                ),
              ),
            ),
            // 4 individual checkboxes
            for (var pos = 0; pos < 4; pos++)
              GestureDetector(
                onTap: () => _toggleCheckbox(d, pos),
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: Icon(
                    _checkboxState[d][pos]
                        ? Icons.check_box
                        : Icons.check_box_outline_blank,
                    size: 18,
                    color: _eliminated.contains(d)
                        ? AppTheme.textSecondary
                        : AppTheme.tileTrue,
                  ),
                ),
              ),
          ],
        ),
    ],
  );
}   

Widget _buildStrategyPanel() {
  final guesses = game.fromlistnum;

  if (guesses.isEmpty) return const SizedBox.shrink();

  final numRows = (guesses.length + 2) ~/ 3;

  return Column(
    children: List.generate(numRows, (row) {
      final children = <Widget>[];
      for (var i = 0; i < 3; i++) {
        final idx = row * 3 + i;
        if (idx < guesses.length) {
          if (i > 0) children.add(const SizedBox(width: 32));
          children.add(_buildBraceGroup(idx));
        }
      }
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: children,
      );
    }),
  );
}   

Widget _buildBraceGroup(int g) {
  final guess = game.fromlistnum[g];
  return IntrinsicWidth(
    child: Column(
      children: [
        Text(
          '${g < game.guessTotals.length ? game.guessTotals[g] : 0}',
          style: AppTheme.small,
        ),
        Container(
          height: 8,
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: AppTheme.textPrimary, width: 2),
              left: BorderSide(color: AppTheme.textPrimary, width: 2),
              right: BorderSide(color: AppTheme.textPrimary, width: 2),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var d = 0; d < 4; d++)
              GestureDetector(
                onTap: () => _toggleDigit(guess[d]),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    '${guess[d]}',
                    style: AppTheme.body.copyWith(
                      color: _eliminated.contains(guess[d])
                          ? AppTheme.textSecondary
                          : AppTheme.textPrimary,
                      decoration: _eliminated.contains(guess[d])
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
  );
}   
  Widget _buildGuessList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              SizedBox(width: 60, child: Text('Guess', style: AppTheme.small)),
              SizedBox(width: 30, child: Text('H', style: AppTheme.small)),
              SizedBox(width: 30, child: Text('M', style: AppTheme.small)),
            ],
          ),
        ),
        for (var g = 0; g < game.fromlistnum.length; g++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                SizedBox(
                  width: 60,
                  child: Text(
                    game.fromlistnum[g].join(''),
                    style: game.guessHits[g] == 0
                        ? AppTheme.body.copyWith(color: AppTheme.tileFalse)
                        : AppTheme.body,
                  ),
                ),
                SizedBox(
                  width: 30,
                  child: Text('${game.guessHits[g]}', style: AppTheme.body),
                ),
                SizedBox(
  width: 30,
  child: Text('${game.guessTotals[g] - game.guessHits[g]}', style: AppTheme.body),
),
                
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
   if (_showSplash) {
    return SplashScreen(
      onStart: () => setState(() => _showSplash = false),
    );
  }
    return Scaffold(
      backgroundColor: AppTheme.background,
appBar: AppBar(
  backgroundColor: AppTheme.background,
  title: Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(game.message, style: const TextStyle(fontSize: 14, color: Color(0xFFFFFFFF))),
      const SizedBox(width: 16),
      SizedBox(
        width: 100,
        child: TextField(
          controller: _controller,
          focusNode: _focusNode,
          
          keyboardType: TextInputType.number,
          maxLength: 4,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFFFFFFFF)),
          cursorColor: Color(0xFFFFFFFF),
          decoration: const InputDecoration(
            counterText: '',
            isDense: true,
            hintText: '0000',
            hintStyle: TextStyle(color: Color(0xFF808080)),
            border: OutlineInputBorder(
              borderSide: BorderSide(color: Color(0xFFFFFFFF)),
            ),
          ),
          onSubmitted: (_) => _submitGuess(),
        ),
      ),
    ],
  ),
),   

body: Padding(
  padding: const EdgeInsets.all(16),
  child: Column(
    children: [
      SizedBox(
        height: 250,
        child: Row(
          children: [
            _buildHitGrid(),
            const SizedBox(width: 16),
            Expanded(
              child: Center(
                child: _buildStrategyPanel(),
              ),
            ),
            const SizedBox(width: 16),
            _buildGuessList(),
          ],
        ),
      ),
      const SizedBox(height: 16),
  Expanded(
  child: Stack(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
        FilledButton(
      onPressed: _fillFromCheckboxes,
      child: const Text('Fill'),
    ),
    const SizedBox(width: 8),
    _buildPosTracker(),
    const SizedBox(width: 16),
    _buildNotepad(),
    const SizedBox(width: 8),
    FilledButton(
      onPressed: _generateCombinations,
      child: const Text('Generate'),
    ),
    const SizedBox(width: 8),
    _buildGeneratedList(),
  ],
),
         
 
      
      Positioned(
        bottom: 0,
        right: 0,
        child: FilledButton(
          onPressed: _newGame,
          child: const Text('New Game'),
        ),
      ),
    ],
  ),
),    
    ],
  ),
),      
      
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }
}   
