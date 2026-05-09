// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Serialize cookies back to header form per RFC 6265 § 4.1.1 / § 4.2.1.
enum Serializer {
    static func setCookieHeader(_ c: Cookie) -> String {
        var out = c.name
        out.append("=")
        out.append(c.value)
        if let domain = c.domain {
            out.append("; Domain=")
            out.append(domain)
        }
        if let path = c.path {
            out.append("; Path=")
            out.append(path)
        }
        if let expires = c.expires {
            out.append("; Expires=")
            out.append(expires)
        }
        if let maxAge = c.maxAge {
            out.append("; Max-Age=")
            out.append(String(maxAge))
        }
        if c.secure {
            out.append("; Secure")
        }
        if c.httpOnly {
            out.append("; HttpOnly")
        }
        if let same = c.sameSite {
            out.append("; SameSite=")
            out.append(same.rawValue)
        }
        return out
    }

    static func cookieHeader(_ cookies: [Cookie]) -> String {
        var out = ""
        var first = true
        for c in cookies {
            if !first { out.append("; ") }
            first = false
            out.append(c.name)
            out.append("=")
            out.append(c.value)
        }
        return out
    }
}
