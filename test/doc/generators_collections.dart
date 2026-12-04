import 'package:rand/rand.dart';

// #region collections
enum Status { active, suspended, deleted }

final fruits = ['apple', 'orange', 'lemon', 'grape', 'kiwi'];
final scores = {'Alice': 95, 'Bob': 87};

void main() {
  Rand.element(fruits); // 'orange'
  Rand.enumValue(Status.values); // Status.suspended — typed enum draw
  Rand.subset({1, 2, 3, 4, 5}, count: 3); // {2, 5, 1} — unique elements
  Rand.shuffled(fruits); // ['kiwi', 'grape', 'apple', ...] — copy
  Rand.mapKey(scores); // 'Bob'
  Rand.mapValue(scores); // 95
  Rand.mapEntry(scores); // MapEntry('Alice', 95)
}
// #endregion
