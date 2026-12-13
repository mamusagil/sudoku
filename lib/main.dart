import 'package:flutter/material.dart';

void main() {
  runApp(const SudokuApp());
}

class SudokuApp extends StatelessWidget {
  const SudokuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sudoku',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F6FA),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5267E8),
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

  final List<List<int>> board = [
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 20),
              _buildHeader(),
              const SizedBox(height: 24),
              _buildDifficulty(),
              const SizedBox(height: 24),
              _buildGameInfo(),
              const SizedBox(height: 20),
              _buildSudokuBoard(),
              const SizedBox(height: 24),
              _buildNumberPad(),
              const Spacer(),
              _buildNewGameButton(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SUDOKU',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
                color: Color(0xFF252B45),
              ),
            ),
            Text(
              'Mind training starts here',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.settings_outlined,
            color: Color(0xFF5267E8),
          ),
        ),
      ],
    );
  }

  Widget _buildDifficulty() {
    final levels = ['Kolay', 'Orta', 'Zor'];

    return Row(
      children: levels.map((level) {
        final isSelected = difficulty == level;

        return Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() => difficulty = level);
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF5267E8)
                    : Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                level,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : Colors.black54,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildGameInfo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _infoItem(Icons.timer_outlined, 'SÜRE', '00:00'),
        _infoItem(Icons.favorite_border, 'HATA', '0 / 3'),
        _infoItem(Icons.lightbulb_outline, 'İPUCU', '3'),
      ],
    );
  }

  Widget _infoItem(IconData icon, String title, String value) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF5267E8), size: 22),
        const SizedBox(height: 5),
        Text(title, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF252B45),
          ),
        ),
      ],
    );
  }

  Widget _buildSudokuBoard() {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF252B45), width: 2),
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
            final isSelected = selectedCell == index;

            return GestureDetector(
              onTap: () => setState(() => selectedCell = index),
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFDCE2FF)
                      : Colors.white,
                  border: Border(
                    right: BorderSide(
                      color: col == 2 || col == 5
                          ? const Color(0xFF252B45)
                          : Colors.grey.shade300,
                      width: col == 2 || col == 5 ? 1.5 : 0.5,
                    ),
                    bottom: BorderSide(
                      color: row == 2 || row == 5
                          ? const Color(0xFF252B45)
                          : Colors.grey.shade300,
                      width: row == 2 || row == 5 ? 1.5 : 0.5,
                    ),
                  ),
                ),
                child: Center(
                  child: Text(
                    value == 0 ? '' : '$value',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: value == 0
                          ? const Color(0xFF5267E8)
                          : const Color(0xFF252B45),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildNumberPad() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(9, (index) {
        final number = index + 1;

        return Expanded(
          child: GestureDetector(
            onTap: () {
              final row = selectedCell ~/ 9;
              final col = selectedCell % 9;

              setState(() {
                board[row][col] = number;
              });
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '$number',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5267E8),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildNewGameButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: () {
          setState(() {
            selectedCell = 4;
          });
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF5267E8),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: const Text(
          'Yeni Oyun',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}