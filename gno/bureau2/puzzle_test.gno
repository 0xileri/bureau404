package bureau404

import (
	"strconv"
	"strings"
	"testing"

	"gno.land/p/nt/testutils/v0"
)

// Puzzle tests: the Clerk's Reckoning (rules.gno) and General provisions
// §9 and §10.

// docketOnFile reads who's docket for permitID from their citizen file, the
// way a player would: the Docket column of the permit's row.
func docketOnFile(t *testing.T, who address, permitID string) int {
	t.Helper()
	for _, line := range strings.Split(Render("citizen/"+s(who)), "\n") {
		if !strings.Contains(line, "permit/"+permitID+")") {
			continue
		}
		cells := strings.Split(line, "|")
		if len(cells) < 8 {
			continue
		}
		d, err := strconv.Atoi(strings.TrimSpace(cells[5]))
		if err != nil {
			t.Fatalf("docket cell %q: %v", cells[5], err)
		}
		return d
	}
	t.Fatalf("no %s row with a docket on %s's citizen file", permitID, s(who))
	return -1
}

// Z01: a citizen's variant is stable: the same docket and answers on every
// call, before and after any state change, and equal to what the pages print.
func TestZ01StableVariant(cur realm, t *testing.T) {
	resetState()
	for _, pid := range permitIDs {
		p, idx, _ := lookupPermit(pid)
		d := docket(p, alice)
		f1, d1 := reckon(p, alice)
		if d < 0 || d > 9999 || GetDocket(s(alice), pid) != d {
			t.Fatalf("%s: docket %d, GetDocket %d", pid, d, GetDocket(s(alice), pid))
		}
		testing.SetRealm(testing.NewUserRealm(alice))
		Apply(cross(cur), pid)
		testing.SetRealm(testing.NewUserRealm(bob))
		Apply(cross(cur), pid)
		f2, d2 := reckon(p, alice)
		if f1 != f2 || d1 != d2 || docket(p, alice) != d || docketOnFile(t, alice, pid) != d {
			t.Fatalf("%s: variant changed", pid)
		}
		expectContains(t, pid+" notice docket", Render("notice/"+itoa(getApplication(idx, alice).FirstNotice)), "Docket:")
	}
	if GetDocket("nope", "grass") != -1 || GetDocket(s(alice), "nope") != -1 {
		t.Fatalf("bad inputs must give -1")
	}
}

// Z02: two citizens get different variants, and across many citizens every
// schedule entry is reachable, so no single answer works for everybody.
func TestZ02CitizensDiffer(cur realm, t *testing.T) {
	resetState()
	for _, pid := range permitIDs {
		p, _, _ := lookupPermit(pid)
		fa, da := reckon(p, alice)
		fb, db := reckon(p, bob)
		if docket(p, alice) == docket(p, bob) || (fa == fb && da == db) {
			t.Fatalf("%s: alice and bob share a variant (%s %s)", pid, fa, da)
		}
		forms, decls := map[string]bool{}, map[string]bool{}
		for i := 0; i < 200; i++ {
			f, d := reckon(p, testutils.TestAddress("z"+itoa(i)))
			forms[f] = true
			decls[d] = true
		}
		if len(forms) != scheduleLen || len(decls) != scheduleLen {
			t.Fatalf("%s: %d forms and %d declarations reached, want %d", pid, len(forms), len(decls), scheduleLen)
		}
	}
	// The same docket in two permits does not mean the same answers.
	g, _, _ := lookupPermit("grass")
	o, _, _ := lookupPermit("opinion")
	if docket(g, alice) == docket(o, alice) {
		t.Fatalf("the permit must be part of the hash")
	}
}

// Z03: wrong answers give the right reason, and someone else's answers or
// the department's first schedule entries (v1's fixed answers) are not a
// shortcut.
func TestZ03WrongAnswersRightReason(cur realm, t *testing.T) {
	resetState()
	testing.SetRealm(testing.NewUserRealm(bob))
	Apply(cross(cur), "grass")
	Apply(cross(cur), "late")
	testing.SetRealm(testing.NewUserRealm(alice))
	Apply(cross(cur), "grass")
	Apply(cross(cur), "late")

	p, _, _ := lookupPermit("grass")
	d := docket(p, alice)
	form, decl := reckon(p, alice)
	otherForm := p.ScheduleA[(d+1)%scheduleLen]
	otherDecl := p.ScheduleB[((d/scheduleLen)+1)%scheduleLen]
	expectEq(t, "other form", "WOULD_REJECT:WRONG_FORM appeals_left_after=7", PreviewAppeal(s(alice), "grass", otherForm, decl, s(bob)))
	expectEq(t, "other decl", "WOULD_REJECT:WRONG_DECLARATION appeals_left_after=7", PreviewAppeal(s(alice), "grass", form, otherDecl, s(bob)))
	expectEq(t, "right answers", "WOULD_REJECT:NO_WITNESS_CONSENT appeals_left_after=7", PreviewAppeal(s(alice), "grass", form, decl, s(bob)))
	bf, bd := reckon(p, bob)
	want := "WOULD_REJECT:WRONG_FORM appeals_left_after=7"
	if bf == form {
		want = "WOULD_REJECT:WRONG_DECLARATION appeals_left_after=7"
	}
	expectEq(t, "bob's answers", want, PreviewAppeal(s(alice), "grass", bf, bd, s(bob)))
	if form != "FORM-404" || decl != "OUTDOORS" {
		expectPrefix(t, "v1 answers", "WOULD_REJECT:WRONG_", PreviewAppeal(s(alice), "grass", "FORM-404", "OUTDOORS", s(bob)))
	}

	// The Department of Punctuality: law L-03 read alone gives the entry
	// before the right one; law L-06 (later-numbered, §9) prevails.
	l, _, _ := lookupPermit("late")
	ld := docket(l, alice)
	lform, ldecl := reckon(l, alice)
	byL03 := l.ScheduleB[(ld/scheduleLen)%scheduleLen]
	byL06 := l.ScheduleB[((ld/scheduleLen)+1)%scheduleLen]
	if ldecl != byL06 || lform != l.ScheduleA[ld%scheduleLen] || byL03 == byL06 {
		t.Fatalf("late: reckon must apply L-06 over L-03")
	}
	expectEq(t, "L-03 alone", "WOULD_REJECT:WRONG_DECLARATION appeals_left_after=7", PreviewAppeal(s(alice), "late", lform, byL03, s(bob)))
	expectEq(t, "L-06", "WOULD_REJECT:NO_WITNESS_CONSENT appeals_left_after=7", PreviewAppeal(s(alice), "late", lform, byL06, s(bob)))

	// Recorded rejections cite the law of the defect.
	expectEq(t, "recorded L-03", "REJECTED:WRONG_DECLARATION notice=5 appeals_left=7", Appeal(cross(cur), "late", lform, byL03, s(bob)))
	if lawOf(mustOutcome(t, 5)) != "L-03" {
		t.Fatalf("wrong declaration cites %s", lawOf(mustOutcome(t, 5)))
	}
}

// Z04: the clue chain escalates and can be followed from the source alone.
// The player reads the docket from their citizen file, the Schedules and
// clauses from rules.gno, and law L-06 with provision §9 from the lawbook;
// nothing here calls reckon.
func TestZ04ClueChainFromSource(cur realm, t *testing.T) {
	resetState()
	testing.SetRealm(testing.NewUserRealm(bob))
	Apply(cross(cur), "late")
	OfferPublicWitness(cross(cur), "late")
	testing.SetRealm(testing.NewUserRealm(alice))
	Apply(cross(cur), "late")
	l, _, _ := lookupPermit("late")

	// Notices escalate: the law, then where the Reckoning is kept, then
	// the Reckoning itself.
	n1 := strings.Split(Appeal(cross(cur), "late", "FORM-WRONG", "X", PoolWitness), " ")[1]
	Appeal(cross(cur), "late", "FORM-WRONG", "X", PoolWitness)
	n3 := strings.Split(Appeal(cross(cur), "late", "FORM-WRONG", "X", PoolWitness), " ")[1]
	Appeal(cross(cur), "late", "FORM-WRONG", "X", PoolWitness)
	n5 := strings.Split(Appeal(cross(cur), "late", "FORM-WRONG", "X", PoolWitness), " ")[1]

	d := docketOnFile(t, alice, "late")
	dk := itoa(d)
	page1 := Render("notice/" + strings.TrimPrefix(n1, "notice="))
	expectContains(t, "clue 1 cites the law", page1, "Law L-02 requires the entry of Schedule A assigned to your docket, "+dk)
	expectNotContains(t, "clue 1 keeps the source to itself", page1, "rules.gno")
	page3 := Render("notice/" + strings.TrimPrefix(n3, "notice="))
	expectContains(t, "clue 3 points to the source", page3, "file rules.gno, under THE CLERK'S RECKONING, clause R-2")
	page5 := Render("notice/" + strings.TrimPrefix(n5, "notice="))
	expectContains(t, "clue 5 gives clause R-2", page5, "Clerk's pity, clause R-2: your docket is "+dk)

	// Clause R-2 (form) and R-3 (declaration), then L-06 under §9.
	form := l.ScheduleA[d%8]
	declL03 := l.ScheduleB[(d/8)%8]
	laws := Render("laws")
	expectContains(t, "lawbook has §9", laws, "the later-numbered law prevails")
	expectContains(t, "lawbook has L-06", laws, "**L-06.** Late Amendment. Notwithstanding law L-03")

	// A player who stops at L-03 is told, escalating, to read on.
	r := Appeal(cross(cur), "late", form, declL03, PoolWitness)
	expectPrefix(t, "stopped at L-03", "REJECTED:WRONG_DECLARATION", r)
	page6 := Render("notice/" + strings.TrimPrefix(strings.Split(r, " ")[1], "notice="))
	expectContains(t, "clue 6 cites §9 and L-06", page6, "General provision §9: the later-numbered law prevails, and law L-06 moves you 1 entry further along")

	decl := l.ScheduleB[((d/8)%8+1)%8]
	expectEq(t, "preview", "WOULD_APPROVE:B404-V2-LATE-1 witness="+s(bob), PreviewAppeal(s(alice), "late", form, decl, PoolWitness))
	expectEq(t, "solved", "APPROVED:B404-V2-LATE-1 notice=9 witness="+s(bob), Appeal(cross(cur), "late", form, decl, PoolWitness))
}

// Z05: the lawbook, permit pages, departments, help and home page never
// print a schedule entry, so the answers are only in the source.
func TestZ05NoAnswersOnPages(cur realm, t *testing.T) {
	resetState()
	pages := []string{Render(""), Render("laws"), Render("departments"), Render("help")}
	for _, pid := range permitIDs {
		pages = append(pages, Render("permit/"+pid))
	}
	for _, pid := range permitIDs {
		p, _, _ := lookupPermit(pid)
		for i := 0; i < scheduleLen; i++ {
			for _, page := range pages {
				expectNotContains(t, pid+" form", page, p.ScheduleA[i])
				expectNotContains(t, pid+" declaration", page, p.ScheduleB[i])
			}
		}
		expectContains(t, pid+" hint", Render("permit/"+pid), "## Hint")
	}
}
