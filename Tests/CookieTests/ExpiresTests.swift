// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import Cookie
import Time

@Suite("Expires integration with swift-time")
struct ExpiresIntegrationTests {
    @Test("expiresAt parses canonical IMF-fixdate")
    func expiresAtCanonical() throws {
        let c = try Cookie.parseSetCookie("sid=x; Expires=Wed, 09 Jun 2026 10:18:14 GMT")
        guard let cal = c.expiresAt else { Issue.record(); return }
        #expect(cal.year == 2026 && cal.month == 6 && cal.day == 9)
        #expect(cal.hour == 10 && cal.minute == 18 && cal.second == 14)
    }

    @Test("expiresInstant returns UTC Instant")
    func expiresInstant() throws {
        let c = try Cookie.parseSetCookie("sid=x; Expires=Thu, 01 Jan 1970 00:00:00 GMT")
        #expect(c.expiresInstant == .unixEpoch)
    }

    @Test("expiresAt returns nil when expires is absent")
    func expiresAtNil() throws {
        let c = try Cookie.parseSetCookie("sid=x")
        #expect(c.expiresAt == nil)
        #expect(c.expiresInstant == nil)
    }

    @Test("expiresAt returns nil for malformed Expires text")
    func expiresAtMalformed() throws {
        // Non-canonical form (asctime / RFC 850) is unsupported in v0.2.
        let c = try Cookie.parseSetCookie("sid=x; Expires=garbage value")
        #expect(c.expiresAt == nil)
        #expect(c.expiresInstant == nil)
    }

    @Test("init(expiresAt:) constructs with canonical IMF-fixdate")
    func initWithExpiresAt() throws {
        let i = try Time.RFC1123.parse("Tue, 09 Jun 2026 10:18:14 GMT").toInstant()
        let c = Cookie(name: "sid", value: "x", expiresAt: i, secure: true)
        #expect(c.expires == "Tue, 09 Jun 2026 10:18:14 GMT")
        #expect(c.secure == true)
    }

    @Test("round-trip: build with Instant → serialize → parse → expiresInstant")
    func roundTrip() throws {
        let originalInstant = try Time.RFC1123.parse("Tue, 09 Jun 2026 10:18:14 GMT").toInstant()
        let c = Cookie(name: "sid", value: "x", expiresAt: originalInstant)
        let header = c.setCookieHeader()
        let parsed = try Cookie.parseSetCookie(header)
        #expect(parsed.expiresInstant == originalInstant)
    }
}
