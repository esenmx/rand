import 'package:rand/rand.dart';

// #region per-test
import 'package:test/test.dart';

void main() {
  setUp(() {
    Rand.seed(); // random seed in [0, 2^32)
    // replay with Rand.seed(n)
    printOnFailure('Rand seed: ${Rand.currentSeed}');
  });
}
// #endregion
