package grassclub

import (
	"chain/runtime"
	"strings"
	"testing"
	"time"

	"gno.land/p/nt/testutils/v0"
	bureau "gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2"
)

var (
	alice   = testutils.TestAddress("alice")
	bob     = testutils.TestAddress("bob")
	charlie = testutils.TestAddress("charlie")
)

// The test solves its own appeals from the published Case Reference and the
// schedules of the law, as a player would. Copies of the V2 schedules used:
// A and L (grass, rendered in the lawbook), C and T (opinion, Gazette).
var (
	scheduleA = [10]string{"FORM-404", "FORM-404-BIS", "FORM-418-TEAPOT", "FORM-0", "FORM-12B", "FORM-27-STRIKE-C", "FORM-E-404", "FORM-1-OF-1", "FORM-NULL", "FORM-ADMIN-NEVER"}
	scheduleL = [10]string{"OUTDOORS", "OUTSIDE", "ALFRESCO", "UNDER-SKY", "IN-A-FIELD", "NEAR-A-TREE", "ON-THE-LAWN", "OFF-SCREEN", "BEYOND-THE-DOOR", "NOT-INDOORS"}
	scheduleC = [10]string{"FORM-1984", "FORM-101", "FORM-NEWSPEAK", "FORM-HOT-TAKE", "FORM-ACTUALLY", "FORM-UNPOPULAR", "FORM-DEVILS-ADVOCATE", "FORM-HUMBLE", "FORM-IMHO", "FORM-RATIO"}
	scheduleT = [10]string{"SUBJECTIVE", "PERSONAL", "ARGUABLE", "PROVISIONAL", "UNSOLICITED", "LOUD", "LUKEWARM", "CONTRARIAN", "SECONDHAND", "HELD-STRONGLY"}
)

// caseDigits reads the eight digits of a Case Reference such as "G-4719-8203".
func caseDigits(ref string) [8]int {
	var d [8]int
	j := 0
	for i := 0; i < len(ref) && j < 8; i++ {
		if c := ref[i]; c >= '0' && c <= '9' {
			d[j] = int(c - '0')
			j++
		}
	}
	return d
}

// solve returns the summer grass answers (G-02, G-03) or the opinion answers
// (O-02 with D-1, O-03 with D-2 and Erratum O-1) of who's file.
func solve(who address, permitID string) (string, string) {
	d := caseDigits(bureau.GetCaseRef(who.String(), permitID))
	if permitID == "grass" {
		return scheduleA[d[0]], scheduleL[d[1]]
	}
	return scheduleC[d[2]], scheduleT[d[4]]
}

// setSummer fixes the block clock in July (Schedule A applies) and the height.
func setSummer() {
	ctx := testing.GetContext()
	ctx.Time = time.Date(2026, time.July, 1, 12, 0, 0, 0, time.UTC)
	ctx.Height = 5000
	testing.SetContext(ctx)
}

// T23: the gate is real. No permit, no entry; a permit for another
// department, no entry; a grass permit, entry once; nobody can enter on
// someone else's permit.
func TestT23GrassClub(cur realm, t *testing.T) {
	setSummer()
	// Charlie has nothing.
	testing.SetRealm(testing.NewUserRealm(charlie))
	if r := EnterClub(cross(cur)); r != "DENIED:GRASS_PERMIT_REQUIRED" {
		t.Fatalf("charlie: %s", r)
	}
	if IsMember(charlie.String()) || MemberCount() != 0 {
		t.Fatalf("denied entry must not create membership")
	}

	// Alice earns a grass permit, with Bob as witness. Bob earns an opinion
	// license with Alice as witness.
	testing.SetRealm(testing.NewUserRealm(alice))
	bureau.Apply(cross(cur), "grass")
	bureau.Apply(cross(cur), "opinion")
	testing.SetRealm(testing.NewUserRealm(bob))
	bureau.Apply(cross(cur), "grass")
	bureau.Apply(cross(cur), "opinion")
	bureau.AuthorizeWitness(cross(cur), "grass", alice.String())
	testing.SetRealm(testing.NewUserRealm(alice))
	bureau.AuthorizeWitness(cross(cur), "opinion", bob.String())

	gf, gd := solve(alice, "grass")
	of, od := solve(bob, "opinion")

	// Rejected but not yet approved: still denied.
	if r := EnterClub(cross(cur)); r != "DENIED:GRASS_PERMIT_REQUIRED" {
		t.Fatalf("alice before approval: %s", r)
	}
	if r := bureau.Appeal(cross(cur), "grass", gf, gd, bob.String()); !strings.HasPrefix(r, "APPROVED:B404-V2-GRASS-1") {
		t.Fatalf("alice appeal: %s", r)
	}
	testing.SetRealm(testing.NewUserRealm(bob))
	if r := bureau.Appeal(cross(cur), "opinion", of, od, alice.String()); !strings.HasPrefix(r, "APPROVED:B404-V2-OPINION-1") {
		t.Fatalf("bob appeal: %s", r)
	}

	// Bob holds a permit, but the wrong one.
	if r := EnterClub(cross(cur)); r != "DENIED:GRASS_PERMIT_REQUIRED" {
		t.Fatalf("bob with opinion permit: %s", r)
	}

	// Alice enters, and entering again changes nothing.
	testing.SetRealm(testing.NewUserRealm(alice))
	if r := EnterClub(cross(cur)); r != "WELCOME" {
		t.Fatalf("alice: %s", r)
	}
	if r := EnterClub(cross(cur)); r != "WELCOME" {
		t.Fatalf("alice again: %s", r)
	}
	if !IsMember(alice.String()) || MemberCount() != 1 || roster.Size() != 1 {
		t.Fatalf("exactly one membership expected, count=%d", MemberCount())
	}
	m, ok := getMember(alice.String())
	if !ok || m.Credential != "B404-V2-GRASS-1" || m.Number != 1 || m.Address != alice {
		t.Fatalf("member record %s", encodeMember(m))
	}
	if first, ok := memberAt(1); !ok || first.Address != alice {
		t.Fatalf("roster slot 1 must be alice")
	}

	// A realm in the middle cannot enter, even while a permit holder signs.
	testing.SetRealm(testing.NewCodeRealm("gno.land/r/evil/proxy"))
	if r := EnterClub(cross(cur)); r != "DENIED:USER_SIGNATURE_REQUIRED" {
		t.Fatalf("proxy: %s", r)
	}
	if MemberCount() != 1 {
		t.Fatalf("proxy must not add members")
	}

	// The signer's own run script is the signer.
	testing.SetRealm(runtime.NewRealm(charlie, "gno.land/e/"+charlie.String()+"/run"))
	if r := EnterClub(cross(cur)); r != "DENIED:GRASS_PERMIT_REQUIRED" {
		t.Fatalf("charlie via run: %s", r)
	}

	out := Render("")
	for _, want := range []string{"# The Grass Club", "## Members: 1", "B404-V2-GRASS-1", alice.String(), "bureau.HasPermit(signer, \"grass\")", bureau.GetRealmPath()} {
		if !strings.Contains(out, want) {
			t.Fatalf("render missing %q:\n%s", want, out)
		}
	}
	for _, route := range []string{"x", "members/0", "members/abc", "members/2", "members/1", "members/99999999999"} {
		Render(route) // must not panic
	}
	if !strings.Contains(Render("members/2"), "beyond the end") {
		t.Fatalf("pagination")
	}
}
