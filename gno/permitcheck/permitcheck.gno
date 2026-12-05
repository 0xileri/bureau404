// Package permitcheck lets any realm gate an action on a Bureau 404
// credential in one call.
//
// A pure package cannot import a realm, so the caller passes the Bureau's
// own read-only lookup, bureau.HasPermit, as a function value. Calling it
// runs the Bureau's code against the Bureau's register (borrow rule #1 of
// interrealm v2), and nothing here stores anything. The check is only as
// good as the lookup you pass: pass the Bureau's HasPermit from a static
// import of the deployed path, never a function a caller supplied.
//
// Integration, inside your realm's crossing function:
//
//	import (
//		bureau "gno.land/r/<ns>/bureau404/v2"
//		"gno.land/p/<ns>/permitcheck"
//	)
//
//	func Enter(cur realm) string {
//		prev := cur.Previous()
//		if denied := permitcheck.Check(bureau.HasPermit, prev.IsUser(), prev.Address().String(), "grass"); denied != "" {
//			return denied // DENIED:USER_SIGNATURE_REQUIRED or DENIED:GRASS_PERMIT_REQUIRED
//		}
//		return "WELCOME"
//	}
package permitcheck

import "strings"

// Lookup is the signature of the Bureau's HasPermit: whether holder has been
// issued permitID.
type Lookup func(holder string, permitID string) bool

// Denial tokens. Check returns "" when the caller may proceed.
const (
	DeniedUserSignature = "DENIED:USER_SIGNATURE_REQUIRED"
	DeniedNoRegister    = "DENIED:NO_REGISTER"
	DeniedBadPermit     = "DENIED:UNKNOWN_PERMIT"
)

// MaxPermitIDLen bounds the permit IDs Check accepts.
const MaxPermitIDLen = 16

// Check decides whether the caller of a crossing function may proceed.
//
// isUser must be cur.Previous().IsUser() and holder must be
// cur.Previous().Address().String(), taken inside the crossing function; a
// holder address that came in as an argument would let anyone borrow a
// permit holder's identity. The lookup is not called unless isUser is true.
//
// It returns "" if lookup reports that holder holds permitID, and otherwise
// one of DeniedUserSignature, DeniedNoRegister, DeniedBadPermit or
// RequiredToken(permitID).
func Check(lookup Lookup, isUser bool, holder string, permitID string) string {
	if !isUser {
		return DeniedUserSignature
	}
	if lookup == nil {
		return DeniedNoRegister
	}
	if !IsPermitID(permitID) {
		return DeniedBadPermit
	}
	if holder == "" || !lookup(holder, permitID) {
		return RequiredToken(permitID)
	}
	return ""
}

// RequiredToken is the denial for a caller without the permit, e.g.
// "DENIED:GRASS_PERMIT_REQUIRED" for "grass".
func RequiredToken(permitID string) string {
	return "DENIED:" + strings.ToUpper(permitID) + "_PERMIT_REQUIRED"
}

// IsPermitID reports whether s has the shape of a Bureau permit ID: 1 to
// MaxPermitIDLen lowercase ASCII letters.
func IsPermitID(s string) bool {
	if len(s) == 0 || len(s) > MaxPermitIDLen {
		return false
	}
	for i := 0; i < len(s); i++ {
		if s[i] < 'a' || s[i] > 'z' {
			return false
		}
	}
	return true
}
