# swift-cookie

RFC 6265 `Cookie` and `Set-Cookie` parser/serializer — Sendable, Foundation-free.

Part of the [bare-swift](https://github.com/bare-swift) ecosystem.

## Install

Add to your `Package.swift`:

```swift
.package(url: "https://github.com/bare-swift/swift-cookie.git", from: "0.1.0")
```

Then depend on the `Cookie` product:

```swift
.product(name: "Cookie", package: "swift-cookie")
```

## Usage

```swift
import Cookie

// Parse a Set-Cookie response header
let c = try Cookie.parseSetCookie(
    "sid=abc123; Domain=example.com; Path=/; Max-Age=3600; Secure; HttpOnly; SameSite=Lax"
)
c.domain     // "example.com"
c.maxAge     // 3600
c.sameSite   // .lax

// Round-trip back to the wire
c.setCookieHeader()

// Parse a Cookie request header (multiple cookies)
let cookies = try Cookie.parseCookieHeader("sid=abc123; theme=dark")
Cookie.cookieHeader(cookies)  // "sid=abc123; theme=dark"
```

## Scope

`swift-cookie` ships v0.1 with:

- `Cookie` value type (Sendable, Equatable, Hashable) with `name`, `value`, `domain`, `path`, `expires`, `maxAge`, `secure`, `httpOnly`, and `sameSite` attributes.
- `Cookie.parseSetCookie(_:)` — RFC 6265 § 4.1.1 parser, including DQUOTE-wrapped values, leading-dot domain stripping, signed Max-Age, case-insensitive attribute names, and unknown extension-av tolerance.
- `Cookie.parseCookieHeader(_:)` — RFC 6265 § 4.2.1 parser for request headers (multiple cookie-pairs).
- `Cookie.setCookieHeader()` and `Cookie.cookieHeader(_:)` round-trip serializers.
- `Cookie.SameSite` enum (`.strict`, `.lax`, `.none`).
- `CookieError` typed-throws enum.

Out of scope for v0.1 (deferred to v0.2):

- `Expires` date *parsing*. The attribute is preserved as a raw string today; a Foundation-free date type lands later in the ecosystem.
- RFC 6265bis (the in-progress update) edge cases — `__Host-` / `__Secure-` prefix validation, partitioned-cookie attributes, exact host-only-flag derivation.
- Cookie *jar* / store semantics (storage, eviction, domain-matching, path-matching). This package handles the wire format only.

## Documentation

Full DocC documentation: <https://bare-swift.github.io/swift-cookie/>

## Source

No upstream Rust crate; this is a native bare-swift package implementing the IETF spec directly.

## License

Apache 2.0 with LLVM exception. See [LICENSE](./LICENSE) and [NOTICE](./NOTICE).
