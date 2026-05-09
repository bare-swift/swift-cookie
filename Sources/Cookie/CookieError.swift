// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Errors thrown by ``Cookie/parseSetCookie(_:)`` and
/// ``Cookie/parseCookieHeader(_:)``.
public enum CookieError: Error, Equatable, Sendable {
    /// Input was empty or contained only whitespace.
    case empty

    /// A `name=value` pair was missing or malformed.
    case missingNameValue

    /// A `Set-Cookie` attribute name was unrecognized or its value was
    /// malformed (e.g. SameSite token outside Strict/Lax/None).
    case malformedAttribute(String)

    /// `Max-Age` value did not parse as a signed 64-bit integer.
    case invalidMaxAge(String)
}
