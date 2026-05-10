// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import Time

/// Typed accessors for the `Expires` cookie attribute, wired through
/// swift-time's RFC 1123 parser. The raw `expires: String?` field is
/// preserved on the ``Cookie`` value type for round-trip fidelity; these
/// getters layer the typed view on top.
///
/// Per RFC 7231 § 7.1.1.1, HTTP date headers (including
/// `Set-Cookie: Expires=`) use IMF-fixdate — the canonical RFC 1123 form
/// `Wed, 09 Jun 2026 10:18:14 GMT`. Cookie producers in the wild may emit
/// looser variants (asctime, RFC 850); this v0.2 supports only the
/// canonical form. Consumers receiving non-canonical inputs see `nil`
/// from `expiresAt` / `expiresInstant` and can fall back to the raw
/// `expires` string.
extension Cookie {
    /// Parse the `expires` raw string as IMF-fixdate and return the
    /// resulting `Time.Calendar`. Returns `nil` if `expires` is `nil`
    /// or if the text doesn't parse.
    public var expiresAt: Time.Calendar? {
        guard let s = expires else { return nil }
        return try? Time.RFC1123.parse(s)
    }

    /// Parse the `expires` raw string as IMF-fixdate and return a UTC
    /// `Time.Instant`. Returns `nil` if `expires` is `nil` or unparseable.
    public var expiresInstant: Time.Instant? {
        guard let cal = expiresAt else { return nil }
        return try? cal.toInstant()
    }

    /// Build a `Cookie` whose `expires` field carries the canonical
    /// IMF-fixdate serialization of `instant` (via `Time.RFC1123`).
    public init(
        name: String,
        value: String,
        domain: String? = nil,
        path: String? = nil,
        expiresAt instant: Time.Instant,
        maxAge: Int64? = nil,
        secure: Bool = false,
        httpOnly: Bool = false,
        sameSite: SameSite? = nil
    ) {
        let cal = Time.Calendar.from(instant, offsetSeconds: 0)
        self.init(
            name: name,
            value: value,
            domain: domain,
            path: path,
            expires: Time.RFC1123.serialize(cal),
            maxAge: maxAge,
            secure: secure,
            httpOnly: httpOnly,
            sameSite: sameSite
        )
    }
}
