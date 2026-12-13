import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/sudoku_home_cubit.dart';
import '../cubit/sudoku_home_state.dart';

class SudokuHomePage extends StatelessWidget {
  const SudokuHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SudokuHomeCubit>(),
      child: const _SudokuHomeView(),
    );
  }
}

class _SudokuHomeView extends StatelessWidget {
  const _SudokuHomeView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _Header(l10n: l10n),
                        const SizedBox(height: 24),
                        _DifficultySelector(l10n: l10n),
                        const SizedBox(height: 24),
                        _GameInfo(l10n: l10n),
                        const SizedBox(height: 20),
                        const _SudokuBoard(),
                        const SizedBox(height: 24),
                        const _NumberPad(),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: _NewGameButton(label: l10n.newGame),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.headerTitle,
                style: Theme.of(context).textTheme.headlineMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                l10n.tagline,
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.settings_outlined, color: AppColors.primary),
        ),
      ],
    );
  }
}

class _DifficultySelector extends StatelessWidget {
  const _DifficultySelector({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final levels = <(SudokuDifficulty, String)>[
      (SudokuDifficulty.easy, l10n.difficultyEasy),
      (SudokuDifficulty.medium, l10n.difficultyMedium),
      (SudokuDifficulty.hard, l10n.difficultyHard),
    ];

    return BlocBuilder<SudokuHomeCubit, SudokuHomeState>(
      buildWhen: (previous, current) =>
          previous.difficulty != current.difficulty,
      builder: (context, state) {
        return Row(
          children: levels.map((level) {
            final isSelected = state.difficulty == level.$1;

            return Expanded(
              child: GestureDetector(
                onTap: () =>
                    context.read<SudokuHomeCubit>().setDifficulty(level.$1),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    level.$2,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
      },
    );
  }
}

class _GameInfo extends StatelessWidget {
  const _GameInfo({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _InfoItem(
          icon: Icons.timer_outlined,
          title: l10n.statTime,
          value: '00:00',
        ),
        _InfoItem(
          icon: Icons.favorite_border,
          title: l10n.statMistakes,
          value: '0 / 3',
        ),
        _InfoItem(
          icon: Icons.lightbulb_outline,
          title: l10n.statHints,
          value: '3',
        ),
      ],
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 22),
        const SizedBox(height: 5),
        Text(title, style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 3),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}

class _SudokuBoard extends StatelessWidget {
  const _SudokuBoard();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SudokuHomeCubit, SudokuHomeState>(
      builder: (context, state) {
        return AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.onSurfaceDark, width: 2),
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
                final value = state.board[row][col];
                final isSelected = state.selectedCell == index;

                return GestureDetector(
                  onTap: () =>
                      context.read<SudokuHomeCubit>().selectCell(index),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.cellSelected : Colors.white,
                      border: Border(
                        right: BorderSide(
                          color: col == 2 || col == 5
                              ? AppColors.onSurfaceDark
                              : Colors.grey.shade300,
                          width: col == 2 || col == 5 ? 1.5 : 0.5,
                        ),
                        bottom: BorderSide(
                          color: row == 2 || row == 5
                              ? AppColors.onSurfaceDark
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
                              ? AppColors.primary
                              : AppColors.onSurfaceDark,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _NumberPad extends StatelessWidget {
  const _NumberPad();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(9, (index) {
        final number = index + 1;

        return Expanded(
          child: GestureDetector(
            onTap: () => context.read<SudokuHomeCubit>().placeNumber(number),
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
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _NewGameButton extends StatelessWidget {
  const _NewGameButton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: () => context.read<SudokuHomeCubit>().resetSelection(),
        child: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
