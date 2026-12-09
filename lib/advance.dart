import 'rules_constants.dart';

/// One purchased advance. Semantically identical to the original app's
/// pipe-delimited "Type|Name|Track|Cost" rows: [type] is
/// Skill/Ring/Technique (or Advantage for an XP-priced trait bought in play),
/// and [track] is Curriculum, Title, or a free-advance reason string.
class Advance {
  String type;
  String name;
  String track;
  int cost;

  Advance({
    required this.type,
    required this.name,
    required this.track,
    required this.cost,
  });

  bool get isSkill => type == advanceTypeSkill;
  bool get isRing => type == advanceTypeRing;
  bool get isTechnique => type == advanceTypeTechnique;
  bool get isAdvantage => type == advanceTypeAdvantage;
  bool get isLostTechnique => type == advanceTypeLostTechnique;

  /// The type the rank and title math credits this row as: a lost technique
  /// was paid for as a technique, so its XP keeps counting where it sat.
  String get creditType => isLostTechnique ? advanceTypeTechnique : type;
  bool get onCurriculumTrack => track == trackCurriculum;
  bool get onTitleTrack => track == trackTitle;
  bool get isFree => !onCurriculumTrack && !onTitleTrack;

  Advance copy() => Advance(type: type, name: name, track: track, cost: cost);

  Advance.fromJson(Map<String, dynamic> json)
      : type = json['type'] ?? advanceTypeSkill,
        name = json['name'] ?? '',
        track = json['track'] ?? trackCurriculum,
        cost = json['cost'] ?? 0;

  Map<String, dynamic> toJson() => {
        'type': type,
        'name': name,
        'track': track,
        'cost': cost,
      };
}
