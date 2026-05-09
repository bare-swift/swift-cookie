# ``Cookie``

RFC 6265 Cookie/Set-Cookie parser and serializer — Sendable, Foundation-free.

## Overview

`Cookie` parses both header forms — `Set-Cookie` (single cookie with
attributes) and `Cookie` (multiple `name=value` pairs) — into the
`Cookie` value type and serializes them back. Attribute names are
matched case-insensitively per RFC 6265; SameSite values are normalized
to the `SameSite` enum.

The `expires` attribute is preserved as the raw header string. Date
parsing is intentionally deferred to v0.2 so the package stays
Foundation-free; the spec's date grammar (RFC 1123 / sane-asctime /
two-digit asctime) is its own can of worms and can land alongside a
proper bare-swift date type.

```swift
import Cookie

let c = try Cookie.parseSetCookie(
    "sid=abc123; Domain=example.com; Path=/; Max-Age=3600; Secure; HttpOnly; SameSite=Lax"
)
c.name        // "sid"
c.value       // "abc123"
c.domain      // "example.com"
c.maxAge      // 3600
c.secure      // true
c.sameSite    // .lax
c.setCookieHeader()  // round-trips back

let cookies = try Cookie.parseCookieHeader("sid=abc123; theme=dark")
Cookie.cookieHeader(cookies)  // "sid=abc123; theme=dark"
```

## Topics

### Essentials

- ``Cookie``
- ``CookieError``
