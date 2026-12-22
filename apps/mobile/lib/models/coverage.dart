/// A 24/7 campaign's slots and how many people have each, as
/// `GET /v1/sites/<site>/coverage` gives them.
class Coverage {
  const Coverage({
    required this.start,
    required this.slotMinutes,
    required this.days,
    required this.slots,
  });

  /// When the first slot starts.
  final DateTime start;
  final int slotMinutes;
  final List<CoverageDay> days;

  /// How many people have each slot, in order from [start].
  final List<int> slots;

  DateTime at(int index) => start.add(Duration(minutes: slotMinutes * index));

  static Coverage fromJson(Map<String, dynamic> json) => Coverage(
    start: DateTime.parse(json['start'] as String).toUtc(),
    slotMinutes: (json['slotMinutes'] as num).toInt(),
    days: [
      for (final d in json['days'] as List<dynamic>? ?? const [])
        if (d is Map<String, dynamic>)
          CoverageDay(
            date: d['date'] as String,
            from: (d['from'] as num).toInt(),
            to: (d['to'] as num).toInt(),
          ),
    ],
    slots: [
      for (final n in json['slots'] as List<dynamic>? ?? const [])
        (n as num).toInt(),
    ],
  );
}

/// One day of the campaign, in its own time zone: slots [from] up to [to].
class CoverageDay {
  const CoverageDay({required this.date, required this.from, required this.to});

  /// `YYYY-MM-DD`.
  final String date;
  final int from;
  final int to;
}
