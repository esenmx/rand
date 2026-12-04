import 'package:rand/rand.dart';

void networking() {
  // #region networking
  Rand.email(); // 'olivia42@example.com', RFC 2606 domains
  Rand.email(domain: 'mycompany.io');
  Rand.ipv4(); // not filtered for reserved ranges
  Rand.ipv6(); // full form, no `::` collapse
  Rand.mac(separator: '-'); // default ':'
  Rand.hex(); // lowercase, default length 8
  Rand.semver(); // 'major.minor.patch', no pre-release
  Rand.digits(length: 4); // decimal (default 6), leading zeros kept
  Rand.slug(wordCount: 5); // default 3 unique lorem words, '-' joined
  final (:lat, :lng) = Rand.geoPoint();
  Rand.geoPoint(precision: 2); // composes latitude + longitude
  // #endregion
}
