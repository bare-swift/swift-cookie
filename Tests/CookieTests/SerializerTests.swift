// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import Cookie

@Suite("Serializer")
struct SerializerTests {
    @Test("simple Set-Cookie")
    func simple() {
        let c = Cookie(name: "sid", value: "abc123")
        #expect(c.setCookieHeader() == "sid=abc123")
    }

    @Test("Set-Cookie with all attributes")
    func full() {
        let c = Cookie(
            name: "sid", value: "abc123",
            domain: "example.com", path: "/",
            expires: "Wed, 09 Jun 2026 10:18:14 GMT",
            maxAge: 3600,
            secure: true, httpOnly: true,
            sameSite: .lax
        )
        #expect(c.setCookieHeader() ==
            "sid=abc123; Domain=example.com; Path=/; Expires=Wed, 09 Jun 2026 10:18:14 GMT; Max-Age=3600; Secure; HttpOnly; SameSite=Lax"
        )
    }

    @Test("Set-Cookie round-trip")
    func setCookieRoundTrip() throws {
        let inputs = [
            "sid=abc123",
            "sid=abc123; Domain=example.com; Path=/; Secure; HttpOnly; SameSite=Strict",
            "sid=abc123; Max-Age=3600",
            "sid=abc123; SameSite=None; Secure",
        ]
        for s in inputs {
            let c = try Cookie.parseSetCookie(s)
            // Round-trip; some semicolons may differ in spacing but content matches.
            let reparsed = try Cookie.parseSetCookie(c.setCookieHeader())
            #expect(reparsed == c, "round-trip mismatch for: \(s)")
        }
    }

    @Test("Cookie request-header form")
    func cookieHeader() {
        let cookies = [
            Cookie(name: "sid", value: "abc"),
            Cookie(name: "theme", value: "dark"),
            Cookie(name: "lang", value: "en"),
        ]
        #expect(Cookie.cookieHeader(cookies) == "sid=abc; theme=dark; lang=en")
    }

    @Test("empty cookie list serializes to empty string")
    func emptyList() {
        #expect(Cookie.cookieHeader([]) == "")
    }
}
