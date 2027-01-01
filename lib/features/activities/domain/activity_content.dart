import '../../content/domain/learning_item.dart';
import 'face.dart';

class AnimalHome {
  const AnimalHome(this.animal, this.emoji, this.home, this.kind);
  final Say animal;
  final String emoji;
  final Say home;
  final HomeKind kind;
}

/// The pictures and words the rounds are built from.
class ActivityContent {
  const ActivityContent({
    required this.sets,
    required this.coloredObjects,
    required this.shadows,
    required this.homes,
    required this.scenes,
    required this.numberName,
  });

  final List<LearningSet> sets;

  /// A colour's item id, and things that are that colour.
  final Map<String, List<(Say, String)>> coloredObjects;

  /// Item ids whose outlines are easy to tell apart.
  final List<String> shadows;
  final List<AnimalHome> homes;

  /// Item ids that make good jigsaw pictures.
  final List<String> scenes;
  final Say Function(int) numberName;

  List<LearningItem> itemsOf(LearningCategory category) => [
    for (final set in sets)
      if (set.category == category) ...set.items,
  ];

  LearningItem item(String id) =>
      sets.expand((set) => set.items).firstWhere((item) => item.id == id);
}
