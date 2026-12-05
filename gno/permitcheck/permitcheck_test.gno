package permitcheck

import "testing"

// register is a stand-in for the Bureau's HasPermit in these unit tests.
func register(holder string, permitID string) bool {
	return holder == "g1holder" && permitID == "grass"
}

func TestCheck(t *testing.T) {
	calls := 0
	counting := func(holder string, permitID string) bool {
		calls++
		return register(holder, permitID)
	}
	cases := []struct {
		label    string
		lookup   Lookup
		isUser   bool
		holder   string
		permitID string
		want     string
	}{
		{"holder", register, true, "g1holder", "grass", ""},
		{"no permit", register, true, "g1other", "grass", "DENIED:GRASS_PERMIT_REQUIRED"},
		{"other permit", register, true, "g1holder", "late", "DENIED:LATE_PERMIT_REQUIRED"},
		{"empty holder", register, true, "", "grass", "DENIED:GRASS_PERMIT_REQUIRED"},
		{"not a user", register, false, "g1holder", "grass", DeniedUserSignature},
		{"no register", nil, true, "g1holder", "grass", DeniedNoRegister},
		{"bad permit", register, true, "g1holder", "Grass", DeniedBadPermit},
		{"empty permit", register, true, "g1holder", "", DeniedBadPermit},
		{"long permit", register, true, "g1holder", "abcdefghijklmnopq", DeniedBadPermit},
		{"separator", register, true, "g1holder", "gr/ss", DeniedBadPermit},
	}
	for _, c := range cases {
		if got := Check(c.lookup, c.isUser, c.holder, c.permitID); got != c.want {
			t.Fatalf("%s: want %q, got %q", c.label, c.want, got)
		}
	}
	// The register is not consulted for a caller who is not a user.
	Check(counting, false, "g1holder", "grass")
	if calls != 0 {
		t.Fatalf("lookup called %d times for a non-user", calls)
	}
	if Check(counting, true, "g1holder", "grass") != "" || calls != 1 {
		t.Fatalf("lookup must be called once for a user")
	}
}
