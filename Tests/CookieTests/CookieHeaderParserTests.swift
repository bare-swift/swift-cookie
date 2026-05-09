// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import Cookie

@Suite("Cookie request-header parser")
struct CookieHeaderParserTests {
    @Test("single cookie")
    func singleCookie() throws {
        let cookies = try Cookie.parseCookieHeader("sid=abc123")
        #expect(cookies.count == 1)
        #expect(cookies[0].name == "sid")
        #expect(cookies[0].value == "abc123")
    }

    @Test("multiple cookies with '; ' separator")
    func multipleWithSpace() throws {
        let cookies = try Cookie.parseCookieHeader("sid=abc; theme=dark; lang=en")
        #expect(cookies.count == 3)
        #expect(cookies[0].name == "sid")
        #expect(cookies[1].name == "theme")
        #expect(cookies[2].name == "lang")
        #expect(cookies[2].value == "en")
    }

    @Test("multiple cookies with no space after ';'")
    func multipleNoSpace() throws {
        let cookies = try Cookie.parseCookieHeader("sid=abc;theme=dark")
        #expect(cookies.count == 2)
        #expect(cookies[1].name == "theme")
    }

    @Test("DQUOTE-wrapped value is unwrapped")
    func quotedValue() throws {
        let cookies = try Cookie.parseCookieHeader(#"sid="abc 123""#)
        #expect(cookies[0].value == "abc 123")
    }

    @Test("empty header throws .empty")
    func emptyHeader() {
        #expect(throws: CookieError.empty) {
            try Cookie.parseCookieHeader("")
        }
    }

    @Test("malformed pair without '=' throws .missingNameValue")
    func malformed() {
        #expect(throws: CookieError.missingNameValue) {
            try Cookie.parseCookieHeader("sid; theme=dark")
        }
    }
}
