import '../../shared/api_client.dart';

/// Staff ratings (docs/staff/ratings.md). The API's "session" is a **cycle**
/// here and its "question" a **category**, as on the web.
enum RatingKind {
  colleague,
  student,
  authority;

  static RatingKind? of(Object? value) =>
      values.where((k) => k.name == value).firstOrNull;

  String get rateKey => 'ratings.rate_as_$name';
}

class RatingQuestion {
  const RatingQuestion({
    required this.id,
    required this.text,
    required this.min,
    required this.max,
    this.options = const [],
  });

  final int id;
  final String text;
  final int min;
  final int max;

  /// Set points to choose from; empty means every whole number.
  final List<int> options;

  factory RatingQuestion.fromJson(Map<String, dynamic> j) => RatingQuestion(
    id: asInt(j['id']) ?? 0,
    text: asStr(j['question']) ?? '',
    min: asInt(j['min']) ?? 0,
    max: asInt(j['max']) ?? 0,
    options: [
      for (final o in j['options'] is List ? j['options'] as List : const [])
        ?asInt(o),
    ],
  );
}

class RatingCycle {
  const RatingCycle({
    required this.id,
    required this.kind,
    required this.title,
    required this.dateFrom,
    required this.dateTo,
    this.archived = false,
    this.missedPenalty = 0,
    this.questions = const [],
  });

  final int id;
  final RatingKind? kind;
  final String title;
  final DateTime dateFrom;

  /// The last day, included.
  final DateTime dateTo;
  final bool archived;
  final int missedPenalty;
  final List<RatingQuestion> questions;

  /// The end of its last day.
  DateTime get closesAt => DateTime(dateTo.year, dateTo.month, dateTo.day + 1);

  bool isOpen(DateTime now) =>
      !archived && !now.isBefore(dateFrom) && now.isBefore(closesAt);

  factory RatingCycle.fromJson(Map<String, dynamic> j) {
    DateTime day(Object? v) {
      final s = '${v ?? ''}';
      return DateTime.tryParse(s.length > 10 ? s.substring(0, 10) : s) ??
          DateTime(1970);
    }

    return RatingCycle(
      id: asInt(j['id']) ?? 0,
      kind: RatingKind.of(j['kind']),
      title: asStr(j['title']) ?? '',
      dateFrom: day(j['date_from']),
      dateTo: day(j['date_to']),
      archived: j['status'] == 'archived',
      missedPenalty: asInt(j['missed_penalty']) ?? 0,
      questions: [
        for (final q
            in j['questions'] is List ? j['questions'] as List : const [])
          if (q is Map) RatingQuestion.fromJson(Map<String, dynamic>.from(q)),
      ],
    );
  }
}

/// Someone who can be rated in a cycle.
class Ratee {
  const Ratee({
    required this.id,
    required this.name,
    this.pictureUrl,
    this.submitted = false,
  });

  final int id;
  final String name;
  final String? pictureUrl;
  final bool submitted;

  factory Ratee.fromJson(Map<String, dynamic> j) => Ratee(
    id: asInt(j['id']) ?? 0,
    name: personName(j),
    pictureUrl: asStr(j['picture_url']),
    submitted: j['submitted'] == true,
  );
}

/// How others rated the user in one cycle. Never who voted.
class RatingResult {
  const RatingResult({
    required this.cycle,
    required this.total,
    required this.signed,
    this.missed = 0,
    this.perPerson = 0,
    this.penalty = 0,
  });

  final RatingCycle cycle;

  /// The sum of the category averages, minus [penalty].
  final double total;

  /// Whether points can go below zero, so they read with a sign.
  final bool signed;
  final int missed;
  final int perPerson;
  final int penalty;

  factory RatingResult.fromJson(Map<String, dynamic> j) {
    final questions = [
      for (final q
          in j['questions'] is List ? j['questions'] as List : const [])
        if (q is Map) q,
    ];
    final p = j['penalty'] is Map ? j['penalty'] as Map : null;
    final points = asInt(p?['points']) ?? 0;
    return RatingResult(
      cycle: RatingCycle.fromJson(
        j['session'] is Map
            ? Map<String, dynamic>.from(j['session'] as Map)
            : const {},
      ),
      total:
          questions.fold<double>(
            0,
            (sum, q) => sum + (asDouble(q['average']) ?? 0),
          ) -
          points,
      signed: p != null || questions.any((q) => (asInt(q['min']) ?? 0) < 0),
      missed: asInt(p?['missed']) ?? 0,
      perPerson: asInt(p?['per_person']) ?? 0,
      penalty: points,
    );
  }
}

/// The overall score is the latest cycle of each kind added up. [results]
/// come newest first.
Map<RatingKind, RatingResult> latestPerKind(List<RatingResult> results) {
  final out = <RatingKind, RatingResult>{};
  for (final r in results) {
    final kind = r.cycle.kind;
    if (kind != null) out.putIfAbsent(kind, () => r);
  }
  return out;
}

class RatingStanding {
  const RatingStanding({
    required this.rank,
    required this.of,
    this.aboveRank,
    this.aboveGap,
    this.belowRank,
    this.belowGap,
  });

  final int rank;
  final int of;
  final int? aboveRank;
  final double? aboveGap;
  final int? belowRank;
  final double? belowGap;

  static RatingStanding? fromJson(Map<String, dynamic> j) {
    final rank = asInt(j['rank']);
    if (rank == null) return null;
    final above = j['above'] is Map ? j['above'] as Map : const {};
    final below = j['below'] is Map ? j['below'] as Map : const {};
    return RatingStanding(
      rank: rank,
      of: asInt(j['of']) ?? 0,
      aboveRank: asInt(above['rank']),
      aboveGap: asDouble(above['gap']),
      belowRank: asInt(below['rank']),
      belowGap: asDouble(below['gap']),
    );
  }
}

/// "8.2", "61", one decimal at most.
String plainScore(num value) {
  final n = (value * 10).round() / 10;
  return n == n.roundToDouble() ? '${n.round()}' : '$n';
}

/// "+12", "0", "−7".
String signedScore(num value) {
  final text = plainScore(value.abs());
  if (text == '0') return '0';
  return value > 0 ? '+$text' : '−$text';
}

String showScore(num value, {required bool signed}) =>
    signed ? signedScore(value) : plainScore(value);

/// `/my-ratings`: rating others and one's own results.
class RatingsApi {
  const RatingsApi(this.api);
  final ApiClient api;

  static const _base = '/my-ratings';

  /// Open cycles of the kinds the user may rate in.
  Future<List<RatingCycle>> cycles() async => ApiClient.rows(
    await api.get('$_base/sessions'),
  ).map(RatingCycle.fromJson).toList();

  /// An open cycle with its questions, in order.
  Future<RatingCycle> cycle(int id) async =>
      RatingCycle.fromJson(ApiClient.one(await api.get('$_base/sessions/$id')));

  Future<List<Ratee>> ratees(int cycleId) async => ApiClient.rows(
    await api.get('$_base/sessions/$cycleId/ratees'),
  ).map(Ratee.fromJson).toList();

  Future<void> submit(int cycleId, int rateeId, Map<int, int> answers) =>
      api.put('$_base/sessions/$cycleId/submission', {
        'ratee_id': rateeId,
        'answers': [
          for (final e in answers.entries)
            {'question_id': e.key, 'points': e.value},
        ],
      });

  Future<List<RatingResult>> results() async => ApiClient.rows(
    await api.get('$_base/results'),
  ).map(RatingResult.fromJson).toList();

  /// Null before anyone has rated the user.
  Future<RatingStanding?> standing() async =>
      RatingStanding.fromJson(ApiClient.one(await api.get('$_base/standing')));
}
