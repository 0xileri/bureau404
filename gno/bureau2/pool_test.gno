package bureau404

import (
	"testing"

	"gno.land/p/nt/testutils/v0"
)

// Witness pool tests (General provision §8). Each actor signs from its own
// user realm, as in the other tests.

// P01: a rejected citizen offers once; a stranger claims the offer with
// "POOL" and is approved; the offer is used up and recorded as used.
func TestP01PoolClaim(cur realm, t *testing.T) {
	resetState()
	testing.SetRealm(testing.NewUserRealm(bob))
	Apply(cross(cur), "grass")
	expectEq(t, "offer", "OFFERED permit=grass pool=1", OfferPublicWitness(cross(cur), "grass"))
	expectEq(t, "repeat offer", "OFFERED:ALREADY_OPEN permit=grass pool=1", OfferPublicWitness(cross(cur), "grass"))
	if GetPoolSize("grass") != 1 || !HasOpenOffer(s(bob), "grass") || HasOpenOffer(s(alice), "grass") {
		t.Fatalf("pool should hold bob's offer only")
	}
	expectContains(t, "home pool count", Render(""), "Witness pool: 1 open offers")
	expectContains(t, "permit pool count", Render("permit/grass"), "| Open pool witnesses | 1 of 20 |")

	testing.SetRealm(testing.NewUserRealm(alice))
	Apply(cross(cur), "grass")
	expectEq(t, "preview", "WOULD_APPROVE:B404-V2-GRASS-1 witness="+s(bob),
		PreviewAppeal(s(alice), "grass", formFor(alice, "grass"), declFor(alice, "grass"), PoolWitness))
	expectEq(t, "claim", "APPROVED:B404-V2-GRASS-1 notice=3 witness="+s(bob),
		Appeal(cross(cur), "grass", formFor(alice, "grass"), declFor(alice, "grass"), PoolWitness))

	if GetPoolSize("grass") != 0 || HasOpenOffer(s(bob), "grass") {
		t.Fatalf("the claimed offer must leave the pool")
	}
	if consentOf(0, alice, bob) != consentUsed || consentCount != 1 {
		t.Fatalf("the claim must be recorded as a used consent: %q count=%d", consentOf(0, alice, bob), consentCount)
	}
	app := getApplication(0, alice)
	if app.CredWitness != bob || len(app.Received) != 1 || app.Received[0] != bob {
		t.Fatalf("credential must name the pool witness")
	}
	if o := mustOutcome(t, 3); o.Witness != bob || o.Status() != StatusApproved {
		t.Fatalf("approval outcome must name the witness: %s", encodeOutcome(o))
	}
	// Revocable only until used.
	testing.SetRealm(testing.NewUserRealm(bob))
	before := dumpState()
	expectEq(t, "revoke used", "ERROR:NO_OPEN_OFFER", RevokePublicWitness(cross(cur), "grass"))
	expectUnchanged(t, "revoke after use", before)
	expectContains(t, "citizen file shows the used consent", Render("citizen/"+s(bob)), "| GRASS | "+citizenLink(alice)+" | USED |")
}

// P02: exhaustion. One offer approves one stranger; the next stranger is
// rejected with WITNESS_POOL_EMPTY under law X-04, which costs an attempt
// like any other rejection. A wrong form is still reported first.
func TestP02PoolExhaustion(cur realm, t *testing.T) {
	resetState()
	testing.SetRealm(testing.NewUserRealm(bob))
	Apply(cross(cur), "grass")
	OfferPublicWitness(cross(cur), "grass")
	testing.SetRealm(testing.NewUserRealm(alice))
	Apply(cross(cur), "grass")
	expectPrefix(t, "first claim", "APPROVED:B404-V2-GRASS-1", Appeal(cross(cur), "grass", formFor(alice, "grass"), declFor(alice, "grass"), PoolWitness))

	testing.SetRealm(testing.NewUserRealm(charlie))
	Apply(cross(cur), "grass")
	expectEq(t, "preview empty", "WOULD_REJECT:WITNESS_POOL_EMPTY appeals_left_after=7",
		PreviewAppeal(s(charlie), "grass", formFor(charlie, "grass"), declFor(charlie, "grass"), PoolWitness))
	expectEq(t, "wrong form first", "REJECTED:WRONG_FORM notice=5 appeals_left=7",
		Appeal(cross(cur), "grass", "FORM-1", "OUTDOORS", PoolWitness))
	expectEq(t, "empty pool", "REJECTED:WITNESS_POOL_EMPTY notice=6 appeals_left=6",
		Appeal(cross(cur), "grass", formFor(charlie, "grass"), declFor(charlie, "grass"), PoolWitness))
	o := mustOutcome(t, 6)
	if lawOf(o) != "G-04" || o.Witness != "" || HasPermit(s(charlie), "grass") {
		t.Fatalf("empty pool outcome: %s law=%s", encodeOutcome(o), lawOf(o))
	}
	expectContains(t, "notice text", Render("notice/6"), poolEmptyText)

	// A fresh offer serves the next claim, and pool offers are FIFO.
	testing.SetRealm(testing.NewUserRealm(dave))
	Apply(cross(cur), "grass")
	OfferPublicWitness(cross(cur), "grass")
	testing.SetRealm(testing.NewUserRealm(bob))
	OfferPublicWitness(cross(cur), "grass") // bob may offer again: approval used one slot
	testing.SetRealm(testing.NewUserRealm(charlie))
	expectEq(t, "fifo claim", "APPROVED:B404-V2-GRASS-2 notice=8 witness="+s(dave),
		Appeal(cross(cur), "grass", formFor(charlie, "grass"), declFor(charlie, "grass"), PoolWitness))
	if GetPoolSize("grass") != 1 || !HasOpenOffer(s(bob), "grass") {
		t.Fatalf("bob's second offer should remain")
	}
}

// P03: nobody can claim their own offer. With only their own offer in the
// pool the appeal is rejected as SELF_WITNESS; with another offer behind
// it, the pool skips theirs.
func TestP03PoolSelfClaim(cur realm, t *testing.T) {
	resetState()
	testing.SetRealm(testing.NewUserRealm(alice))
	Apply(cross(cur), "grass")
	OfferPublicWitness(cross(cur), "grass")
	expectEq(t, "preview self", "WOULD_REJECT:SELF_WITNESS appeals_left_after=7",
		PreviewAppeal(s(alice), "grass", formFor(alice, "grass"), declFor(alice, "grass"), PoolWitness))
	expectEq(t, "self claim", "REJECTED:SELF_WITNESS notice=2 appeals_left=7",
		Appeal(cross(cur), "grass", formFor(alice, "grass"), declFor(alice, "grass"), PoolWitness))
	if !HasOpenOffer(s(alice), "grass") || HasPermit(s(alice), "grass") || len(getApplication(0, alice).Given) != 0 {
		t.Fatalf("a refused self claim must not touch the offer")
	}

	testing.SetRealm(testing.NewUserRealm(bob))
	Apply(cross(cur), "grass")
	OfferPublicWitness(cross(cur), "grass")
	testing.SetRealm(testing.NewUserRealm(alice))
	expectEq(t, "skips own offer", "APPROVED:B404-V2-GRASS-1 notice=4 witness="+s(bob),
		Appeal(cross(cur), "grass", formFor(alice, "grass"), declFor(alice, "grass"), PoolWitness))
	if !HasOpenOffer(s(alice), "grass") || HasOpenOffer(s(bob), "grass") {
		t.Fatalf("alice's own offer stays open; bob's is used")
	}
}

// P04: an offer can be withdrawn until it is used; a withdrawn offer
// cannot be claimed; errors change nothing.
func TestP04PoolRevoke(cur realm, t *testing.T) {
	resetState()
	testing.SetRealm(testing.NewUserRealm(bob))
	Apply(cross(cur), "grass")
	before := dumpState()
	expectEq(t, "revoke none", "ERROR:NO_OPEN_OFFER", RevokePublicWitness(cross(cur), "grass"))
	expectEq(t, "revoke unknown permit", "ERROR:UNKNOWN_PERMIT", RevokePublicWitness(cross(cur), "nope"))
	expectUnchanged(t, "revoke errors", before)

	OfferPublicWitness(cross(cur), "grass")
	expectEq(t, "revoke", "WITHDRAWN permit=grass pool=0", RevokePublicWitness(cross(cur), "grass"))
	if GetPoolSize("grass") != 0 || HasOpenOffer(s(bob), "grass") {
		t.Fatalf("withdrawn offer must leave the pool")
	}
	testing.SetRealm(testing.NewUserRealm(alice))
	Apply(cross(cur), "grass")
	expectEq(t, "claim withdrawn", "REJECTED:WITNESS_POOL_EMPTY notice=3 appeals_left=7",
		Appeal(cross(cur), "grass", formFor(alice, "grass"), declFor(alice, "grass"), PoolWitness))

	// Re-offering after a withdrawal works and can be claimed.
	testing.SetRealm(testing.NewUserRealm(bob))
	expectEq(t, "re-offer", "OFFERED permit=grass pool=1", OfferPublicWitness(cross(cur), "grass"))
	testing.SetRealm(testing.NewUserRealm(alice))
	expectPrefix(t, "claim re-offer", "APPROVED:B404-V2-GRASS-1", Appeal(cross(cur), "grass", formFor(alice, "grass"), declFor(alice, "grass"), PoolWitness))
}

// P05: bounds and refusals. Unsigned callers, unknown permits, citizens
// without a file, a full pool and a witness out of slots all return ERROR
// and change nothing. A pool offer is per permit.
func TestP05PoolBounds(cur realm, t *testing.T) {
	resetState()
	testing.SetRealm(testing.NewUserRealm(alice))
	Apply(cross(cur), "grass")
	before := dumpState()
	expectEq(t, "unknown permit", "ERROR:UNKNOWN_PERMIT", OfferPublicWitness(cross(cur), "nope"))
	expectEq(t, "no file for opinion", "ERROR:WITNESS_NOT_REJECTED", OfferPublicWitness(cross(cur), "opinion"))
	testing.SetRealm(testing.NewCodeRealm("gno.land/r/evil/proxy"))
	expectEq(t, "code realm offer", "ERROR:USER_SIGNATURE_REQUIRED", OfferPublicWitness(cross(cur), "grass"))
	expectEq(t, "code realm revoke", "ERROR:USER_SIGNATURE_REQUIRED", RevokePublicWitness(cross(cur), "grass"))
	testing.SetRealm(testing.NewUserRealm(alice))
	for _, bad := range []string{"pool", "POOL ", "Pool", "g1"} {
		expectEq(t, "witness "+bad, "ERROR:MALFORMED_WITNESS", Appeal(cross(cur), "grass", formFor(alice, "grass"), declFor(alice, "grass"), bad))
		expectEq(t, "preview "+bad, "ERROR:MALFORMED_WITNESS", PreviewAppeal(s(alice), "grass", formFor(alice, "grass"), declFor(alice, "grass"), bad))
	}
	expectUnchanged(t, "refused offers", before)

	// Fill the grass pool to MaxPoolOffers with distinct rejected citizens.
	for i := 0; i < MaxPoolOffers; i++ {
		testing.SetRealm(testing.NewUserRealm(testutils.TestAddress("pool" + itoa(i))))
		Apply(cross(cur), "grass")
		expectPrefix(t, "fill "+itoa(i), "OFFERED permit=grass pool="+itoa(i+1), OfferPublicWitness(cross(cur), "grass"))
	}
	testing.SetRealm(testing.NewUserRealm(alice))
	before = dumpState()
	expectEq(t, "full", "ERROR:POOL_FULL", OfferPublicWitness(cross(cur), "grass"))
	expectUnchanged(t, "full pool", before)
	if GetPoolSize("grass") != MaxPoolOffers || GetPoolSize("opinion") != 0 {
		t.Fatalf("pool sizes: grass=%d opinion=%d", GetPoolSize("grass"), GetPoolSize("opinion"))
	}
	expectContains(t, "permit page lists offers", Render("permit/grass"), "| 20 | "+citizenLink(testutils.TestAddress("pool19"))+" |")

	// An open offer holds one witness slot: a witness with MaxWitnessSlots-1
	// authorizations and an open offer cannot authorize another applicant.
	resetState()
	testing.SetRealm(testing.NewUserRealm(bob))
	Apply(cross(cur), "grass")
	OfferPublicWitness(cross(cur), "grass")
	for i := 0; i < MaxWitnessSlots-1; i++ {
		who := testutils.TestAddress("applicant" + itoa(i))
		testing.SetRealm(testing.NewUserRealm(who))
		Apply(cross(cur), "grass")
		testing.SetRealm(testing.NewUserRealm(bob))
		expectPrefix(t, "authorize "+itoa(i), "AUTHORIZED permit=grass", AuthorizeWitness(cross(cur), "grass", s(who)))
	}
	testing.SetRealm(testing.NewUserRealm(charlie))
	Apply(cross(cur), "grass")
	testing.SetRealm(testing.NewUserRealm(bob))
	before = dumpState()
	expectEq(t, "slot held by the offer", "ERROR:WITNESS_LIMIT", AuthorizeWitness(cross(cur), "grass", s(charlie)))
	expectUnchanged(t, "slot limit", before)
	// The held slot is what the pool claim uses: charlie gets through.
	testing.SetRealm(testing.NewUserRealm(charlie))
	expectPrefix(t, "claim held slot", "APPROVED:", Appeal(cross(cur), "grass", formFor(charlie, "grass"), declFor(charlie, "grass"), PoolWitness))
	if n := len(getApplication(0, bob).Given); n != MaxWitnessSlots {
		t.Fatalf("given=%d, want %d", n, MaxWitnessSlots)
	}
	// Out of slots: no new offer.
	testing.SetRealm(testing.NewUserRealm(bob))
	before = dumpState()
	expectEq(t, "no slots left", "ERROR:WITNESS_LIMIT", OfferPublicWitness(cross(cur), "grass"))
	expectUnchanged(t, "no slots", before)
}

// P06: a pool claim reuses an existing consent record between the same
// pair instead of opening a second slot.
func TestP06PoolReusesPairSlot(cur realm, t *testing.T) {
	resetState()
	testing.SetRealm(testing.NewUserRealm(alice))
	Apply(cross(cur), "grass")
	testing.SetRealm(testing.NewUserRealm(bob))
	Apply(cross(cur), "grass")
	AuthorizeWitness(cross(cur), "grass", s(alice))
	RevokeWitness(cross(cur), "grass", s(alice))
	OfferPublicWitness(cross(cur), "grass")
	testing.SetRealm(testing.NewUserRealm(alice))
	expectPrefix(t, "claim", "APPROVED:B404-V2-GRASS-1", Appeal(cross(cur), "grass", formFor(alice, "grass"), declFor(alice, "grass"), PoolWitness))
	if g := getApplication(0, bob).Given; len(g) != 1 || g[0] != givenEntry(alice, consentUsed) || consentCount != 1 {
		t.Fatalf("given=%v count=%d", g, consentCount)
	}
	if len(getApplication(0, alice).Received) != 1 {
		t.Fatalf("received must not list bob twice")
	}
}
