// Package e2eproxy is a deliberately hostile realm used only by the local
// end-to-end test (scripts/local-e2e.sh). It is never deployed to a shared
// network.
//
// It relays calls into the Bureau and the Grass Club (v1 and v2) on behalf
// of whoever calls it. All of them must refuse: inside them,
// cur.Previous() is this code realm, not the user who signed the
// transaction.
package e2eproxy

import (
	bureau "gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1"
	bureau2 "gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2"
	club "gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1"
	club2 "gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2"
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

// ProxyApplyV2 tries to file a v2 application through this realm.
func ProxyApplyV2(cur realm, permitID string) string {
	return bureau2.Apply(cross(cur), permitID)
}

// ProxyOfferPoolWitnessV2 tries to offer pool witnesses through this realm.
func ProxyOfferPoolWitnessV2(cur realm, permitID string, count int) string {
	return bureau2.OfferPoolWitness(cross(cur), permitID, count)
}

// ProxyRevokePoolWitnessV2 tries to withdraw pool offers through this realm.
func ProxyRevokePoolWitnessV2(cur realm, permitID string) string {
	return bureau2.RevokePoolWitness(cross(cur), permitID)
}

// ProxyReopenFileV2 tries to reopen a file through this realm.
func ProxyReopenFileV2(cur realm, permitID string) string {
	return bureau2.ReopenFile(cross(cur), permitID)
}

// ProxyAppealPoolV2 tries to appeal via the Witness Pool through this realm.
func ProxyAppealPoolV2(cur realm, permitID, form, declaration string) string {
	return bureau2.Appeal(cross(cur), permitID, form, declaration, "POOL")
}

// ProxyEnterClubV2 tries to enter Grass Club v2 through this realm.
func ProxyEnterClubV2(cur realm) string {
	return club2.EnterClub(cross(cur))
}

func Render(_ string) string {
	return "# e2e proxy\n\nLocal test fixture. Relays calls to show that Bureau 404 and the Grass Club, v1 and v2, refuse them.\n"
}
