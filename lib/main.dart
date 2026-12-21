import 'package:material_ui/material_ui.dart';

import 'theme/sudoku_board_colors.dart';
import 'theme/sudoku_board_typography.dart';

void main() {
  runApp(const SudokuApp());
}

class SudokuApp extends StatelessWidget {
  const SudokuApp({super.key});

  @override
  Widget build(BuildContext context) {
    final light = SudokuBoardColors.light();
    final dark = SudokuBoardColors.dark();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sudoku',
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: light.scaffoldBackground,
        colorScheme: ColorScheme.fromSeed(
          seedColor: light.primaryButtonFill,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: dark.scaffoldBackground,
        colorScheme: ColorScheme.fromSeed(
          seedColor: dark.primaryButtonFill,
          brightness: Brightness.dark,
        ),
      ),
      home: const SudokuHomePage(),
    );
  }
}

class SudokuHomePage extends StatefulWidget {
  const SudokuHomePage({super.key});

  @override
  State<SudokuHomePage> createState() => _SudokuHomePageState();
}

class _SudokuHomePageState extends State<SudokuHomePage> {
  int selectedCell = 4;
  String difficulty = 'Orta';

  static const List<List<int>> _initialPuzzle = [
    [5, 3, 0, 0, 7, 0, 0, 0, 0],
    [6, 0, 0, 1, 9, 5, 0, 0, 0],
    [0, 9, 8, 0, 0, 0, 0, 6, 0],
    [8, 0, 0, 0, 6, 0, 0, 0, 3],
    [4, 0, 0, 8, 0, 3, 0, 0, 1],
    [7, 0, 0, 0, 2, 0, 0, 0, 6],
    [0, 6, 0, 0, 0, 0, 2, 8, 0],
    [0, 0, 0, 4, 1, 9, 0, 0, 5],
    [0, 0, 0, 0, 8, 0, 0, 7, 9],
  ];

  late List<List<int>> board;

  @override
  void initState() {
    super.initState();
    board = _initialPuzzle.map((row) => List<int>.from(row)).toList();
  }

  bool _isGiven(int row, int col) => _initialPuzzle[row][col] != 0;

  @override
  Widget build(BuildContext context) {
    final colors = SudokuBoardColors.of(context);

    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const SizedBox(height: 12),
              _buildHeader(colors),
              const SizedBox(height: 20),
              _buildDifficulty(colors),
              const SizedBox(height: 20),
              _buildGameInfo(colors),
              const SizedBox(height: 16),
              _buildSudokuBoard(colors),
              const SizedBox(height: 16),
              _buildNumberPad(colors),
              const Spacer(),
              _buildNewGameButton(colors),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(SudokuBoardColors colors) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SUDOKU',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: colors.chromeTitle,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Mind training starts here',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: colors.chromeSubtitle,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: colors.settingsButtonFill,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.settings_outlined,
            color: colors.chromeIcon,
            size: 22,
          ),
        ),
      ],
    );
  }

  Widget _buildDifficulty(SudokuBoardColors colors) {
    final levels = ['Kolay', 'Orta', 'Zor'];

    return Row(
      children: levels.map((level) {
        final isSelected = difficulty == level;

        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => difficulty = level),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? colors.difficultyChipSelectedFill
                    : colors.difficultyChipFill,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                level,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  color: isSelected
                      ? colors.difficultyChipTextSelected
                      : colors.difficultyChipText,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildGameInfo(SudokuBoardColors colors) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _infoItem(Icons.timer_outlined, 'SÜRE', '00:00', colors),
        _infoItem(Icons.favorite_border, 'HATA', '0 / 3', colors),
        _infoItem(Icons.lightbulb_outline, 'İPUCU', '3', colors),
      ],
    );
  }

  Widget _infoItem(
    IconData icon,
    String title,
    String value,
    SudokuBoardColors colors,
  ) {
    return Column(
      children: [
        Icon(icon, color: colors.chromeIcon, size: 22),
        const SizedBox(height: 6),
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
            color: colors.chromeStatusLabel,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: colors.chromeStatusValue,
          ),
        ),
      ],
    );
  }

  Widget _buildSudokuBoard(SudokuBoardColors colors) {
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cellSize = constraints.maxWidth / 9;

          return Container(
            decoration: BoxDecoration(
              color: colors.boardBackground,
              border: Border.all(color: colors.boardBorder, width: 2),
            ),
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 9,
              ),
              itemCount: 81,
              itemBuilder: (context, index) {
                final row = index ~/ 9;
                final col = index % 9;
                final value = board[row][col];
                final isGiven = _isGiven(row, col);
                final digitColor = colors.digitColor(
                  row: row,
                  col: col,
                  value: value,
                  isGiven: isGiven,
                  selectedIndex: selectedCell,
                  isMistake: false,
                );

                return GestureDetector(
                  onTap: () => setState(() => selectedCell = index),
                  child: Container(
                    decoration: BoxDecoration(
                      color: colors.cellBackground(
                        row: row,
                        col: col,
                        selectedIndex: selectedCell,
                      ),
                      border: Border(
                        right: BorderSide(
                          color: col == 2 || col == 5
                              ? colors.gridLineThick
                              : colors.gridLineThin,
                          width: col == 2 || col == 5 ? 1.5 : 0.5,
                        ),
                        bottom: BorderSide(
                          color: row == 2 || row == 5
                              ? colors.gridLineThick
                              : colors.gridLineThin,
                          width: row == 2 || row == 5 ? 1.5 : 0.5,
                        ),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        value == 0 ? '' : '$value',
                        style: SudokuBoardTypography.boardDigitTextStyle(
                          context: context,
                          cellSize: cellSize,
                          color: digitColor,
                          sizeFactor: colors.digitSizeFactor,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildNumberPad(SudokuBoardColors colors) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final slotWidth = constraints.maxWidth / 9;

        return Container(
          height: 48,
          decoration: BoxDecoration(
            color: colors.numberPadBackground,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: List.generate(9, (index) {
              final number = index + 1;

              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    final row = selectedCell ~/ 9;
                    final col = selectedCell % 9;
                    if (_isGiven(row, col)) {
                      return;
                    }
                    setState(() => board[row][col] = number);
                  },
                  child: Center(
                    child: Text(
                      '$number',
                      style: SudokuBoardTypography.padDigitTextStyle(
                        context: context,
                        slotWidth: slotWidth,
                        color: colors.numberPadForeground,
                        sizeFactor: colors.padDigitSizeFactor,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }

  Widget _buildNewGameButton(SudokuBoardColors colors) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: () {
          setState(() {
            board = _initialPuzzle.map((row) => List<int>.from(row)).toList();
            selectedCell = 4;
          });
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primaryButtonFill,
          foregroundColor: colors.primaryButtonText,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          'Yeni Oyun',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}