import 'package:rand/rand.dart';

void numbers() {
  // #region numbers
  Rand.integer(); // [0, 2^31)
  Rand.integer(min: 50, max: 100); // 50..99
  Rand.float(); // [0.0, 1.0), like nextDouble
  Rand.float(min: 10, max: 20); // [10.0, 20.0)
  Rand.latitude(); // -90..90, 5 decimal places
  Rand.longitude(precision: 3); // -180..180, 3 decimal places
  Rand.charCode(); // base62 code point (int)
  // #endregion
}

void probability() {
  // #region probability
  Rand.boolean(); // 50% true
  Rand.boolean(trueChance: 90); // 90% true
  Rand.boolean(trueChance: 99.9); // 99.9% true
  Rand.nullable('value'); // 50% null, useful in fixtures
  Rand.nullable('value', nullChance: 90); // 90% null
  // #endregion
}

void text() {
  // #region text
  Rand.word(); // 'lorem'
  Rand.words(count: 5); // 'amet consectetur adipiscing elit sed'
  Rand.words(count: 3, separator: '-');
  Rand.sentence(); // 'Lorem ipsum dolor sit amet.'
  Rand.sentence(count: 3); // 3 unique sentences joined by ' '
  Rand.paragraph(count: 3); // 3 sentences joined by ' '
  Rand.article(count: 5); // 5 paragraphs separated by '\n\n'
  // #endregion
}

void identity() {
  // #region identity
  Rand.firstName(); // 'Olivia'
  Rand.lastName(); // 'Thompson'
  Rand.fullName(); // 'James Michael Wilson' — 0..2 weighted middle names
  Rand.alias(); // 'Achilles'
  Rand.city(); // 'Boston'
  Rand.geoPoint(); // (lat: 42.36011, lng: -71.05891) — named record
  // #endregion
}

void networking() {
  // #region networking
  Rand.email(); // 'olivia42@example.com'
  Rand.email(domain: 'mycompany.io'); // 'james7@mycompany.io'
  Rand.ipv4(); // '203.0.113.42'
  Rand.ipv6(); // '2001:0db8:85a3:0000:0000:8a2e:0370:7334'
  Rand.mac(); // '3a:5f:9c:8e:2d:71'
  Rand.mac(separator: '-'); // '3a-5f-9c-8e-2d-71'
  Rand.hex(length: 40); // git-SHA-shaped opaque hex
  Rand.semver(); // '3.7.42'
  Rand.digits(); // '047215'
  Rand.slug(); // 'lorem-ipsum-dolor'
  // #endregion
}

void ids() {
  // #region ids
  final instant = DateTime.utc(2026, 10, 3, 12, 34, 56, 789);
  Rand.uuidV4(); // '1b9d6bcd-bbfd-4b2d-9b5d-ab8dfbbd4bed'
  Rand.uuidV7(time: instant); // '01a101c2-a895-7…'
  Rand.uuidV7(time: DateTime.now()); // live clock
  Rand.ulid(time: instant); // '01M40W5A4N…', 26 chars
  // #endregion
}

void time() {
  // #region time
  Rand.dateTime(); // [1970-01-01, 2038-01-01) UTC
  Rand.dateTime(min: DateTime.utc(2020), max: DateTime.utc(2025));
  Rand.duration(max: const Duration(days: 30)); // 0 to 30 days
  Rand.duration(min: const Duration(days: 1), max: const Duration(days: 30));
  // #endregion
}

void sample() {
  // #region sample
  // Loot box: weights are relative, so 1 : 10 : 100 is ~0.9% / ~9% / ~90%
  final loot = Rand.sample(
    ['Legendary', 'Rare', 'Common'],
    count: 100,
    weights: [1, 10, 100],
  );

  // Equal probability — drop weights
  final dice = Rand.sample([1, 2, 3, 4, 5, 6], count: 10);
  // #endregion
}

void colors() {
  // #region colors
  final c = Rand.color(); // CssColors.coral
  final name = c.name; // 'coral'
  final argb = c.argb; // 0xFFFF7F50 — ARGB packed int
  final isDark = c.isDark; // computed via YIQ luminance

  Rand.colorDark(); // dark colors only — good for light backgrounds
  Rand.colorLight(); // light colors only — good for dark backgrounds
  // #endregion
}

void tokens() {
  // #region tokens
  Rand.bytes(length: 32); // Uint8List, always Random.secure()
  Rand.nonce(); // 16-char base62, always Random.secure()
  Rand.nonce(length: 32);
  Rand.password(); // 12-char mixed-charset, always Random.secure()
  Rand.password(length: 20, symbols: false);
  Rand.base64(); // 16 bytes encoded, always Random.secure()
  Rand.secureCharCode(); // base62 code point, always Random.secure()

  // The 62 characters nonce, secureCharCode and charCode draw from
  const alphabet = Rand.base62Alphabet; // 0-9, then A-Z, then a-z
  // #endregion
}
