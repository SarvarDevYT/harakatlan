import 'package:material_ui/material_ui.dart';

import '../l10n/app_lang.dart';
import '../theme.dart';
import 'world_layers.dart';

/// Fetches the leaderboard from the server (null when offline).
typedef LeaderboardLoader = Future<Map<String, dynamic>?> Function();

class LeaderRow {
  const LeaderRow({
    required this.rank,
    required this.id,
    required this.name,
    required this.castleLevel,
    required this.cells,
    required this.mine,
  });

  factory LeaderRow.fromJson(Map<String, dynamic> j) => LeaderRow(
        rank: (j['rank'] as num?)?.toInt() ?? 0,
        id: j['id'] as String? ?? '',
        name: j['name'] as String? ?? '?',
        castleLevel: (j['castleLevel'] as num?)?.toInt() ?? 1,
        cells: (j['cells'] as num?)?.toInt() ?? 0,
        mine: j['mine'] as bool? ?? false,
      );

  final int rank;
  final String id;
  final String name;
  final int castleLevel;
  final int cells;
  final bool mine;
}

typedef _Board = ({List<LeaderRow> rows, LeaderRow? me});

Future<void> showLeaderboard(BuildContext context, LeaderboardLoader load) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => LeaderboardSheet(load: load),
  );
}

/// Bottom sheet: who has claimed the most land, and where you stand.
class LeaderboardSheet extends StatefulWidget {
  const LeaderboardSheet({super.key, required this.load});

  final LeaderboardLoader load;

  @override
  State<LeaderboardSheet> createState() => _LeaderboardSheetState();
}

class _LeaderboardSheetState extends State<LeaderboardSheet> {
  late Future<_Board> _board = _fetch();

  Future<_Board> _fetch() async {
    final res = await widget.load();
    if (res == null) throw StateError('offline');
    final rows = [
      for (final r in (res['rows'] as List? ?? const [])) LeaderRow.fromJson(Map<String, dynamic>.from(r as Map)),
    ];
    final me = res['me'];
    return (rows: rows, me: me is Map ? LeaderRow.fromJson(Map<String, dynamic>.from(me)) : null);
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.72;
    return Container(
      height: height,
      decoration: const BoxDecoration(
        color: QC.bg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: QC.glassBorder)),
      ),
      padding: EdgeInsets.fromLTRB(20, 10, 20, 16 + MediaQuery.paddingOf(context).bottom),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: QC.outline, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.emoji_events_rounded, color: QC.gold, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.t('lb.title'), style: display(24)),
                    Text(context.t('lb.sub'), style: body(13, color: QC.muted)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: FutureBuilder<_Board>(
              future: _board,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator(color: QC.lime));
                }
                if (snap.hasError || snap.data == null) {
                  return _Failure(
                    onRetry: () => setState(() {
                      _board = _fetch();
                    }),
                  );
                }
                final board = snap.data!;
                if (board.rows.isEmpty) {
                  return Center(
                    child: Text(context.t('lb.empty'), textAlign: TextAlign.center, style: body(15, color: QC.muted)),
                  );
                }
                return Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        itemCount: board.rows.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, i) => _RowTile(row: board.rows[i]),
                      ),
                    ),
                    if (board.me != null && !board.rows.any((r) => r.mine)) ...[
                      const SizedBox(height: 10),
                      Text(context.t('lb.myRank'), style: body(12, color: QC.muted)),
                      const SizedBox(height: 6),
                      _RowTile(row: board.me!),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Failure extends StatelessWidget {
  const _Failure({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(context.t('lb.error'), style: body(15, color: QC.textSoft)),
          const SizedBox(height: 12),
          TextButton(onPressed: onRetry, child: Text(context.t('lb.retry'))),
        ],
      ),
    );
  }
}

class _RowTile extends StatelessWidget {
  const _RowTile({required this.row});

  final LeaderRow row;

  static const _medals = [QC.gold, Color(0xFFC9CED6), Color(0xFFCD7F32)];

  @override
  Widget build(BuildContext context) {
    final medal = row.rank >= 1 && row.rank <= 3 ? _medals[row.rank - 1] : null;
    final color = row.mine ? QC.lime : worldOwnerColor(row.id);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: row.mine ? QC.lime.withAlpha(24) : QC.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: row.mine ? QC.lime.withAlpha(120) : QC.glassBorder),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 34,
            child: medal != null
                ? Icon(Icons.workspace_premium_rounded, color: medal, size: 26)
                : Text('${row.rank}', style: display(16, color: QC.muted)),
          ),
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Text(row.name.isNotEmpty ? row.name.characters.first.toUpperCase() : '?', style: display(15, color: QC.bg)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.mine ? '${row.name} · ${context.t('lb.you')}' : row.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: body(15, weight: FontWeight.w700),
                ),
                Text('Lv ${row.castleLevel}', style: body(12, color: QC.muted)),
              ],
            ),
          ),
          Text(context.t('lb.cells', {'n': row.cells}), style: body(14, color: QC.lime, weight: FontWeight.w800)),
        ],
      ),
    );
  }
}
