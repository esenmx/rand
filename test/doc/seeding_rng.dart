import 'package:rand/rand.dart';

// #region rng
import 'dart:math';

void main() {
  Rand.useRng(Random(42)); // any Random instance
  Rand.seed(42); // useRng(Random(42)), and Rand.currentSeed == 42
  Rand.useRng(Random.secure()); // global swap to a CSPRNG; clears currentSeed

  // One callback with its own seed; the global stream is untouched.
  final user = Rand.withSeed(7, () => (Rand.fullName(), Rand.email()));

  // An independent stream with the same non-crypto API.
  final gen = RandGen(Random(1));
  final name = gen.fullName();

  // One secure draw; the global RNG and currentSeed stay untouched.
  final picks = RandGen(Random.secure()).sample(['a', 'b', 'c'], count: 2);
}
// #endregion
