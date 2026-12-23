# Changelog

## 6.0.3 - 2026-12-23

### Fixed

- The `rand-test-data` agent skill links to `example/recipes.dart` on GitHub,
  so the link works when the skill is installed on its own.

## 6.0.2 - 2026-12-12

### Changed

- Requires Dart 3.14 (was 3.13).

### Fixed

- `doc/generators.md` no longer says crypto methods throw under
  `dart test -p node`: they run there with `package:test` 1.34.0 or newer on
  Node.js 19 or newer, and still throw in dart2js output run directly on Node.

## 6.0.1 - 2026-11-27

### Changed

- Shortened the README, moved detailed guides into `doc/`, and added a
  lossless animated demo (`doc/demo.webp`).

## 6.0.0 - 2026-11-26

### Breaking

- BREAKING: `Rand.duration` and `Rand.dateTime` draw `min + floor(t * span)`
  instead of interpolating absolute microseconds through doubles, so seeded
  values with a nonzero `min` can change (the pinned 2020..2025 `dateTime` moved
  by 1 µs). A `min` of zero, including the default `dateTime` range, keeps its
  values, and each call still takes one draw, so later draws do not shift.
- BREAKING: compiled to JavaScript, where ints are doubles, `Rand.integer`,
  `Rand.duration` and `Rand.dateTime` throw `ArgumentError` for a bound beyond
  ±(2^53 - 1), in microseconds for time (about 1685..2255 for `dateTime`). They
  used to round: `integer(min: 2^53, max: 2^53 + 4)` returned `max` in 25 % of
  draws, and an 8 µs `dateTime` range in year 3000 returned `max` or later in
  32 %.
- BREAKING: `RandGen.seeded` requires its seed, as its name says. Replace
  `RandGen.seeded()` with `RandGen(Random())`.
- BREAKING: `Rand.subset` builds its result with `from.toSet()`, so it keeps the
  source's runtime element type (a subset of an `<int>{}` typed as `Set<num>`
  now rejects a `double`) and its iteration order (seeded picks from a sorted or
  hash set come out in source order; set literals keep theirs).

### Changed

- The agent skill is one shorter `SKILL.md` with every recipe and no repeated
  rows. It now notes the JavaScript integer bounds and the `subset` contract.

### Fixed

- `duration` and `dateTime` are uniform over narrow ranges at any distance from
  zero. A 2 µs range from 2026 split 40/60, a 3 µs range in year 3000 never
  returned its middle value, and a 1000 µs `duration` range starting at 10^8
  days returned 2 distinct values. Spans above 2^53 µs still resolve coarser
  than 1 µs: one draw carries 53 random bits.
- `subset` keeps the equality of its source set. Three equal objects in a
  `Set.identity()` came back as a one-element set.
- `fullName` throws `StateError` when the RNG cannot produce an unused name,
  instead of looping forever on a stub `Random`.
- `uuidV7` and `ulid` name the rejected `time` in UTC in their `ArgumentError`,
  instead of `Instance of 'DateTime'`.

## 5.0.1 - 2026-10-16

### Fixed

- `Rand.sample` documentation: the example weights are now `[1, 10, 89]`, so the
  quoted 1%, 10% and 89% odds are exact.

### Changed

- The README opens with what the package does, why to use it and a short
  example. Every Dart sample in the README and the agent skill is analyzed with
  the package's lints and fits pub.dev without scrolling sideways.

## 5.0.0 - 2026-10-15

### Breaking

- `CssColors.isDark` is now a direct getter on `CssColors` (removes the
  `CssColorsX` extension).
- `Rand.integer` is half-open, `[min, max)`, like `Random.nextInt` and the other
  range methods (was inclusive on both ends). The default range is unchanged
  (`[0, 2^31)`) and the maximum span is now `2^32`.
- `Rand.float()` defaults to `[0, 1)`, like `Random.nextDouble` (was
  `[0, double.maxFinite)`). A `min` above 1 without a `max` now throws
  `ArgumentError`.
- `Rand.integer`, `Rand.float`, `Rand.duration` and `Rand.dateTime` throw
  `ArgumentError` on an empty range (`min >= max`), like `Random.nextInt(0)`,
  instead of returning `min` without a draw. `float` compares its bounds as
  doubles, so two distinct `int` bounds that round to the same `double` (above
  2^53) also throw. `dateTime(min: t)` needs `t` before 2038-01-01, and
  `dateTime(max: t)` needs `t` after 1970-01-01. Reverses a 4.3.0 decision.
- `Rand.otp` is renamed `Rand.digits` (same output). The old name suggested a
  one-time-code primitive, but the digits come from the seedable RNG.
- `Rand.nullable` takes its chance as a named parameter:
  `Rand.nullable(value, nullChance: 90)`. The positional form read like
  `boolean`'s chance with the opposite meaning.
- `Rand.uuidV7` and `Rand.ulid` require `time`. Defaulting to `DateTime.now()`
  made a seeded ID change on every run; pass a fixed instant for snapshot-stable
  IDs or `DateTime.now()` for a live clock.
- `Rand.sample` requires `weights.length == from.length` (extra weights were
  ignored, hiding a weights list that drifted out of line with `from`), and
  throws `StateError` for an empty `from` with a positive `count` (returned
  `[]`, unlike `element`). Weights are validated before the empty-pool check.
  Reverses two 4.3.0 decisions.
- `Rand.nonce` rejects a `length` below 1, like `hex`, `base64` and `digits`
  (`nonce(length: 0)` returned an empty token). Reverses a 4.3.0 decision.
- `Rand.sentence(count: 0)` returns `''` (threw), like `words`, `paragraph` and
  `article`: counts accept 0, single-token generators need at least 1.
- One parameter style across the API: the value or collection a call works on
  stays positional, and every option (count, length, precision, chance, bounds,
  weights) is named. Seeded output is unchanged. Migrate (same on `RandGen`):
  - `boolean(90)` → `boolean(trueChance: 90)`, like
    `nullable(value, nullChance: 90)`.
  - `latitude(2)` / `longitude(2)` → `latitude(precision: 2)` /
    `longitude(precision: 2)`, like `geoPoint`.
  - `sentence(2)` / `paragraph(2)` / `article(2)` → `sentence(count: 2)` etc.,
    like `words`.
  - `bytes(32)` → `bytes(length: 32)`, like `nonce`, `hex` and `digits`.
  - `dateTime(a, b)` → `dateTime(min: a, max: b)`, like `integer`, `float` and
    `duration`; `dateTime(null, b)` → `dateTime(max: b)`. Error messages name
    `min` / `max`.
  - `sample(from: list, count: n)` → `sample(list, count: n)`, like `element`,
    `shuffled` and `subset`.
  - `subSet(set, n)` → `subset(set, count: n)` (Dart naming).
- The top-level `base62` constant is now `Rand.base62Alphabet`, so a `base62` in
  your own code no longer collides with the package's.
- Seeded output changes for `integer` calls with an explicit `max` (each draw is
  now `nextInt(max - min)`) and for `float()` / `float(min: …)` without a `max`.
  Other seeded output is unchanged, including methods that draw bounded integers
  internally (`semver`, `email`, `ipv4`, and the default lengths of `words`,
  `paragraph`, `article`) and bare `integer()`.

### Added

- `RandGen.seeded([seed])` — convenience constructor for `RandGen(Random(seed))`
  without importing `dart:math`.

### Changed

- `Rand.semver` validates `maxMajor`, `maxMinor`, and `maxPatch` upfront (naming
  the offending parameter) before drawing from the RNG.
- `Rand.slug` validates `wordCount` upfront (naming `'wordCount'`) before
  drawing from the RNG.
- `Rand.email` throws `ArgumentError` naming `'domain'` when `domain` is empty
  or contains `'@'`.
- `Rand.sample` validates `weights` even when `count == 0` (when `from` is
  non-empty).
- `Rand.digits`, `Rand.sentence`, `Rand.slug`, `Rand.hex`, `Rand.password`,
  `Rand.base64`, and `Rand.sample` populate `ArgumentError.name` on invalid
  arguments.
- `Rand.dateTime` reversed-range error messages format timestamps in UTC
  (`toUtc()`).
- The `sample` and `useRng` docs recommend `RandGen(Random.secure())` for a
  one-off secure draw instead of swapping the global RNG, which also clears
  `currentSeed`.

### Fixed

- `Rand.mapValue` no longer performs a secondary `from[key]` lookup, fixing
  throws on maps with `double.nan` keys and ensuring `Rand.mapValue({})` /
  `Rand.mapEntry({})` report their own method names in `StateError`.

## 4.3.0 - 2026-10-04

### Added

- `RandGen` — the non-cryptographic API as an instance over your own `Random`:
  `RandGen(Random(1)).fullName()`. Independent instances are independent
  streams.
- `Rand.withSeed(seed, body)` — runs `body` with every non-cryptographic
  `Rand.*` call drawing from `Random(seed)`. Zone-scoped: follows async
  continuations, nests, and never touches the global RNG.
- `Rand.seed()` without a value picks a random seed; `Rand.currentSeed` reports
  it
  (`setUp(() { Rand.seed(); printOnFailure('Rand seed: ${Rand.currentSeed}'); })`).
- Seedable test IDs: `Rand.uuidV4()`, `Rand.uuidV7({time})`, `Rand.ulid({time})`
  (also on `RandGen`). Drawn from the non-cryptographic RNG, so reproducible
  under `seed`/`withSeed`; `time` defaults to now; not monotonic within a
  millisecond. Production IDs → `package:uuid`.

### Changed

- Requires Dart 3.13 / Flutter 3.47 (was Dart `>=3.0.0`).
- `sample` throws `ArgumentError` naming `weights` for negative weights,
  all-zero weights, or weights summing past 2^32 (was a silent skew or an
  unnamed error).
- Seeded `charCode` sequences change (now uniform over base62).
- Seeded default `email` domains change: `test.com`, `demo.dev`, `sample.app`,
  `fake.io` became `acme.test`, `demo.test`, `sample.test`, `fake.test`.
- `paragraph`/`article` text changes: sentences are joined by `" "` (single
  periods).
- Seeded `fullName` output changes wherever a middle or last name would have
  repeated an earlier part: a fresh name is drawn instead, which also shifts
  every later draw from that seeded stream.
- Negative counts and lengths throw `ArgumentError` naming the parameter:
  `words`, `paragraph`, `article`, `subSet`, `sample`, `bytes`, `nonce`. A count
  or length of 0 still returns an empty result.
- `duration` and `dateTime` throw `ArgumentError` on reversed ranges, including
  `dateTime(start)` with `start` after 2038-01-01 and no `end` (was a silently
  reversed range).
- `latitude`, `longitude` and `geoPoint` throw `RangeError` outside precision
  0..15.
- NaN `boolean`/`nullable` chances and non-finite `float` bounds throw
  `ArgumentError`; chance errors name `trueChance` or `nullChance` (a bad
  `nullable` chance used to report `trueChance`).
- Seeded `duration` and `dateTime` values change: negative and pre-1970 ranges
  are floored (were truncated toward zero), and a draw that rounded up to `max`
  on a positive range now returns `max` − 1 µs.
- Seeded `float` draws that rounded to exactly `max` on a narrow range now
  return `min`.
- `integer` span errors are a plain `ArgumentError` naming `max` (was a
  `RangeError` naming `difference`), so `on RangeError` handlers no longer catch
  them.
- `float`, `duration` and `dateTime` no longer consume a draw when `min == max`,
  so later draws from a seeded stream that makes such calls shift.
- Agent skill directory renamed `skills/dart-rand` → `skills/rand-test-data`
  (installable with `dart run skills@ get --package rand --all`).

### Fixed

- `sample` with `weights` longer than `from` no longer throws `RangeError`; the
  extra weights are ignored, as documented.
- `sample` with an empty `from` returns a growable list.
- `nonce`, `secureCharCode` and `charCode` are uniform over base62. Digits were
  33 % of characters instead of 16 %, so a 16-char nonce had 78.5 bits of
  min-entropy instead of ~95.
- Default `email` domains are all RFC 2606 reserved; `test.com`, `demo.dev`,
  `sample.app` and `fake.io` are real domains.
- `paragraph` and `article` no longer emit `..` between sentences.
- `fullName` never repeats a name within one result.
- Non-cryptographic methods no longer create `Random.secure()`, so they work
  where it is unavailable (e.g. `dart test -p node`).
- Half-open `[min, max)` holds for every `duration` and `dateTime` range.
  Truncation toward zero could return `max` and never `min` on negative and
  pre-1970 ranges, and rounding could return `max` on narrow positive ones (a 1
  µs range returned `max` in ~14 % of draws).
- `float` returns exactly `min` when `min == max` (could be off by one ulp).
- `float` never returns `max`. On narrow ranges the interpolation could round to
  exactly `max` (adjacent doubles: a quarter to three quarters of draws).
- `integer` accepts spans up to 2^32 − 1 (was 2^31 − 1).
- `bytes` draws 4 bytes per CSPRNG call.
- `dateTime`'s documented default end is 2038-01-01 (was documented as
  2038-01-19).
- The agent skill's networking snippet compiles (named arguments, not set
  literals).
- README: corpus size (167 unique words, not 1023), the `subSet` pitfall (a list
  literal is a compile error), example values, and the reason to seed in `setUp`
  corrected.

### Removed

- `SECURITY.md` (no private vulnerability-report channel; the crypto-scope
  guidance is in the README).

## 4.2.0

**Multi-sentence lorem.** No breaking changes.

### Added

- **Text** — `Rand.sentence([count])` accepts an optional count and returns that
  many unique sentences joined by `" "`, drawn via `subSet` from the
  856-sentence corpus. `Rand.sentence()` is unchanged. Throws `ArgumentError`
  below 1, `RangeError` above the corpus size — unlike `paragraph(count)`, which
  allows repeats.

## 4.1.1

**Performance optimizations and bug fixes.**

### Fixed

- **Correctness** — Fixed `Rand.boolean()` to respect double-precision
  probabilities instead of rounding.
- **Correctness** — Fixed `Rand.dateTime()` to correctly return a UTC `DateTime`
  representation as documented.
- **Correctness** — Guaranteed representation of all enabled character sets in
  `Rand.password()`.
- **Correctness** — Fixed potential double overflow in boundary calculations.
- **Performance** — Removed expensive string format/parsing roundtrips in
  latitude/longitude calculations.
- **Performance** — Optimized `Rand.subSet()` set traversal complexity using
  Fisher-Yates list partition.
- **Performance** — Library-level caching for CSS colors and unique words to
  avoid dynamic allocations and repeated lazy filtering.
- **Performance** & **Memory** — Single-pass buffer allocation using
  `Uint16List` and direct `Uint8List` populations in cryptographic and
  networking primitives.
- **Optimization** — Converted all data corpus variables to `const` lists.

## 4.1.0

**Identity & networking test data.** 12 new primitives, no breaking changes.

### Added

- **Networking** — `Rand.email({domain})`, `Rand.ipv4()`, `Rand.ipv6()`,
  `Rand.mac({separator})`, `Rand.hex({length})`. `email` defaults to RFC 2606
  example/test TLDs (`example.com`, `test.com`, etc.) — fixture-safe. `ipv6` is
  returned in full uncompressed form so length is stable. `hex` is
  general-purpose lowercase hex (git SHAs at `length: 40`, ETags, etc.) and
  reproducible under `Rand.seed`.
- **String synthesis** — `Rand.semver({maxMajor, maxMinor, maxPatch})` (no
  pre-release suffix), `Rand.otp({length})` (zero-padded decimal digits),
  `Rand.slug({wordCount, separator})` (unique lorem words),
  `Rand.base64({byteLength})` (crypto-secure parallel to `nonce`).
- **Collection ergonomics** — `Rand.enumValue<T extends Enum>(values)`
  (type-safe wrapper over `element` for enums) and `Rand.shuffled<T>(list)`
  (non-mutating copy + shuffle; distinct from `sample`/`subSet`).
- **Geo** — `Rand.geoPoint({precision})` returns a named record
  `({double lat, double lng})` composing `latitude` + `longitude`.
- New mixin `_Networking` under `lib/src/_networking.dart`.
- Example app (`example/main.dart`) gains Networking section and uses the new
  methods in Geo, Collections, and Cryptographic sections.

### Changed

- README adds a Networking section and extends Collections with `enumValue` /
  `shuffled` rows. SKILL.md description and "Picking the right call" table
  updated to cover the new methods.

## 4.0.0

**Breaking — major overhaul.**

Bundles bug fixes, modern Dart conventions, mixin-based internal layout, and an
LLM-focused polish pass matching `fluiver` and `collection_notifiers`. Ships a
description-triggered LLM skill at `skills/dart-rand/SKILL.md` (folder named
`dart-rand` to avoid colliding with other languages' `rand` namespaces).

### Breaking

| v3.x | v4.0 |
| --- | --- |
| `CSSColors` (enum) | `CssColors` — modern Dart PascalCase |
| `c.color` (int field) | `c.argb` — clarifies it's a 32-bit ARGB packed int |
| `c.isDark` (stored field) | `c.isDark` (computed via `CssColorsX` extension, YIQ luminance) |
| `Rand.bytes(32, true)` / `Rand.bytes(32, secure: true)` | `Rand.bytes(32)` — always secure |
| `Rand.nonce(secure: true)` | `Rand.nonce()` — always secure |
| `Rand.subSet([1, 2, 2], 2)` | `Rand.subSet({1, 2}, 2)` — `Set<T>` only |
| `Rand.sample(..., secure: true)` | `Rand.useRng(Random.secure()); Rand.sample(...)` |
| `Rand.element([])` → `RangeError` | `Rand.element([])` → `StateError` |

### Fixed

- `Rand.nonce()` now returns a true base62 string. The v3 implementation used
  `Random.secure().nextInt(256)` and produced arbitrary byte codepoints
  including control characters and surrogates despite documentation saying
  "base62 string."
- `Rand.duration` and `Rand.dateTime` dartdoc now spells out the half-open
  `[min, max)` upper bound. Tests for both methods previously asserted
  `inMicroseconds > min` strictly; the underlying `_lerp` returns exactly `min`
  when `nextDouble()` returns 0, so the strict comparison was a flake waiting to
  happen. Both tests now use `>=`.
- `Rand.element(Iterable)` on an empty input now throws
  `StateError('Rand.element: cannot draw from empty iterable')` instead of the
  cryptic `RangeError: 0`. `Rand.mapKey({})` / `Rand.mapValue({})` /
  `Rand.mapEntry({})` get the same treatment.
- `base62` constant is no longer marked `@visibleForTesting` — it's a real
  public constant, exported as such.

### Added

- `Rand.useRng(Random rng)` — replaces the global non-cryptographic RNG.
  `Rand.seed(value)` is now a shortcut for `useRng(Random(value))`.
- `CssColors implements Comparable<CssColors>` — sort by named-color order.
- `CssColorsX` extension exposing `isDark` as a computed getter (YIQ luminance
  from `argb`). Replaces the hand-curated `isDark` field. Some borderline colors
  may flip classification vs v3.
- `skills/dart-rand/SKILL.md` — tool-agnostic LLM skill. Description-triggered
  (activates only when the user's task matches its scope), so it stays out of
  the way for unrelated work. Folder named `dart-rand` to avoid colliding with
  other languages' `rand` namespaces. Vendor to `~/.claude/skills/dart-rand/` or
  `.claude/skills/dart-rand/`.
- GitHub Actions CI (format, analyze, test on stable+beta matrix, coverage,
  pana, example analyze) and tag-triggered OIDC publish workflow.
- `SECURITY.md` with a scope-of-security statement and private
  vulnerability-reporting flow.
- `makefile`, `codecov.yml`, PR template, bug/feature issue templates,
  dependabot config.
- `pubspec.yaml` declares `platforms:` (android, ios, linux, macos, web,
  windows) and `documentation:` URL.
- Heavy dartdoc on every public `Rand.*` method with fenced examples, range
  notation (`[min, max]` inclusive vs `[min, max)` half-open spelled out),
  `Throws` clauses, and `See also:` cross-references.
- Test coverage for seed reproducibility, `useRng` equivalence, distribution
  uniformity, and crypto-methods-ignore-seed invariants.

### Changed

- File layout: `lib/rand.dart` is now the class shell with 32 static delegators
  and the heavy dartdoc. Real implementation lives in per-category mixins under
  `lib/src/_*.dart` (`_Booleans`, `_Numbers`, `_Crypto`, `_Time`,
  `_Collections`, `_Sampling`, `_Text`, `_Identity`, `_Colors`). `_RandImpl`
  composes them and holds `rng` + `secureRng` fields.
- README rewritten — no emoji, code-heavy, ~250 lines. Adds "What it's for" and
  "What it isn't" framing and a `Color(c.argb)` Flutter-usage note.
- `topics:` — drop `faker` (misleading), add `fixtures`.
- `analysis_options.yaml` — comment explains why `lib/data/*.dart` is excluded
  (static corpora, no actionable lint signal, faster analyzer).

### Removed

- `meta` dependency — no longer needed after dropping `@visibleForTesting`.
- `example/.metadata` — stray Flutter project artifact from a reverted Flutter
  conversion (commit `7ccb947`).
- `secure:` parameter on `Rand.bytes`, `Rand.nonce`, and `Rand.sample`. The
  first two are now always secure; for a secure `sample`, switch the global RNG
  first via `Rand.useRng(Random.secure())`.

## 3.1.0

- `duration()` now uses named parameters: `duration(max:, min:)`
- `nullable()` parameter renamed: `probability` → `nullChance`
- `boolean()` parameter renamed: `probability` → `trueChance`
- Removed `id()` — use `nonce()` (now has default length of 16)
- `latitude()` / `longitude()` now use decimal places (not significant figures)

## 3.0.2

- Not documented.

## 3.0.1

- `integer()` and `float()` now use named parameters (`min:`, `max:`)
- `sample()` replaces `weightedRandomizedArray()`
- `charCode()` and `secureCharCode()` replace `char()` and `charSecure()`
- Removed `dateTimeYear()` — use `dateTime(DateTime(year1), DateTime(year2))`
- Collection params renamed to `from`
- Password params: `lowercase`, `uppercase`, `digits`, `symbols`
- `color()`, `colorDark()`, `colorLight()` for CSS colors
- `CSSColors` enum with 148 named colors
- `ArgumentError` exceptions instead of assertions
- Comprehensive tests with `checks` package

## 3.0.0

- Not documented.

## 2.0.3

- Updated dependencies

## 2.0.2+2

- Not documented.

## 2.0.2+1

- Not documented.

## 2.0.2

- Fixed `boolean()` regression
- Fixed max int for web

## 2.0.1

- Fixed `nullable()` default value

## 2.0.0

- Removed `documentId`, `uid` — use `id()`
- Renamed `mayBeNull` → `nullable`
- Added `alias`, `firstName`, `lastName`, `city`, `latitude`, `longitude`

## 1.0.3

- Not documented.

## 1.0.2

- Not documented.

## 1.0.1

- Not documented.

## 1.0.0

- Initial release
