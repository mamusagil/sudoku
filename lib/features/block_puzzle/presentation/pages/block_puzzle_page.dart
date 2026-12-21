import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/sudoku_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/block_board.dart';
import '../../domain/block_piece.dart';
import '../cubit/block_puzzle_cubit.dart';
import '../cubit/block_puzzle_state.dart';

const List<Color> _blockColors = [
  AppColors.primary,
  Color(0xFFEF6C6C),
  Color(0xFF4FBF8B),
  Color(0xFFF2B84B),
  AppColors.primaryDark,
  AppColors.primaryLight,
];

class BlockPuzzlePage extends StatelessWidget {
  const BlockPuzzlePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BlockPuzzleCubit>(),
      child: const _BlockPuzzleView(),
    );
  }
}

class _Hover {
  const _Hover(this.piece, this.row, this.col, this.valid, this.clears);

  final BlockPiece piece;
  final int row;
  final int col;
  final bool valid;
  final Set<int> clears;
}

class _BlockPuzzleView extends StatefulWidget {
  const _BlockPuzzleView();

  @override
  State<_BlockPuzzleView> createState() => _BlockPuzzleViewState();
}

class _BlockPuzzleViewState extends State<_BlockPuzzleView> {
  final GlobalKey _boardKey = GlobalKey();
  final ValueNotifier<_Hover?> _hover = ValueNotifier(null);

  @override
  void dispose() {
    _hover.dispose();
    super.dispose();
  }

  ({int row, int col})? _cellFor(Offset feedbackTopLeft, double cell) {
    final box = _boardKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return null;
    final local = box.globalToLocal(feedbackTopLeft);
    return (
      row: (local.dy / cell).round(),
      col: (local.dx / cell).round(),
    );
  }

  void _updateHover(int slot, Offset topLeft, double cell) {
    final cubit = context.read<BlockPuzzleCubit>();
    final piece = cubit.state.tray[slot];
    final target = _cellFor(topLeft, cell);
    if (piece == null || target == null) return;
    final valid = cubit.canPlace(slot, target.row, target.col);
    final clears = valid
        ? cubit.state.board.previewClear(piece, target.row, target.col)
        : const <int>{};
    _hover.value = _Hover(piece, target.row, target.col, valid, clears);
  }

  void _drop(int slot, Offset topLeft, double cell) {
    final target = _cellFor(topLeft, cell);
    _hover.value = null;
    if (target == null) return;
    context.read<BlockPuzzleCubit>().place(slot, target.row, target.col);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = SudokuColors.of(context);

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<BlockPuzzleCubit, BlockPuzzleState>(
          builder: (context, state) {
            return Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(
                    children: [
                      _TopBar(l10n: l10n, state: state),
                      const SizedBox(height: 8),
                      Text(
                        l10n.blockPuzzleHint,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.givenDigit.withValues(alpha: 0.6),
                        ),
                      ),
                      const Spacer(),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final side = min(constraints.maxWidth, 420.0);
                          return Center(
                            child: SizedBox(
                              width: side,
                              height: side,
                              child: DragTarget<int>(
                                onWillAcceptWithDetails: (_) => true,
                                onMove: (details) => _updateHover(
                                  details.data,
                                  details.offset,
                                  side / BlockBoard.size,
                                ),
                                onLeave: (_) => _hover.value = null,
                                onAcceptWithDetails: (details) => _drop(
                                  details.data,
                                  details.offset,
                                  side / BlockBoard.size,
                                ),
                                builder: (context, _, _) => ValueListenableBuilder<
                                    _Hover?>(
                                  valueListenable: _hover,
                                  builder: (context, hover, _) => CustomPaint(
                                    key: _boardKey,
                                    painter: _BoardPainter(
                                      board: state.board,
                                      hover: hover,
                                      colors: colors,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const Spacer(),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final side = min(constraints.maxWidth, 420.0);
                          final boardCell = side / BlockBoard.size;
                          return SizedBox(
                            width: side,
                            child: Row(
                              children: [
                                for (var i = 0; i < state.tray.length; i++)
                                  Expanded(
                                    child: _TraySlot(
                                      piece: state.tray[i],
                                      slot: i,
                                      boardCell: boardCell,
                                      playable: state.tray[i] != null &&
                                          state.board
                                              .canPlaceAnywhere(state.tray[i]!),
                                      onDragEnd: () => _hover.value = null,
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
                if (state.isGameOver) _GameOverOverlay(l10n: l10n, state: state),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.l10n, required this.state});

  final AppLocalizations l10n;
  final BlockPuzzleState state;

  @override
  Widget build(BuildContext context) {
    final colors = SudokuColors.of(context);

    Widget stat(String label, int value) => Column(
          children: [
            Text(
              label.toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: colors.givenDigit.withValues(alpha: 0.55),
              ),
            ),
            Text(
              '$value',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ],
        );

    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => context.pop(),
        ),
        Expanded(
          child: Text(
            l10n.blockPuzzleTitle,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.8,
              color: AppColors.primary,
            ),
          ),
        ),
        stat(l10n.blockPuzzleScore, state.score),
        const SizedBox(width: 20),
        stat(l10n.blockPuzzleBest, state.bestScore),
        const SizedBox(width: 8),
      ],
    );
  }
}

class _TraySlot extends StatelessWidget {
  const _TraySlot({
    required this.piece,
    required this.slot,
    required this.boardCell,
    required this.playable,
    required this.onDragEnd,
  });

  final BlockPiece? piece;
  final int slot;
  final double boardCell;
  final bool playable;
  final VoidCallback onDragEnd;

  @override
  Widget build(BuildContext context) {
    final trayCell = boardCell * 0.5;
    final p = piece;

    return SizedBox(
      height: trayCell * 5 + 16,
      child: p == null
          ? null
          : Center(
              child: Draggable<int>(
                data: slot,
                maxSimultaneousDrags: playable ? 1 : 0,
                dragAnchorStrategy: (draggable, context, position) => Offset(
                  p.width * boardCell / 2,
                  p.height * boardCell + 56,
                ),
                onDragEnd: (_) => onDragEnd(),
                onDraggableCanceled: (_, _) => onDragEnd(),
                feedback: Material(
                  type: MaterialType.transparency,
                  child: _PieceView(piece: p, cell: boardCell),
                ),
                childWhenDragging: Opacity(
                  opacity: 0.2,
                  child: _PieceView(piece: p, cell: trayCell),
                ),
                child: Opacity(
                  opacity: playable ? 1 : 0.35,
                  child: _PieceView(piece: p, cell: trayCell),
                ),
              ),
            ),
    );
  }
}

class _PieceView extends StatelessWidget {
  const _PieceView({required this.piece, required this.cell});

  final BlockPiece piece;
  final double cell;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(piece.width * cell, piece.height * cell),
      painter: _PiecePainter(piece, cell),
    );
  }
}

void _paintBlock(Canvas canvas, Rect rect, Color color) {
  final rrect = RRect.fromRectAndRadius(
    rect.deflate(1.5),
    Radius.circular(rect.width * 0.18),
  );
  canvas.drawRRect(rrect, Paint()..color = color);
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(
        rrect.left + rect.width * 0.1,
        rrect.top + rect.width * 0.08,
        rrect.width * 0.8,
        rrect.height * 0.28,
      ),
      Radius.circular(rect.width * 0.12),
    ),
    Paint()..color = Colors.white.withValues(alpha: 0.22),
  );
}

class _PiecePainter extends CustomPainter {
  _PiecePainter(this.piece, this.cell);

  final BlockPiece piece;
  final double cell;

  @override
  void paint(Canvas canvas, Size size) {
    final color = _blockColors[piece.colorIndex];
    for (final c in piece.cells) {
      _paintBlock(
        canvas,
        Rect.fromLTWH(c.col * cell, c.row * cell, cell, cell),
        color,
      );
    }
  }

  @override
  bool shouldRepaint(_PiecePainter old) =>
      old.piece != piece || old.cell != cell;
}

class _BoardPainter extends CustomPainter {
  _BoardPainter({
    required this.board,
    required this.hover,
    required this.colors,
  });

  final BlockBoard board;
  final _Hover? hover;
  final SudokuColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / BlockBoard.size;
    final frame = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(12),
    );

    canvas.save();
    canvas.clipRRect(frame);
    canvas.drawRect(Offset.zero & size, Paint()..color = colors.cellFill);

    // Alternate 3x3 boxes slightly so the Sudoku regions read at a glance.
    for (var br = 0; br < 3; br++) {
      for (var bc = 0; bc < 3; bc++) {
        if ((br + bc).isOdd) {
          canvas.drawRect(
            Rect.fromLTWH(bc * cell * 3, br * cell * 3, cell * 3, cell * 3),
            Paint()..color = colors.cellPeer.withValues(alpha: 0.6),
          );
        }
      }
    }

    final thin = Paint()
      ..color = colors.gridThin
      ..strokeWidth = 1;
    final thick = Paint()
      ..color = colors.gridThick
      ..strokeWidth = 2;
    for (var i = 1; i < BlockBoard.size; i++) {
      final p = i * cell;
      final paint = i % 3 == 0 ? thick : thin;
      canvas.drawLine(Offset(p, 0), Offset(p, size.height), paint);
      canvas.drawLine(Offset(0, p), Offset(size.width, p), paint);
    }

    final h = hover;
    for (var r = 0; r < BlockBoard.size; r++) {
      for (var c = 0; c < BlockBoard.size; c++) {
        final v = board.at(r, c);
        if (v == 0) continue;
        var color = _blockColors[v - 1];
        if (h != null && h.clears.contains(r * BlockBoard.size + c)) {
          color = Color.lerp(color, Colors.white, 0.45)!;
        }
        _paintBlock(
          canvas,
          Rect.fromLTWH(c * cell, r * cell, cell, cell),
          color,
        );
      }
    }

    if (h != null) {
      final base = h.valid
          ? _blockColors[h.piece.colorIndex].withValues(alpha: 0.45)
          : Colors.red.withValues(alpha: 0.25);
      for (final c in h.piece.cells) {
        final r = h.row + c.row;
        final col = h.col + c.col;
        if (r < 0 || r >= BlockBoard.size || col < 0 || col >= BlockBoard.size) {
          continue;
        }
        _paintBlock(
          canvas,
          Rect.fromLTWH(col * cell, r * cell, cell, cell),
          base,
        );
      }
    }
    canvas.restore();

    canvas.drawRRect(
      frame.deflate(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = colors.gridThick,
    );
  }

  @override
  bool shouldRepaint(_BoardPainter old) =>
      old.board != board || old.hover != hover || old.colors != colors;
}

class _GameOverOverlay extends StatelessWidget {
  const _GameOverOverlay({required this.l10n, required this.state});

  final AppLocalizations l10n;
  final BlockPuzzleState state;

  @override
  Widget build(BuildContext context) {
    final colors = SudokuColors.of(context);

    return Positioned.fill(
      child: ColoredBox(
        color: colors.overlayScrim,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.blockPuzzleGameOverTitle,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${l10n.blockPuzzleScore}: ${state.score}',
                style: TextStyle(
                  fontSize: 18,
                  color: colors.givenDigit,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: context.read<BlockPuzzleCubit>().restart,
                child: Text(l10n.blockPuzzlePlayAgain),
              ),
              TextButton(
                onPressed: () => context.pop(),
                child: Text(l10n.rulesClose),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
