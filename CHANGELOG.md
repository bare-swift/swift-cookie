# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Changed
- Minimum toolchain raised to Swift 6.4 (`swift-tools-version: 6.4`), per [RFC-0044](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0044-swift-6.4-toolchain-floor.md). CI now builds and tests on Swift 6.4 on macOS and Linux. No source or API changes.

## [0.2.0] - 2026-05-10

### Added
- `Cookie.expiresAt: Time.Calendar?` — typed view over the raw `expires` string. Parses the IMF-fixdate text via `Time.RFC1123`. Returns `nil` if `expires` is unset or doesn't parse.
- `Cookie.expiresInstant: Time.Instant?` — typed view returning a UTC `Time.Instant`.
- `Cookie.init(name:value:domain:path:expiresAt:maxAge:secure:httpOnly:sameSite:)` — convenience initializer that takes a `Time.Instant` and stores it as canonical IMF-fixdate in `expires`.
- 6 new tests covering canonical-form parsing, missing-Expires handling, malformed text returning `nil`, and Instant → Cookie → header → re-parsed Instant round-trip.

### Dependencies
- New: `swift-time` 0.1.0 — for the `Time.Calendar` and `Time.Instant` types used by the typed accessors.

### Migration
- Additive only. The `expires: String?` raw field still round-trips for non-canonical inputs (asctime, RFC 850 — both unsupported by `Time.RFC1123` in v0.2). Consumers receiving non-canonical inputs see `nil` from the typed getters and can fall back to the raw string.

## [0.1.0] - 2026-05-09

### Added
- `Cookie` value type (Sendable, Equatable, Hashable) with `name`, `value`, `domain`, `path`, `expires`, `maxAge`, `secure`, `httpOnly`, and `sameSite` attributes.
- `Cookie.parseSetCookie(_:) throws(CookieError)` — RFC 6265 § 4.1.1 parser.
- `Cookie.parseCookieHeader(_:) throws(CookieError)` — RFC 6265 § 4.2.1 parser for request headers (multiple cookie-pairs).
- `Cookie.setCookieHeader()` and static `Cookie.cookieHeader(_:)` round-trip serializers.
- `Cookie.SameSite` enum (`.strict`, `.lax`, `.none`); raw values match RFC 6265bis tokens.
- `CookieError` typed-throws enum (`empty`, `missingNameValue`, `malformedAttribute`, `invalidMaxAge`).
- Per RFC 6265: leading `.` is stripped from `Domain`; case-insensitive attribute names; signed `Max-Age` (negative is allowed for pre-expired cookies); unknown extension-av attributes are ignored.

### Dependencies
- None at runtime. Foundation-free.

### Limitations (out of scope for v0.1)
- `Expires` *date parsing*. Preserved as a raw header string; a Foundation-free date type lands later in the ecosystem.
- RFC 6265bis edge cases — `__Host-` / `__Secure-` prefix validation, partitioned-cookie attributes, exact host-only-flag derivation.
- Cookie *jar* / store semantics (storage, eviction, domain-matching, path-matching). This package handles the wire format only.
