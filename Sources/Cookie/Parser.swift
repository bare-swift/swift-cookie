// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// RFC 6265 cookie parser.
///
/// Implements two grammars:
///
/// - § 4.1.1 (`Set-Cookie` response value): one cookie-pair plus optional
///   attributes separated by `;` (Expires, Max-Age, Domain, Path, Secure,
///   HttpOnly, SameSite).
/// - § 4.2.1 (`Cookie` request value): one or more cookie-pairs separated
///   by `;`.
enum Parser {
    static func parseSetCookie(_ input: String) throws(CookieError) -> Cookie {
        let trimmed = trim(input)
        if trimmed.isEmpty { throw .empty }

        // Split on first ";" — the rest is attribute list.
        let parts = splitFirstSemicolon(trimmed)
        let pair = parseCookiePair(parts.head)
        guard let pair else {
            throw .missingNameValue
        }

        var cookie = Cookie(name: pair.name, value: pair.value)

        guard let tail = parts.tail else { return cookie }
        // Attribute segments
        for attrRaw in splitOnSemicolon(tail) {
            let attr = trim(attrRaw)
            if attr.isEmpty { continue }
            try applyAttribute(attr, to: &cookie)
        }
        return cookie
    }

    static func parseCookieHeader(_ input: String) throws(CookieError) -> [Cookie] {
        let trimmed = trim(input)
        if trimmed.isEmpty { throw .empty }
        var out: [Cookie] = []
        for raw in splitOnSemicolon(trimmed) {
            let segment = trim(raw)
            if segment.isEmpty { continue }
            guard let pair = parseCookiePair(segment) else {
                throw .missingNameValue
            }
            out.append(Cookie(name: pair.name, value: pair.value))
        }
        if out.isEmpty { throw .empty }
        return out
    }

    // MARK: - cookie-pair

    private static func parseCookiePair(_ s: String) -> (name: String, value: String)? {
        guard let eq = s.firstIndex(of: "=") else { return nil }
        let name = trim(String(s[..<eq]))
        if name.isEmpty { return nil }
        var value = trim(String(s[s.index(after: eq)...]))
        // RFC 6265 § 4.1.1 allows DQUOTE-wrapped cookie-value; strip exactly one pair.
        if value.count >= 2, value.first == "\"", value.last == "\"" {
            value = String(value.dropFirst().dropLast())
        }
        return (name, value)
    }

    // MARK: - attributes

    private static func applyAttribute(_ attr: String, to cookie: inout Cookie) throws(CookieError) {
        // Split on first "=" if present; otherwise treat as flag attribute.
        let nameLower: String
        let value: String?
        if let eq = attr.firstIndex(of: "=") {
            nameLower = lowercased(trim(String(attr[..<eq])))
            value = trim(String(attr[attr.index(after: eq)...]))
        } else {
            nameLower = lowercased(trim(attr))
            value = nil
        }

        switch nameLower {
        case "expires":
            cookie.expires = value
        case "max-age":
            guard let v = value, let n = Int64(v) else {
                throw .invalidMaxAge(value ?? "")
            }
            cookie.maxAge = n
        case "domain":
            // RFC 6265 § 5.2.3: leading "." is stripped.
            if var v = value, !v.isEmpty {
                if v.hasPrefix(".") { v.removeFirst() }
                cookie.domain = v
            }
        case "path":
            cookie.path = value
        case "secure":
            cookie.secure = true
        case "httponly":
            cookie.httpOnly = true
        case "samesite":
            guard let v = value else {
                throw .malformedAttribute("SameSite")
            }
            switch lowercased(v) {
            case "strict": cookie.sameSite = Cookie.SameSite.strict
            case "lax":    cookie.sameSite = Cookie.SameSite.lax
            case "none":   cookie.sameSite = Cookie.SameSite.none
            default:
                throw .malformedAttribute("SameSite=\(v)")
            }
        default:
            // RFC 6265 § 5.2.7: unknown extension-av is ignored, not rejected.
            break
        }
    }

    // MARK: - helpers

    private static func splitFirstSemicolon(_ s: String) -> (head: String, tail: String?) {
        guard let i = s.firstIndex(of: ";") else { return (s, nil) }
        return (String(s[..<i]), String(s[s.index(after: i)...]))
    }

    private static func splitOnSemicolon(_ s: String) -> [String] {
        s.split(separator: ";", omittingEmptySubsequences: false).map(String.init)
    }

    private static func trim(_ s: String) -> String {
        var start = s.startIndex
        var end = s.endIndex
        while start < end, s[start] == " " || s[start] == "\t" {
            start = s.index(after: start)
        }
        while end > start {
            let prev = s.index(before: end)
            if s[prev] == " " || s[prev] == "\t" {
                end = prev
            } else {
                break
            }
        }
        return String(s[start..<end])
    }

    private static func lowercased(_ s: String) -> String {
        var out = ""
        out.reserveCapacity(s.count)
        for scalar in s.unicodeScalars {
            if scalar.value >= 0x41 && scalar.value <= 0x5A {
                out.unicodeScalars.append(Unicode.Scalar(scalar.value + 0x20)!)
            } else {
                out.unicodeScalars.append(scalar)
            }
        }
        return out
    }
}
