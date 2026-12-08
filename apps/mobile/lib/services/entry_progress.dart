import 'package:flutter/foundation.dart';

import 'campaign_days.dart';

/// How far a person has come in a personal-start campaign: how many entries
/// they have prayed, and the day they last moved forward.
///
/// They move forward by praying the entry they are on, at most once a day (a
/// week for weekly campaigns, a calendar month for monthly ones), so a day
/// skipped is a day later, not a day missed. The same rule as the server's
/// `openEntry` (`packages/shared/src/progress.ts`), so the two agree.
@immutable
class EntryProgress {
  const EntryProgress({this.done = 0, this.advancedOn});

  static const start = EntryProgress();

  /// Entries prayed.
  final int done;

  /// `YYYY-MM-DD`: the day they last moved forward, or null before they
  /// first have.
  final String? advancedOn;

  /// From a prayer time's `current_entry` and `advanced_on`.
  static EntryProgress? fromCommitment(int? currentEntry, String? advancedOn) =>
      currentEntry == null
      ? null
      : EntryProgress(done: currentEntry - 1, advancedOn: advancedOn);

  /// Whether they have prayed every entry of a campaign of [entries] (null:
  /// one that never ends).
  bool finished(int? entries) => entries != null && done >= entries;

  /// The latest entry they may open on [today]: the one they are on, or the
  /// one they prayed today while the next waits for tomorrow. The last entry
  /// once they have finished.
  int latest(String cadence, DateTime today, int? entries) {
    if (finished(entries)) return entries!;
    final moved =
        advancedOn != null &&
        _movedThisPeriod(advancedOn!, isoDate(today), cadence);
    return moved ? done : done + 1;
  }

  /// After praying [entry] on [today]: one entry on when it was the one they
  /// were on and they haven't moved forward yet this period; otherwise
  /// unchanged.
  EntryProgress prayed(
    int entry,
    String cadence,
    DateTime today,
    int? entries,
  ) {
    final day = isoDate(today);
    if (entry != done + 1 || finished(entries)) return this;
    final last = advancedOn;
    if (last != null &&
        (day.compareTo(last) < 0 || _movedThisPeriod(last, day, cadence))) {
      return this;
    }
    return EntryProgress(done: entry, advancedOn: day);
  }

  /// The further of this and [other]: the device and the server each move a
  /// person forward, and neither ever moves them back.
  EntryProgress furthest(EntryProgress other) =>
      other.done > done ? other : this;

  static bool _movedThisPeriod(String advanced, String today, String cadence) {
    if (cadence == 'monthly') {
      return advanced.substring(0, 7) == today.substring(0, 7);
    }
    final days = dateOnly(DateTime.parse(today))
        .difference(dateOnly(DateTime.parse(advanced)))
        .inDays;
    return days < (cadence == 'weekly' ? 7 : 1);
  }

  @override
  bool operator ==(Object other) =>
      other is EntryProgress &&
      other.done == done &&
      other.advancedOn == advancedOn;

  @override
  int get hashCode => Object.hash(done, advancedOn);
}
