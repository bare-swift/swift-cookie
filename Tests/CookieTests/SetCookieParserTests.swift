// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import Cookie

@Suite("Set-Cookie parser")
struct SetCookieParserTests {
    @Test("simple name=value")
    func simple() throws {
        let c = try Cookie.parseSetCookie("sid=abc123")
        #expect(c.name == "sid")
        #expect(c.value == "abc123")
        #expect(c.secure == false)
        #expect(c.httpOnly == false)
    }

    @Test("DQUOTE-wrapped value is unwrapped")
    func quotedValue() throws {
        let c = try Cookie.parseSetCookie(#"sid="abc 123""#)
        #expect(c.value == "abc 123")
    }

    @Test("empty value")
    func emptyValue() throws {
        let c = try Cookie.parseSetCookie("sid=")
        #expect(c.name == "sid")
        #expect(c.value == "")
    }

    @Test("Domain attribute with leading dot stripped per RFC 6265 § 5.2.3")
    func domainLeadingDotStripped() throws {
        let c = try Cookie.parseSetCookie("sid=x; Domain=.example.com")
        #expect(c.domain == "example.com")
    }

    @Test("Path attribute")
    func path() throws {
        let c = try Cookie.parseSetCookie("sid=x; Path=/api")
        #expect(c.path == "/api")
    }

    @Test("Max-Age positive")
    func maxAgePositive() throws {
        let c = try Cookie.parseSetCookie("sid=x; Max-Age=3600")
        #expect(c.maxAge == 3600)
    }

    @Test("Max-Age negative (RFC allows; pre-expired cookie)")
    func maxAgeNegative() throws {
        let c = try Cookie.parseSetCookie("sid=x; Max-Age=-1")
        #expect(c.maxAge == -1)
    }

    @Test("Max-Age non-numeric throws")
    func maxAgeInvalid() {
        #expect(throws: CookieError.invalidMaxAge("forever")) {
            try Cookie.parseSetCookie("sid=x; Max-Age=forever")
        }
    }

    @Test("Expires preserved as raw string")
    func expires() throws {
        let c = try Cookie.parseSetCookie("sid=x; Expires=Wed, 09 Jun 2026 10:18:14 GMT")
        #expect(c.expires == "Wed, 09 Jun 2026 10:18:14 GMT")
    }

    @Test("Secure flag")
    func secureFlag() throws {
        let c = try Cookie.parseSetCookie("sid=x; Secure")
        #expect(c.secure == true)
    }

    @Test("HttpOnly flag")
    func httpOnlyFlag() throws {
        let c = try Cookie.parseSetCookie("sid=x; HttpOnly")
        #expect(c.httpOnly == true)
    }

    @Test("SameSite=Strict")
    func sameSiteStrict() throws {
        let c = try Cookie.parseSetCookie("sid=x; SameSite=Strict")
        #expect(c.sameSite == .strict)
    }

    @Test("SameSite=Lax")
    func sameSiteLax() throws {
        let c = try Cookie.parseSetCookie("sid=x; SameSite=Lax")
        #expect(c.sameSite == .lax)
    }

    @Test("SameSite=None")
    func sameSiteNone() throws {
        let c = try Cookie.parseSetCookie("sid=x; SameSite=None")
        #expect(c.sameSite == Cookie.SameSite.none)
    }

    @Test("SameSite is case-insensitive on parse")
    func sameSiteCase() throws {
        let c = try Cookie.parseSetCookie("sid=x; samesite=lax")
        #expect(c.sameSite == .lax)
    }

    @Test("invalid SameSite token throws")
    func sameSiteInvalid() {
        #expect(throws: CookieError.malformedAttribute("SameSite=Bogus")) {
            try Cookie.parseSetCookie("sid=x; SameSite=Bogus")
        }
    }

    @Test("attribute names are case-insensitive")
    func attributeCaseInsensitive() throws {
        let c = try Cookie.parseSetCookie("sid=x; DOMAIN=example.com; PATH=/; SECURE; HTTPONLY")
        #expect(c.domain == "example.com")
        #expect(c.path == "/")
        #expect(c.secure == true)
        #expect(c.httpOnly == true)
    }

    @Test("unknown extension-av is ignored per RFC 6265 § 5.2.7")
    func unknownAttributeIgnored() throws {
        let c = try Cookie.parseSetCookie("sid=x; Priority=High; SomeFutureAttr=yes")
        #expect(c.name == "sid")
        #expect(c.value == "x")
    }

    @Test("realistic full Set-Cookie")
    func realistic() throws {
        let c = try Cookie.parseSetCookie(
            "sid=abc123; Domain=example.com; Path=/; Max-Age=3600; Secure; HttpOnly; SameSite=Lax"
        )
        #expect(c.name == "sid")
        #expect(c.value == "abc123")
        #expect(c.domain == "example.com")
        #expect(c.path == "/")
        #expect(c.maxAge == 3600)
        #expect(c.secure == true)
        #expect(c.httpOnly == true)
        #expect(c.sameSite == .lax)
    }

    @Test("empty input throws .empty")
    func empty() {
        #expect(throws: CookieError.empty) {
            try Cookie.parseSetCookie("")
        }
        #expect(throws: CookieError.empty) {
            try Cookie.parseSetCookie("   ")
        }
    }

    @Test("missing '=' throws .missingNameValue")
    func missingNameValue() {
        #expect(throws: CookieError.missingNameValue) {
            try Cookie.parseSetCookie("sid")
        }
    }
}
