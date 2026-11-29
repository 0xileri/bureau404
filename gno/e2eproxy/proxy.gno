// Package e2eproxy is a deliberately hostile realm used only by the local
// end-to-end test (scripts/local-e2e.sh). It is never deployed to a shared
// network.
//
// It relays calls into the Bureau and the Grass Club on behalf of whoever
// calls it. Both must refuse: inside them, cur.Previous() is this code realm,
// not the user who signed the transaction.
package e2eproxy

import (
	bureau "gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1"
	club "gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1"
)

// ProxyApply tries to file an application through this realm.
func ProxyApply(cur realm, permitID string) string {
	return bureau.Apply(cross(cur), permitID)
}

// ProxyAuthorize tries to sign a witness authorization through this realm.
func ProxyAuthorize(cur realm, permitID, applicant string) string {
	return bureau.AuthorizeWitness(cross(cur), permitID, applicant)
}

// ProxyEnterClub tries to enter the Grass Club through this realm.
func ProxyEnterClub(cur realm) string {
	return club.EnterClub(cross(cur))
}

func Render(_ string) string {
	return "# e2e proxy\n\nLocal test fixture. Relays calls to show that Bureau 404 and the Grass Club refuse them.\n"
}
