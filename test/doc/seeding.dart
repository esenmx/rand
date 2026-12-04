import 'package:rand/rand.dart';

void seed() {
  // #region seed
  Rand.seed(42);
  Rand.fullName(); // 'Sophia Tran'
  Rand.email(); // 'david88@example.com'
  Rand.ipv4(); // '143.61.48.184'
  Rand.password(); // 12 chars, CSPRNG — not seeded
  Rand.color(); // CssColors.darkKhaki
  Rand.dateTime(); // 1972-02-25 21:42:51.597617Z
  // 10 draws, 'common' 100 times as likely as 'rare'
  Rand.sample(['rare', 'common'], count: 10, weights: [1, 100]);
  // #endregion
}
