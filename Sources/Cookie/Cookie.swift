// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// An HTTP cookie per RFC 6265 § 4.1 / § 4.2.
///
/// `Cookie` is a value type carrying the cookie's `name`, `value`, and the
/// optional attributes from `Set-Cookie`. The `expires` attribute is kept
/// as the raw header string — date parsing belongs in v0.2 once a
/// Foundation-free date type lands in the ecosystem. `maxAge` is parsed
/// to seconds; the spec allows negative values to indicate
/// already-expired cookies, so it is `Int64`, not `UInt64`.
public struct Cookie: Sendable, Equatable, Hashable {
    public var name: String
    public var value: String
    public var domain: String?
    public var path: String?
    public var expires: String?
    public var maxAge: Int64?
    public var secure: Bool
    public var httpOnly: Bool
    public var sameSite: SameSite?

    /// `SameSite` attribute values per the RFC 6265bis draft. The enum's
    /// raw value matches the Set-Cookie token form.
    public enum SameSite: String, Sendable, Equatable, Hashable {
        case strict = "Strict"
        case lax = "Lax"
        case none = "None"
    }

    public init(
        name: String,
        value: String,
        domain: String? = nil,
        path: String? = nil,
        expires: String? = nil,
        maxAge: Int64? = nil,
        secure: Bool = false,
        httpOnly: Bool = false,
        sameSite: SameSite? = nil
    ) {
        self.name = name
        self.value = value
        self.domain = domain
        self.path = path
        self.expires = expires
        self.maxAge = maxAge
        self.secure = secure
        self.httpOnly = httpOnly
        self.sameSite = sameSite
    }

    /// Parse a single `Set-Cookie:` response header value.
    public static func parseSetCookie(_ header: String) throws(CookieError) -> Cookie {
        try Parser.parseSetCookie(header)
    }

    /// Parse a `Cookie:` request header value (one or more `name=value` pairs).
    public static func parseCookieHeader(_ header: String) throws(CookieError) -> [Cookie] {
        try Parser.parseCookieHeader(header)
    }

    /// Round-trip back to `Set-Cookie` response header form.
    public func setCookieHeader() -> String {
        Serializer.setCookieHeader(self)
    }

    /// Render a list of cookies as a `Cookie` request header value.
    public static func cookieHeader(_ cookies: [Cookie]) -> String {
        Serializer.cookieHeader(cookies)
    }
}
