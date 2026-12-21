import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../sudoku_engine/sudoku_game.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/sudoku_colors.dart';
import '../../../settings/presentation/settings_sheet.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/sudoku_home_cubit.dart';
import '../cubit/sudoku_home_state.dart';
import 'victory_trophy.dart';

class SudokuHomePage extends StatelessWidget {
  const SudokuHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SudokuHomeCubit>(),
      child: BlocSelector<SudokuHomeCubit, SudokuHomeState, SudokuHomeState?>(
        selector: (state) => state.gameStarted && state.isSolved ? state : null,
        builder: (context, victory) => _SudokuHomeView(victory: victory),
      ),
    );
  }
}

class _SudokuHomeView extends StatefulWidget {
  const _SudokuHomeView({required this.victory});

  final SudokuHomeState? victory;

  @override
  State<_SudokuHomeView> createState() => _SudokuHomeViewState();
}

class _SudokuHomeViewState extends State<_SudokuHomeView>
    with SingleTickerProviderStateMixin {
  // Both layers read the same clock in milliseconds, including across dropped
  // frames. Leaving the solved state cancels the entire sequence at once.
  static const _slideMs = 480.0;
  static const _totalMs = _VictorySweep.durationMs + _slideMs;
  late final _clock = AnimationController(
    vsync: this,
    upperBound: _totalMs,
    duration: Duration(milliseconds: _totalMs.toInt()),
  );

  @override
  void didUpdateWidget(_SudokuHomeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.victory != widget.victory) _syncVictory();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncVictory();
  }

  void _syncVictory() {
    if (widget.victory == null) {
      _clock.reset();
    } else if (MediaQuery.disableAnimationsOf(context)) {
      _clock.value = _totalMs;
    } else if (_clock.isDismissed) {
      _clock.forward();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            ExcludeFocus(
              excluding: widget.victory != null,
              child: IgnorePointer(
                ignoring: widget.victory != null,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const horizontalPadding = 12.0;
                    const verticalPadding = 28.0;
                    final contentWidth = (constraints.maxWidth - horizontalPadding)
                        .clamp(0.0, double.infinity);
                    final contentHeight = (constraints.maxHeight - verticalPadding)
                        .clamp(0.0, double.infinity);
                    if (contentWidth <= 0 || contentHeight <= 0) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(6, 16, 6, 12),
                      child: SizedBox(
                        height: contentHeight,
                        width: contentWidth,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.topCenter,
                          child: SizedBox(
                            width: contentWidth,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(height: 12),
                                _Header(l10n: l10n),
                                const SizedBox(height: 12),
                                _GameBody(clock: _clock),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            if (widget.victory case final victory?)
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _clock,
                  child: _VictoryOverlay(l10n: l10n, state: victory),
                  builder: (context, child) {
                    final elapsed = _clock.value - _VictorySweep.durationMs;
                    if (elapsed < 0) return const SizedBox.shrink();
                    final slide = Curves.easeOutCubic.transform(
                      elapsed / _slideMs,
                    );
                    return ClipRect(
                      child: FractionalTranslation(
                        translation: Offset(0, 1 - slide),
                        child: child,
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GameBody extends StatelessWidget {
  const _GameBody({required this.clock});

  final Animation<double> clock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<SudokuHomeCubit, SudokuHomeState>(
      buildWhen: (previous, current) =>
          previous.gameStarted != current.gameStarted,
      builder: (context, state) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Visibility(
              visible: state.gameStarted,
              maintainState: true,
              maintainAnimation: true,
              maintainSize: true,
              child: _GameInfo(l10n: l10n),
            ),
            const SizedBox(height: 2),
            _SudokuBoard(l10n: l10n, clock: clock),
            const SizedBox(height: 12),
            if (state.gameStarted) ...[
              _BoardToolbar(l10n: l10n),
              const SizedBox(height: 16),
              const _NumberPad(),
            ] else
              _GameStartPanel(l10n: l10n),
          ],
        );
      },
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
          child: Text(
            l10n.headerTitle,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              letterSpacing: -1.2,
              height: 0.95,
              color: AppColors.primary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        _DifficultyPicker(l10n: l10n),
        const SizedBox(width: 8),
        _HeaderIconButton(
          icon: Icons.settings_outlined,
          onTap: () => showSettingsSheet(context),
        ),
      ],
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    this.icon,
    this.label,
    this.onTap,
  });

  final IconData? icon;
  final String? label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final chipColor = SudokuColors.of(context).headerChip;

    return Material(
      color: chipColor,
      elevation: 0,
      shadowColor: AppColors.onSurfaceDark.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: icon != null ? 11 : 13,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: AppColors.onSurfaceDark.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: icon != null
              ? Icon(icon, color: AppColors.primary, size: 18)
              : Text(
                  label ?? '',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
        ),
      ),
    );
  }
}

String _difficultyLabel(AppLocalizations l10n, SudokuDifficulty difficulty) {
  return switch (difficulty) {
    SudokuDifficulty.beginner => l10n.difficultyBeginner,
    SudokuDifficulty.easy => l10n.difficultyEasy,
    SudokuDifficulty.medium => l10n.difficultyMedium,
    SudokuDifficulty.hard => l10n.difficultyHard,
    SudokuDifficulty.cetin => l10n.difficultyCetin,
  };
}

class _InGameMenuFilledButton extends StatelessWidget {
  const _InGameMenuFilledButton({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  static const BorderRadius _radius = BorderRadius.all(Radius.circular(14));

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: const RoundedRectangleBorder(borderRadius: _radius),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _InGameMenuOutlinedButton extends StatelessWidget {
  const _InGameMenuOutlinedButton({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  static const BorderRadius _radius = BorderRadius.all(Radius.circular(14));

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          shape: const RoundedRectangleBorder(borderRadius: _radius),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _InGameMenuOverlay extends StatelessWidget {
  const _InGameMenuOverlay({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SudokuHomeCubit>();
    final scrim = SudokuColors.of(context).overlayScrim;

    return Positioned.fill(
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              onTap: cubit.dismissInGameMenu,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: ColoredBox(color: scrim),
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _InGameMenuFilledButton(
                      label: l10n.resumeGame,
                      onPressed: cubit.continueFromInGameMenu,
                    ),
                    const SizedBox(height: 12),
                    _InGameMenuOutlinedButton(
                      label: l10n.gameMenuRestart,
                      onPressed: cubit.restartFromInGameMenu,
                    ),
                    const SizedBox(height: 12),
                    _InGameMenuOutlinedButton(
                      label: l10n.gameMenuExit,
                      onPressed: cubit.exitFromInGameMenu,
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
}

class _DifficultyPicker extends StatelessWidget {
  const _DifficultyPicker({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SudokuHomeCubit, SudokuHomeState>(
      buildWhen: (previous, current) =>
          previous.difficulty != current.difficulty ||
          previous.gameStarted != current.gameStarted,
      builder: (context, state) {
        if (!state.gameStarted) {
          return const SizedBox.shrink();
        }

        return _HeaderIconButton(
          label: _difficultyLabel(l10n, state.difficulty),
          onTap: () => context.read<SudokuHomeCubit>().openInGameMenu(),
        );
      },
    );
  }
}

class _PrimaryGameButton extends StatelessWidget {
  const _PrimaryGameButton({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 64),
      child: SizedBox(
        width: double.infinity,
        height: 44,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _GameStartPanel extends StatefulWidget {
  const _GameStartPanel({required this.l10n});

  final AppLocalizations l10n;

  @override
  State<_GameStartPanel> createState() => _GameStartPanelState();
}

class _GameStartPanelState extends State<_GameStartPanel> {
  FixedExtentScrollController? _wheelController;

  @override
  void dispose() {
    _wheelController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return BlocConsumer<SudokuHomeCubit, SudokuHomeState>(
      listenWhen: (previous, current) =>
          previous.difficulty != current.difficulty,
      listener: (context, state) {
        final index = SudokuDifficulty.values.indexOf(state.difficulty);
        if (_wheelController?.hasClients ?? false) {
          _wheelController!.animateToItem(
            index,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      },
      buildWhen: (previous, current) =>
          previous.difficulty != current.difficulty ||
          previous.gameStarted != current.gameStarted,
      builder: (context, state) {
        final selectedIndex = SudokuDifficulty.values.indexOf(state.difficulty);
        _wheelController ??=
            FixedExtentScrollController(initialItem: selectedIndex);

        final levels = SudokuDifficulty.values;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 118,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.center,
                    child: Container(
                      height: 36,
                      margin: const EdgeInsets.symmetric(horizontal: 56),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  ListWheelScrollView.useDelegate(
                    controller: _wheelController,
                    itemExtent: 36,
                    diameterRatio: 2.2,
                    perspective: 0.003,
                    clipBehavior: Clip.hardEdge,
                    physics: const FixedExtentScrollPhysics(),
                    onSelectedItemChanged: (itemIndex) {
                      if (itemIndex < 0 || itemIndex >= levels.length) {
                        return;
                      }
                      final level = levels[itemIndex];
                      if (level == state.difficulty) {
                        return;
                      }
                      context
                          .read<SudokuHomeCubit>()
                          .setPreviewDifficulty(level);
                    },
                    childDelegate: ListWheelChildBuilderDelegate(
                      childCount: levels.length,
                      builder: (context, itemIndex) {
                        final level = levels[itemIndex];
                        final selected = level == state.difficulty;
                        final isLight =
                            Theme.of(context).brightness == Brightness.light;
                        return Center(
                          child: Text(
                            _difficultyLabel(widget.l10n, level),
                            style: TextStyle(
                              fontSize: selected ? 20 : 16,
                              fontWeight: selected
                                  ? (isLight
                                      ? FontWeight.w900
                                      : FontWeight.w800)
                                  : (isLight
                                      ? FontWeight.w800
                                      : FontWeight.w700),
                              color: selected
                                  ? AppColors.primary
                                  : onSurface.withValues(
                                      alpha: isLight ? 0.75 : 0.45,
                                    ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _PrimaryGameButton(
              label: widget.l10n.startGame,
              onPressed: () =>
                  context.read<SudokuHomeCubit>().confirmStartGame(),
            ),
          ],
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
    return BlocBuilder<SudokuHomeCubit, SudokuHomeState>(
      buildWhen: (previous, current) =>
          previous.mistakes != current.mistakes ||
          previous.difficulty != current.difficulty ||
          previous.hintsRemaining != current.hintsRemaining ||
          previous.elapsedSeconds != current.elapsedSeconds ||
          previous.isPaused != current.isPaused ||
          previous.gameStarted != current.gameStarted ||
          previous.isSolved != current.isSolved,
      builder: (context, state) {
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.only(left: 2),
                      child: Transform.translate(
                        offset: const Offset(0, -6),
                        child: _MistakesLine(
                          label: l10n.statMistakes,
                          count: state.mistakes,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: _TimerControl(
                    title: l10n.statTime,
                    elapsed: state.gameStarted
                        ? state.formattedElapsed
                        : '00:00',
                    isPaused: state.isPaused,
                    enabled:
                        state.gameStarted && !state.isSolved,
                    onTap: () => context.read<SudokuHomeCubit>().togglePause(),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.only(right: 2, bottom: 2),
                      child: _InfoItem(
                        icon: Icons.lightbulb_outline,
                        title: l10n.statHints,
                        value:
                            '${state.hintsRemaining} / ${SudokuGameLimits.maxHints}',
                        valueColor: _SudokuTypography.statValueColor(context),
                        enabled: state.hintsRemaining > 0,
                        onTap: () {
                          final applied =
                              context.read<SudokuHomeCubit>().useHint();
                          if (!applied) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  state.hintsRemaining <= 0
                                      ? l10n.hintNoneLeft
                                      : l10n.hintNeedsEmptyCell,
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TimerControl extends StatelessWidget {
  const _TimerControl({
    required this.title,
    required this.elapsed,
    required this.isPaused,
    required this.enabled,
    required this.onTap,
  });

  final String title;
  final String elapsed;
  final bool isPaused;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final color = enabled ? AppColors.primary : onSurface.withValues(alpha: 0.45);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                color: color,
                size: 18,
              ),
              Text(
                title,
                style:
                    Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontSize: 8,
                      height: 1.1,
                      color: onSurface.withValues(alpha: 0.75),
                    ),
              ),
              Text(
                elapsed,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: _SudokuTypography.statValueColor(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MistakesLine extends StatelessWidget {
  const _MistakesLine({
    required this.label,
    required this.count,
  });

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Text.rich(
      TextSpan(
        text: '$label: ',
        children: [
          TextSpan(
            text: '$count',
            style: TextStyle(color: _SudokuTypography.statValueColor(context)),
          ),
        ],
      ),
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        height: 1,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: onSurface,
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({
    this.icon,
    required this.title,
    required this.value,
    this.onTap,
    this.enabled = true,
    this.valueColor,
  });

  final IconData? icon;
  final String title;
  final String value;
  final VoidCallback? onTap;
  final bool enabled;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final color = enabled ? AppColors.primary : Colors.grey;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, color: color, size: 14),
        ],
        Text(
          title,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontSize: 8,
            height: 1.1,
            color: Theme.of(context)
                .colorScheme
                .onSurface
                .withValues(alpha: 0.75),
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: valueColor ?? Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );

    if (onTap == null) {
      return content;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: content,
        ),
      ),
    );
  }
}

abstract final class _SudokuTypography {
  static const Color darkDigitColor = Color(0xFFD4D4D4);

  static Color statValueColor(BuildContext context) {
    final theme = Theme.of(context);
    return theme.brightness == Brightness.dark
        ? darkDigitColor
        : theme.colorScheme.onSurface;
  }

  static const double cellDigitSize = 28;
  static const FontWeight cellGivenWeight = FontWeight.w500;
  static const FontWeight cellUserWeight = FontWeight.w400;
  static const double cellNoteSize = 9;
  static const FontWeight cellNoteWeight = FontWeight.w600;
}

class _SudokuBoard extends StatelessWidget {
  const _SudokuBoard({required this.l10n, required this.clock});

  final AppLocalizations l10n;
  final Animation<double> clock;
  static const BorderRadius _boardRadius = BorderRadius.zero;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SudokuHomeCubit, SudokuHomeState>(
      builder: (context, state) {
        final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
        final palette = SudokuColors.of(context);

        return AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: _boardRadius,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: palette.boardBackground),
                Column(
                  children: List.generate(
                    9,
                    (row) => Expanded(
                      child: Row(
                        children: List.generate(
                          9,
                          (col) => Expanded(
                            child: _SudokuCell(
                              state: state,
                              row: row,
                              col: col,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                IgnorePointer(
                  child: CustomPaint(
                    painter: _SudokuGridLinePainter(
                      thinColor: palette.gridThin,
                      thickColor: palette.gridThick,
                      devicePixelRatio: devicePixelRatio,
                      borderRadius: _boardRadius.topLeft,
                      layer: _SudokuGridPaintLayer.inner,
                    ),
                  ),
                ),
                IgnorePointer(
                  child: CustomPaint(
                    painter: _SudokuGridLinePainter(
                      thinColor: palette.gridThin,
                      thickColor: palette.gridThick,
                      devicePixelRatio: devicePixelRatio,
                      borderRadius: _boardRadius.topLeft,
                      layer: _SudokuGridPaintLayer.outer,
                    ),
                  ),
                ),
                if (state.isSolved)
                  _VictorySweep(clock: clock)
                else if (state.inGameMenuOpen)
                  _InGameMenuOverlay(l10n: l10n)
                else if (state.gameStarted && state.isPaused)
                  _PausedBoardOverlay(l10n: l10n),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _VictorySweep extends StatelessWidget {
  const _VictorySweep({required this.clock});

  static const _travelMs = 567.0;
  static const _returnMs = _travelMs + 133;
  static const durationMs = _returnMs + _travelMs + 67;
  final Animation<double> clock;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: clock,
      child: ColoredBox(
        key: const ValueKey('victory-sweep'),
        color: AppColors.primary.withValues(alpha: 0.30),
      ),
      builder: (context, band) {
        final ms = clock.value;
        if (ms >= durationMs) return const SizedBox.shrink();
        final position = ms < _returnMs
            ? (ms / _travelMs).clamp(0.0, 1.0)
            : (1 - (ms - _returnMs) / _travelMs).clamp(0.0, 1.0);
        return FractionallySizedBox(
          heightFactor: 1 / 9,
          alignment: Alignment(0, 2 * position - 1),
          child: band,
        );
      },
    );
  }
}

class _VictoryOverlay extends StatelessWidget {
  const _VictoryOverlay({
    required this.l10n,
    required this.state,
  });

  final AppLocalizations l10n;
  final SudokuHomeState state;

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final cubit = context.read<SudokuHomeCubit>();

    return BlockSemantics(
      child: Material(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: SingleChildScrollView(
          child: Stack(
            children: [
              Column(
                children: [
                  const VictoryTrophy(),
                  const SizedBox(height: 28),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: [
                        Expanded(
                          child: _VictoryStatCard(
                            label: l10n.statMistakes,
                            value: '${state.mistakes}',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _VictoryStatCard(
                            label: l10n.statTime,
                            value: state.formattedElapsed,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    l10n.victoryTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: onSurface,
                    ),
                  ),
                  const SizedBox(height: 32),
                  _PrimaryGameButton(
                    label: l10n.newGame,
                    onPressed: cubit.retryGame,
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 64),
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () => cubit.returnToLobby(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(
                            color: AppColors.primary,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          l10n.gameMenuExit,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
              Positioned(
                right: 4,
                top: 0,
                child: TextButton(
                  onPressed: cubit.returnToLobby,
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  child: Text(l10n.victoryDone),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VictoryStatCard extends StatelessWidget {
  const _VictoryStatCard({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: onSurface.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: onSurface.withValues(alpha: 0.65),
            ),
          ),
        ],
      ),
    );
  }
}

class _PausedBoardOverlay extends StatelessWidget {
  const _PausedBoardOverlay({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final scrim = SudokuColors.of(context).overlayScrim;

    return Positioned.fill(
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: ColoredBox(
            color: scrim,
            child: Center(
              child: _PrimaryGameButton(
                label: l10n.resumeGame,
                onPressed: () =>
                    context.read<SudokuHomeCubit>().resumeGame(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Color _padDigitDisabledColor(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF5C5C5C)
      : const Color(0xFFBDBDBD);
}

class _SudokuCell extends StatelessWidget {
  const _SudokuCell({
    required this.state,
    required this.row,
    required this.col,
  });

  final SudokuHomeState state;
  final int row;
  final int col;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuColors.of(context);
    final index = row * 9 + col;
    final value = state.valueAt(row, col);
    final isGiven = state.isGivenAt(row, col);
    final isIncorrect = state.isIncorrectAt(row, col);
    final isSelected = !state.isSolved && state.selectedCell == index;
    final highlightDigit = state.isSolved ? null : state.highlightedDigit;
    final matchesDigit =
        highlightDigit != null && value != 0 && value == highlightDigit;
    final isPeer = !state.isSolved && state.isPeerOfSelected(row, col);
    final isLight = Theme.of(context).brightness == Brightness.light;
    // The shared givenDigit color also styles notes and Block Puzzle labels.
    final givenDigit =
        isLight ? palette.givenDigit : _SudokuTypography.darkDigitColor;
    final digitWeight = isGiven || isLight
        ? _SudokuTypography.cellGivenWeight
        : _SudokuTypography.cellUserWeight;

    final cellColor = matchesDigit
        ? palette.cellSelected
        : isSelected
            ? palette.cellSelected
            : isPeer
                ? palette.cellPeer
                : palette.cellFill;

    return GestureDetector(
      onTap: () => context.read<SudokuHomeCubit>().selectCell(index),
      onLongPress: state.isEditableAt(row, col)
          ? () => context.read<SudokuHomeCubit>().clearSelectedCell()
          : null,
      behavior: HitTestBehavior.opaque,
      child: ColoredBox(
        color: cellColor,
        child: value == 0 && state.notesAt(row, col).isNotEmpty
            ? _CellNotes(notes: state.notesAt(row, col))
            : Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value == 0 ? '' : '$value',
                    style: TextStyle(
                      fontSize: _SudokuTypography.cellDigitSize,
                      fontWeight: digitWeight,
                      height: 1,
                      color: value == 0
                          ? givenDigit
                          : isIncorrect
                          ? AppColors.error
                          : matchesDigit || isSelected
                          ? palette.selectedDigit
                          : isGiven
                          ? givenDigit
                          : palette.userDigit,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _BoardToolbar extends StatelessWidget {
  const _BoardToolbar({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ToolbarButton(
          icon: Icons.backspace_outlined,
          label: l10n.erase,
          onPressed: () => context.read<SudokuHomeCubit>().eraseSelected(),
        ),
        const SizedBox(width: 8),
        _ToolbarButton(
          icon: Icons.edit_note_outlined,
          label: l10n.notes,
          onPressed: () =>
              context.read<SudokuHomeCubit>().toggleNotesMode(),
        ),
      ],
    );
  }
}

class _ToolbarButton extends StatelessWidget {
  const _ToolbarButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuColors.of(context);
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Expanded(
      child: Material(
        color: palette.padKey,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CellNotes extends StatelessWidget {
  const _CellNotes({required this.notes});

  final List<int> notes;

  @override
  Widget build(BuildContext context) {
    final notesColor = SudokuColors.of(context).givenDigit.withValues(
      alpha: 0.65,
    );

    return Padding(
      padding: const EdgeInsets.all(1),
      child: GridView.count(
        crossAxisCount: 3,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: List.generate(9, (index) {
          final digit = index + 1;
          final visible = notes.contains(digit);
          return Align(
            alignment: Alignment.center,
            child: Text(
              visible ? '$digit' : '',
              style: TextStyle(
                fontSize: _SudokuTypography.cellNoteSize,
                fontWeight: _SudokuTypography.cellNoteWeight,
                color: notesColor,
                height: 1,
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _NumberPad extends StatelessWidget {
  const _NumberPad();

  static const double keyFontSize = 32;
  static const double keyAspectRatio = 0.76;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SudokuHomeCubit, SudokuHomeState>(
      builder: (context, state) {
        final palette = SudokuColors.of(context);

        return IgnorePointer(
          ignoring: !state.gameStarted || state.isPaused,
          child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: List.generate(9, (index) {
                final number = index + 1;
                final dotCount = state
                    .remainingForDigit(number)
                    .clamp(0, _RemainingDots.maxDots);
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1),
                    child: SizedBox(
                      height: _RemainingDots.zoneHeight,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: _DotCluster(count: dotCount),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(9, (index) {
                final number = index + 1;
                final exhausted = state.isDigitCompleteOnBoard(number);
                final digitColor = exhausted
                    ? _padDigitDisabledColor(context)
                    : AppColors.primary;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1),
                    child: AspectRatio(
                      aspectRatio: keyAspectRatio,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: palette.padKey,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: _NumberPadKey(
                          label: '$number',
                          color: digitColor,
                          fontWeight: FontWeight.w500,
                          glyphScaleY: 1.09,
                          enabled: !exhausted,
                          onTap: () => context
                              .read<SudokuHomeCubit>()
                              .placeNumber(number),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const _NotesNumberPad(),
          ],
          ),
        );
      },
    );
  }
}

class _NotesNumberPad extends StatelessWidget {
  const _NotesNumberPad();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SudokuHomeCubit, SudokuHomeState>(
      buildWhen: (previous, current) =>
          previous.notesMode != current.notesMode ||
          previous.cells != current.cells,
      builder: (context, state) {
        if (!state.notesMode) {
          return const SizedBox.shrink();
        }

        final palette = SudokuColors.of(context);

        return Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(9, (index) {
              final number = index + 1;
              final exhausted = state.isDigitCompleteOnBoard(number);
              final digitColor = exhausted
                  ? _padDigitDisabledColor(context)
                  : Colors.grey.shade500;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: AspectRatio(
                    aspectRatio: _NumberPad.keyAspectRatio,
                    child: Container(
                      decoration: BoxDecoration(
                        color: palette.padKeyNotes,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: _NumberPadKey(
                        label: '$number',
                        color: digitColor,
                        enabled: !exhausted,
                        onTap: () => context
                            .read<SudokuHomeCubit>()
                            .toggleNote(number),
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
}

class _NumberPadKey extends StatelessWidget {
  const _NumberPadKey({
    required this.label,
    required this.color,
    required this.onTap,
    this.fontSize = _NumberPad.keyFontSize,
    this.fontWeight = FontWeight.w600,
    this.glyphScaleY = 1,
    this.enabled = true,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;
  final double fontSize;
  final FontWeight fontWeight;
  final double glyphScaleY;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(8),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Transform.scale(
              scaleY: glyphScaleY,
              transformHitTests: false,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: fontWeight,
                  color: color,
                  height: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

abstract final class _RemainingDots {
  static const int maxPerRow = 4;
  static const int maxDots = 8;
  static const double dotSize = 4;
  static const double dotSpacing = 2;

  static double get zoneHeight {
    final maxRows = (maxDots + maxPerRow - 1) ~/ maxPerRow;
    return maxRows * dotSize + (maxRows - 1) * dotSpacing;
  }
}

class _DotCluster extends StatelessWidget {
  const _DotCluster({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) {
      return const SizedBox.shrink();
    }

    final rowCount = (count + _RemainingDots.maxPerRow - 1) ~/
        _RemainingDots.maxPerRow;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: List.generate(rowCount, (row) {
        final start = row * _RemainingDots.maxPerRow;
        final end = (start + _RemainingDots.maxPerRow).clamp(0, count);
        return Padding(
          padding: EdgeInsets.only(
            top: row == 0 ? 0 : _RemainingDots.dotSpacing,
          ),
          child: _DotRow(count: end - start),
        );
      }),
    );
  }
}

class _DotRow extends StatelessWidget {
  const _DotRow({required this.count});

  final int count;

  static double get _maxRowWidth =>
      _RemainingDots.maxPerRow * _RemainingDots.dotSize +
      (_RemainingDots.maxPerRow - 1) * _RemainingDots.dotSpacing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _maxRowWidth,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: _RemainingDots.dotSpacing),
            Container(
              width: _RemainingDots.dotSize,
              height: _RemainingDots.dotSize,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

enum _SudokuGridPaintLayer { inner, outer }

class _SudokuGridLinePainter extends CustomPainter {
  _SudokuGridLinePainter({
    required this.thinColor,
    required this.thickColor,
    required this.devicePixelRatio,
    required this.borderRadius,
    required this.layer,
  });

  final Color thinColor;
  final Color thickColor;
  final double devicePixelRatio;
  final Radius borderRadius;
  final _SudokuGridPaintLayer layer;

  static const double _outerStroke = 2.5;
  static const double _thickStroke = 1.75;
  static const double _thinStroke = 1;

  double _snap(double value) {
    return (value * devicePixelRatio).round() / devicePixelRatio;
  }

  double _lineWidth(int boundaryIndex) {
    if (boundaryIndex % 3 == 0) {
      return _thickStroke;
    }
    return _thinStroke;
  }

  Color _lineColor(int boundaryIndex) {
    if (boundaryIndex % 3 == 0) {
      return thickColor;
    }
    return thinColor;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (layer != _SudokuGridPaintLayer.outer) {
      _paintInnerLines(canvas, size);
    }
    if (layer != _SudokuGridPaintLayer.inner) {
      _paintOuterBorder(canvas, size);
    }
  }

  void _paintInnerLines(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    for (var boundary = 1; boundary < 9; boundary++) {
      final lineWidth = _lineWidth(boundary);
      final color = _lineColor(boundary);
      final paint = Paint()
        ..color = color
        ..isAntiAlias = false;

      final x = _snap(boundary * width / 9);
      final y = _snap(boundary * height / 9);
      final left = _snap(x - lineWidth / 2);

      canvas.drawRect(
        Rect.fromLTWH(left, 0, _snap(lineWidth), height),
        paint,
      );
      canvas.drawRect(
        Rect.fromLTWH(0, _snap(y - lineWidth / 2), width, _snap(lineWidth)),
        paint,
      );
    }
  }

  void _paintOuterBorder(Canvas canvas, Size size) {
    final half = _outerStroke / 2;
    final outerRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        half,
        half,
        size.width - _outerStroke,
        size.height - _outerStroke,
      ),
      borderRadius,
    );

    canvas.drawRRect(
      outerRRect,
      Paint()
        ..color = thickColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = _outerStroke
        ..strokeJoin = StrokeJoin.miter,
    );
  }

  @override
  bool shouldRepaint(covariant _SudokuGridLinePainter oldDelegate) {
    return oldDelegate.thinColor != thinColor ||
        oldDelegate.thickColor != thickColor ||
        oldDelegate.devicePixelRatio != devicePixelRatio ||
        oldDelegate.borderRadius != borderRadius ||
        oldDelegate.layer != layer;
  }
}

