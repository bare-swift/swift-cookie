// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import Cookie

@Suite("Cookie — public types")
struct CookieTypeTests {
    @Test("Equatable / Hashable conformances")
    func conformances() {
        let a = Cookie(name: "sid", value: "x")
        let b = Cookie(name: "sid", value: "x")
        #expect(a == b)
        #expect(a.hashValue == b.hashValue)
    }

    @Test("default flag attributes are false / nil")
    func defaults() {
        let c = Cookie(name: "sid", value: "x")
        #expect(c.secure == false)
        #expect(c.httpOnly == false)
        #expect(c.sameSite == nil)
        #expect(c.domain == nil)
        #expect(c.path == nil)
        #expect(c.expires == nil)
        #expect(c.maxAge == nil)
    }

    @Test("SameSite raw values match RFC 6265bis tokens")
    func sameSiteRawValues() {
        #expect(Cookie.SameSite.strict.rawValue == "Strict")
        #expect(Cookie.SameSite.lax.rawValue == "Lax")
        #expect(Cookie.SameSite.none.rawValue == "None")
    }
}
