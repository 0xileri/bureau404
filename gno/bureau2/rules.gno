package bureau404

import "crypto/sha256"

// rules.gno holds the fixed V2 policy of Bureau 404: the permits, their
// laws, the Clerk's Reckoning, and the pure predicates that evaluate an
// appeal.
//
// The lawbook (Render "laws") prints the laws but not the answers. Each
// citizen's form and declaration depend on who they are and are assigned by
// the Clerk's Reckoning, which is published here, in the source, and
// nowhere else. Reading the source is the loophole.
//
// Nothing in this file mutates state. Every value is a constant or is
// returned by copy, so callers cannot alter the policy.

const (
	PolicyVersion = "V2"

	// PoolWitness is the witness argument that claims the first open
	// public offer in a permit's witness pool instead of naming a witness.
	PoolWitness = "POOL"

	// MaxPoolOffers bounds the open public witness offers per permit.
	MaxPoolOffers = 20

	// MaxAppeals is the number of appeals a citizen may file per permit,
	// in addition to the initial application.
	MaxAppeals = 8

	// MaxWitnessSlots is the number of distinct applicants a single witness
	// may authorize per permit (revoked and consumed slots included).
	MaxWitnessSlots = 20

	// MaxAnswerLen bounds the form and declaration arguments, in bytes.
	MaxAnswerLen = 32

	// MaxRouteLen bounds Render paths, in bytes.
	MaxRouteLen = 200

	// PageSize is the number of records per archive page.
	PageSize = 20
)

// ---------------------------------------------------------------------------
// THE CLERK'S RECKONING
//
// Unpublished in the lawbook. Binding nonetheless. Kept in the source, where
// every law on gno.land is kept, under General provision §10.
//
//	R-1. Every citizen's file for a permit bears a docket number from 0 to
//	     9999. The Bureau prints it on the citizen file and on every notice.
//	R-2. The form required by law X-02 is the entry of the department's
//	     Schedule A at position (docket mod 8). Positions count from zero.
//	R-3. The declaration required by law X-03 is the entry of the
//	     department's Schedule B at position ((docket / 8) mod 8), where the
//	     division discards the remainder. Positions count from zero.
//	R-4. The docket is drawn by the Clerk as the first two bytes of
//	     sha256("B404-V2-RECKONING/<permit>/<address>"), read as one
//	     big-endian number, mod 10000. Citizens need not draw it themselves.
//	R-5. Nothing in R-1 to R-4 overrides a later-numbered law of a
//	     department (General provision §9). Read every article.
//
// Example: docket 4321. 4321 mod 8 = 1, so Schedule A entry 1 (the second).
// 4321 / 8 = 540, and 540 mod 8 = 4, so Schedule B entry 4 (the fifth).
// ---------------------------------------------------------------------------

// reckoningSalt is the policy salt of clause R-4.
const reckoningSalt = "B404-V2-RECKONING"

// scheduleLen is the length of every Schedule A and B (clauses R-2, R-3).
const scheduleLen = 8

// docket draws the docket number of clause R-4 for who's file for p.
func docket(p permitDef, who address) int {
	h := sha256.Sum256([]byte(reckoningSalt + "/" + p.ID + "/" + who.String()))
	return (int(h[0])<<8 | int(h[1])) % 10000
}

// reckon applies clauses R-2 and R-3, then the department's later law if it
// has one (law L-06 of the Department of Punctuality), and returns the form
// and declaration that who must use for p.
func reckon(p permitDef, who address) (form, declaration string) {
	d := docket(p, who)
	b := (d / scheduleLen) % scheduleLen
	b = (b + p.LaterDeclarationShift) % scheduleLen
	return p.ScheduleA[d%scheduleLen], p.ScheduleB[b]
}

// Reason codes. These are the only values ever stored as a reason.
const (
	ReasonPriorRejection   = "PRIOR_REJECTION_REQUIRED"
	ReasonWrongForm        = "WRONG_FORM"
	ReasonWrongDeclaration = "WRONG_DECLARATION"
	ReasonMissingWitness   = "MISSING_WITNESS"
	ReasonSelfWitness      = "SELF_WITNESS"
	ReasonWitnessUnknown   = "WITNESS_NOT_REJECTED"
	ReasonNoConsent        = "NO_WITNESS_CONSENT"
	ReasonConsentRevoked   = "WITNESS_CONSENT_REVOKED"
	ReasonPoolEmpty        = "WITNESS_POOL_EMPTY"
	ReasonApproved         = "APPROVED"
)

// Outcome statuses and actions.
const (
	StatusNotApplied = "NOT_APPLIED"
	StatusRejected   = "REJECTED"
	StatusApproved   = "APPROVED"

	ActionApply  = "APPLY"
	ActionAppeal = "APPEAL"
)

// permitDef is one department's permit and its law.
type permitDef struct {
	ID         string // route and argument value, e.g. "grass"
	Code       string // used in credential IDs, e.g. "GRASS"
	LawPrefix  string // e.g. "G"
	Department string
	Title      string
	Motto      string

	// Schedules of the Clerk's Reckoning (clauses R-2 and R-3).
	ScheduleA [scheduleLen]string // forms
	ScheduleB [scheduleLen]string // declarations

	// LaterDeclarationShift moves the Schedule B position forward, for a
	// department whose later-numbered law amends law X-03 (General
	// provision §9). Zero for every department but one.
	LaterDeclarationShift int

	// Law texts, X-01 onwards. Laws X-01 to X-05 exist in every department.
	Laws []string

	// Rejection copy keyed by reason, written in the department's voice.
	Initial          string
	WrongForm        string
	WrongDeclaration string
	MissingWitness   string
	SelfWitness      string
	WitnessUnknown   string
	NoConsent        string
	ConsentRevoked   string
	Approved         string

	// A hint shown on the permit page. It never states an answer.
	Hint string
}

// permitCount is the number of permits; it sizes every per-permit array.
const permitCount = 4

// permitIDs lists the permits in display order.
var permitIDs = [permitCount]string{"grass", "opinion", "busy", "late"}

// poolLaw is appended to every department's law X-04.
const poolLaw = " Instead of naming a witness, the appellant may write POOL to claim the oldest open public offer " +
	"made by another citizen rejected for this permit; a claimed offer is used up by the approval it enables."

// poolEmptyText is every department's copy for ReasonPoolEmpty.
const poolEmptyText = "You asked the witness pool for a stranger's signature. The pool is empty. " +
	"Generosity is temporarily out of stock; the Department suggests becoming the stranger."

func permitByIndex(i int) permitDef {
	switch i {
	case 0:
		return permitDef{
			ID:         "grass",
			Code:       "GRASS",
			LawPrefix:  "G",
			Department: "Department of Outdoor Affairs",
			Title:      "Permit to Touch Grass",
			Motto:      "Nature is open. Your application is not.",
			ScheduleA: [scheduleLen]string{
				"FORM-404", "FORM-404-B", "FORM-LAWN-7", "FORM-BLADE-3",
				"FORM-DEW-12", "FORM-TURF-0", "FORM-MOSS-5", "FORM-SOD-1",
			},
			ScheduleB: [scheduleLen]string{
				"OUTDOORS", "BAREFOOT", "SUPERVISED", "AFTER-RAIN",
				"NEAR-A-TREE", "WITH-SUNSCREEN", "GENTLY", "ON-A-TUESDAY",
			},
			Laws: []string{
				"Prior Rejection. No citizen shall be approved to touch grass who has not first been rejected for touching grass. Rejection is required before approval.",
				"Correct Form. Every appeal shall be filed on the form that Schedule A assigns to the appellant's docket. The form that could not be found has, regrettably, been found eight times.",
				"Declaration of Location. The appellant shall declare the location that Schedule B assigns to their docket, in capital letters, so the indoors can hear.",
				"Witness. Every appeal shall name a witness: a different citizen who has also been rejected for this permit, and who has signed an authorization naming the appellant. A witness may not vouch for themselves, and an authorization may be revoked by its signer until it is used." + poolLaw,
				"Issuance. A conforming appeal results in exactly one Permit to Touch Grass per citizen. It cannot be transferred, sold, renewed, or revoked, and it confers no rights whatsoever over any actual grass.",
			},
			Initial:          "You have not yet been rejected by this department. Rejection is required before approval. Congratulations: you have now been rejected.",
			WrongForm:        "Your appeal was filed on the wrong form. The Department has eight forms and you are entitled to exactly one of them.",
			WrongDeclaration: "Your declaration of location was not recognised. Grass is found in many places; the Department has assigned you one.",
			MissingWitness:   "Your appeal names no witness. Touching grass alone is not supported at this time.",
			SelfWitness:      "You named yourself as your own witness. The Department admires the confidence and rejects the appeal.",
			WitnessUnknown:   "Your witness has never been rejected for this permit and is therefore insufficiently qualified to vouch for anyone.",
			NoConsent:        "Your witness has not signed an authorization naming you. Witnesses must consent. Ask nicely.",
			ConsentRevoked:   "Your witness signed an authorization and then revoked it. The Department notes the relationship is complicated.",
			Approved:         "Against all procedure, your appeal conforms. You may now touch grass. Please touch responsibly.",
			Hint:             "Your form is not everybody's form. The Department assigns one per citizen, by docket number, and your docket is on your citizen file. How a docket becomes a form is written where all law on gno.land is written.",
		}
	case 1:
		return permitDef{
			ID:         "opinion",
			Code:       "OPINION",
			LawPrefix:  "O",
			Department: "Department of Public Discourse",
			Title:      "License to Have an Opinion",
			Motto:      "All opinions are equal. Some are pending review.",
			ScheduleA: [scheduleLen]string{
				"FORM-1984", "FORM-451", "FORM-101", "FORM-42",
				"FORM-HOT-TAKE", "FORM-NUANCE-0", "FORM-UMM-2", "FORM-WELL-ACTUALLY",
			},
			ScheduleB: [scheduleLen]string{
				"SUBJECTIVE", "UNPOPULAR", "LUKEWARM", "BORROWED",
				"UNSOLICITED", "TENTATIVE", "LOUD", "PROVISIONAL",
			},
			Laws: []string{
				"Prior Denial. An opinion cannot be expressed without first being officially denied. Every applicant is denied once, on principle.",
				"Correct Form. Appeals shall be filed on the form that Schedule A assigns to the appellant's docket. Every form is watched closely by the Department.",
				"Declaration of Nature. The appellant shall declare the nature of their opinion as Schedule B assigns to their docket. Objective opinions are handled by a different department that does not exist.",
				"Witness. Every appeal shall name a witness: a different citizen who has also been denied this license, and who has signed an authorization naming the appellant. Self-endorsement is a separate offence. Authorizations may be revoked by their signer until used." + poolLaw,
				"Issuance. A conforming appeal results in exactly one License to Have an Opinion per citizen. The license does not make the opinion correct.",
			},
			Initial:          "An opinion cannot be expressed without first being officially denied. Your opinion has been officially denied.",
			WrongForm:        "Your appeal was filed on an unapproved form. The Department approved a form for you personally. It was not this one.",
			WrongDeclaration: "Your opinion was declared as something other than what your docket says your opinions are. Please declare its assigned nature.",
			MissingWitness:   "Your appeal names no witness. An opinion with no one to agree with it is a monologue, which requires a different license.",
			SelfWitness:      "You cannot agree with yourself for licensing purposes.",
			WitnessUnknown:   "Your witness has never been denied this license. Their agreement carries no official weight.",
			NoConsent:        "Your witness has not signed an authorization naming you. Agreement must be expressed, not assumed.",
			ConsentRevoked:   "Your witness changed their mind. This is permitted, and in fact encouraged, by the Department.",
			Approved:         "Your appeal conforms. You are now licensed to have an opinion. The Department does not share it.",
			Hint:             "Your license depends on who you are, as opinions do. Your docket number is on your citizen file. The Clerk who turns dockets into forms keeps their notes in the source.",
		}
	case 2:
		return permitDef{
			ID:         "busy",
			Code:       "BUSY",
			LawPrefix:  "B",
			Department: "Department of Employment & Leisure",
			Title:      "Certificate of Being Unemployed but Busy",
			Motto:      "Your time is important to us. Please hold.",
			ScheduleA: [scheduleLen]string{
				"FORM-9TO5", "FORM-24-7", "FORM-OOO", "FORM-EOD",
				"FORM-ASAP", "FORM-TBD", "FORM-SYNC-1", "FORM-CIRCLE-BACK",
			},
			ScheduleB: [scheduleLen]string{
				"OCCUPIED", "IN-A-MEETING", "ON-MUTE", "PIVOTING",
				"SNOOZED", "PENDING", "DOUBLE-BOOKED", "AWAY",
			},
			Laws: []string{
				"Mandatory Delay. Your unemployment status has not yet been sufficiently delayed. Every applicant is delayed once by rejection before the matter is considered.",
				"Correct Form. Appeals shall be filed on the form that Schedule A assigns to the appellant's docket, completed during hours the applicant does not keep.",
				"Declaration of Status. The appellant shall declare the status that Schedule B assigns to their docket. Being busy is a state of mind, and the Department requires it in writing.",
				"Witness. Every appeal shall name a witness: a different citizen who has also been rejected for this certificate, and who has signed an authorization naming the appellant. One may not supervise oneself. Authorizations may be revoked by their signer until used." + poolLaw,
				"Issuance. A conforming appeal results in exactly one Certificate of Being Unemployed but Busy per citizen. It is not a job offer. Please stop asking.",
			},
			Initial:          "Your unemployment status has not yet been sufficiently delayed. It has now been delayed. Please continue being busy.",
			WrongForm:        "Your appeal was filed on the wrong form. Your form was scheduled for you. Check the schedule.",
			WrongDeclaration: "Your declared status was not recognised. The Department has already decided how busy you are.",
			MissingWitness:   "Your appeal names no witness. Someone must confirm that you have been busy, ideally someone equally busy.",
			SelfWitness:      "You may not be your own reference. The Department has checked, and you are always available.",
			WitnessUnknown:   "Your witness has never been rejected for this certificate. Their schedule is suspiciously clear.",
			NoConsent:        "Your witness has not signed an authorization naming you. They are probably busy.",
			ConsentRevoked:   "Your witness revoked their authorization. Something came up.",
			Approved:         "Your appeal conforms. You are hereby certified as unemployed but busy. Please hold this certificate for the rest of your career.",
			Hint:             "The schedule you need is literally a schedule. Two of them, A and B, and neither is on this page. Your docket number is on your citizen file.",
		}
	case 3:
		return permitDef{
			ID:         "late",
			Code:       "LATE",
			LawPrefix:  "L",
			Department: "Department of Punctuality",
			Title:      "Permit to Be Fashionably Late",
			Motto:      "We open at nine. We start at ten past.",
			ScheduleA: [scheduleLen]string{
				"FORM-TBA", "FORM-SOON", "FORM-ETA-15", "FORM-NEXT-WEEK",
				"FORM-ANY-MINUTE", "FORM-RUNNING-LATE", "FORM-5-MORE", "FORM-ALMOST",
			},
			ScheduleB: [scheduleLen]string{
				"TOMORROW", "FASHIONABLY", "EVENTUALLY", "AFTER-COFFEE",
				"STUCK-IN-TRAFFIC", "ON-MY-WAY", "BRB", "WHENEVER",
			},
			LaterDeclarationShift: 1, // law L-06
			Laws: []string{
				"Premature Application. Every applicant arrives too early. The Department rejects them once, so that they may come back later, which is the point.",
				"Correct Form. Appeals shall be filed on the form that Schedule A assigns to the appellant's docket. It was due yesterday.",
				"Declaration of Arrival. The appellant shall declare the arrival that Schedule B assigns to their docket, promptly.",
				"Witness. Every appeal shall name a witness: a different citizen who has also been rejected for this permit, and who has signed an authorization naming the appellant. Nobody may vouch for their own timekeeping. Authorizations may be revoked by their signer until used." + poolLaw,
				"Issuance. A conforming appeal results in exactly one Permit to Be Fashionably Late per citizen. It does not excuse lateness to anything important.",
				"Late Amendment. Notwithstanding law L-03, which was drafted on time and is therefore unfashionable, the appellant shall declare the entry of Schedule B that comes after the one L-03 assigns. After the last entry comes the first.",
			},
			Initial:          "You are early. Nobody fashionable is early. Your application has been rejected so that you can come back later.",
			WrongForm:        "Your appeal was filed on the wrong form. The right one is on its way. It is running late.",
			WrongDeclaration: "Your declared arrival was exactly on time, which this Department cannot accept. Have you read the law all the way to the end?",
			MissingWitness:   "Your appeal names no witness. Someone has to be kept waiting, and it cannot be nobody.",
			SelfWitness:      "You cannot vouch for your own lateness. Everyone says they were only five minutes late.",
			WitnessUnknown:   "Your witness has never been rejected for this permit. They are, frankly, suspiciously punctual.",
			NoConsent:        "Your witness has not signed an authorization naming you yet. Give them time. Give them a lot of time.",
			ConsentRevoked:   "Your witness revoked their authorization. They said they would be there. They were not.",
			Approved:         "Your appeal conforms, eventually. You are now permitted to be fashionably late. Please arrive whenever.",
			Hint:             "Punctuality is penalised here. The Department reads every law to the very end; it simply takes a while.",
		}
	}
	panic("permit index out of range")
}

// lookupPermit returns the permit definition and its index for a known ID.
func lookupPermit(id string) (permitDef, int, bool) {
	for i, pid := range permitIDs {
		if pid == id {
			return permitByIndex(i), i, true
		}
	}
	return permitDef{}, -1, false
}

// lawCode returns the code of law n (1-based) for a permit, e.g. "G-04".
func lawCode(p permitDef, n int) string {
	return p.LawPrefix + "-0" + itoa(n)
}

// reasonLaw maps a reason code to the law it is grounded in.
func reasonLaw(p permitDef, reason string) string {
	switch reason {
	case ReasonPriorRejection:
		return lawCode(p, 1)
	case ReasonWrongForm:
		return lawCode(p, 2)
	case ReasonWrongDeclaration:
		return lawCode(p, 3)
	case ReasonMissingWitness, ReasonSelfWitness, ReasonWitnessUnknown, ReasonNoConsent, ReasonConsentRevoked, ReasonPoolEmpty:
		return lawCode(p, 4)
	case ReasonApproved:
		return lawCode(p, 5)
	}
	return lawCode(p, 1)
}

// reasonText returns the department's copy for a reason code.
func reasonText(p permitDef, reason string) string {
	switch reason {
	case ReasonPriorRejection:
		return p.Initial
	case ReasonWrongForm:
		return p.WrongForm
	case ReasonWrongDeclaration:
		return p.WrongDeclaration
	case ReasonMissingWitness:
		return p.MissingWitness
	case ReasonSelfWitness:
		return p.SelfWitness
	case ReasonWitnessUnknown:
		return p.WitnessUnknown
	case ReasonNoConsent:
		return p.NoConsent
	case ReasonConsentRevoked:
		return p.ConsentRevoked
	case ReasonPoolEmpty:
		return poolEmptyText
	case ReasonApproved:
		return p.Approved
	}
	return ""
}

// nextStep is the plain-language advice printed under a notice.
func nextStep(p permitDef, reason string) string {
	switch reason {
	case ReasonPriorRejection:
		return "Read laws " + lawCode(p, 2) + " to " + lawCode(p, 4) + ". Then ask another rejected applicant to authorize you as a witness, or claim an open offer with the witness POOL."
	case ReasonWrongForm:
		return "Consult law " + lawCode(p, 2) + " and your docket number. Check your next try for free with PreviewAppeal."
	case ReasonWrongDeclaration:
		return "Consult law " + lawCode(p, 3) + " and your docket number. Check your next try for free with PreviewAppeal."
	case ReasonMissingWitness, ReasonWitnessUnknown:
		return "Name a witness who has also been rejected for this permit (law " + lawCode(p, 4) + ")."
	case ReasonSelfWitness:
		return "Name a different citizen as your witness. The pool never pairs you with your own offer."
	case ReasonPoolEmpty:
		return "Wait for another rejected citizen to sign OfferPublicWitness, or name a witness who authorized you."
	case ReasonNoConsent:
		return "Your witness must first sign AuthorizeWitness naming your address."
	case ReasonConsentRevoked:
		return "Ask your witness to sign AuthorizeWitness again, or find another witness."
	case ReasonApproved:
		return "Present this certificate wherever touching, opining, being busy or arriving late is regulated."
	}
	return ""
}

// clue is the Clerk's note printed under a WRONG_FORM or WRONG_DECLARATION
// notice. It escalates with the appeal number: first the law, then where
// the Reckoning is kept, then the Reckoning itself. Every clue cites a law
// or clause, so the chain can be followed from the source alone. It returns
// "" for other reasons.
func clue(p permitDef, reason string, attempt, d int) string {
	if reason != ReasonWrongForm && reason != ReasonWrongDeclaration {
		return ""
	}
	law, schedule, clause := lawCode(p, 2), "Schedule A", "R-2"
	if reason == ReasonWrongDeclaration {
		law, schedule, clause = lawCode(p, 3), "Schedule B", "R-3"
	}
	dk := itoa(d)
	switch {
	case attempt <= 2:
		return "Law " + law + " requires the entry of " + schedule + " assigned to your docket, " + dk +
			". The Department does not hand out answers. It hands out schedules."
	case attempt <= 4:
		s := schedule + " is not printed on any page of this website. It is printed in the law itself: " +
			"this realm's Source tab, file rules.gno, under THE CLERK'S RECKONING, clause " + clause + " (General provision §10)."
		if reason == ReasonWrongDeclaration && p.LaterDeclarationShift != 0 {
			s += " Also, this department's law has " + itoa(len(p.Laws)) + " articles. Most citizens stop reading at five."
		}
		return s
	}
	if reason == ReasonWrongForm {
		return "Clerk's pity, clause R-2: your docket is " + dk + ". Keep the remainder after dividing it by 8 and count that many entries into " +
			"Schedule A, starting from zero. The Clerk will deny having said this."
	}
	s := "Clerk's pity, clause R-3: your docket is " + dk + ". Divide it by 8, drop the remainder, keep the remainder of that after dividing by 8 again, " +
		"and count that many entries into Schedule B, starting from zero."
	if p.LaterDeclarationShift != 0 {
		s += " Then obey General provision §9: the later-numbered law prevails, and law " + lawCode(p, len(p.Laws)) +
			" moves you " + itoa(p.LaterDeclarationShift) + " entry further along (after the last entry comes the first)."
	}
	return s + " The Clerk will deny having said this."
}

// witnessView is the minimum the evaluator needs to know about a witness.
type witnessView struct {
	Named        bool // a witness address was supplied
	Self         bool // the witness is the appellant
	HasRejection bool // the witness has a recorded rejection for this permit
	HasConsent   bool // a consent record exists for (appellant, witness)
	Active       bool // that consent is active (not revoked, not consumed)
	Revoked      bool // that consent was revoked
	Pool         bool // the witness was claimed from the pool (witness "POOL")
	PoolEmpty    bool // no open offer by another citizen was in the pool
}

// evaluateAppeal applies laws X-02 to X-04 in the published precedence and
// returns the resulting reason code. The form and declaration are checked
// against what the Clerk's Reckoning assigns to applicant. It is pure: the
// caller decides what to persist. Both Appeal and PreviewAppeal use this
// single implementation.
func evaluateAppeal(p permitDef, applicant address, form, declaration string, w witnessView) string {
	wantForm, wantDeclaration := reckon(p, applicant)
	if form != wantForm {
		return ReasonWrongForm
	}
	if declaration != wantDeclaration {
		return ReasonWrongDeclaration
	}
	if !w.Named {
		return ReasonMissingWitness
	}
	if w.Self {
		return ReasonSelfWitness
	}
	if w.PoolEmpty {
		return ReasonPoolEmpty
	}
	if !w.HasRejection {
		return ReasonWitnessUnknown
	}
	if !w.HasConsent {
		return ReasonNoConsent
	}
	if !w.Active {
		if w.Revoked {
			return ReasonConsentRevoked
		}
		return ReasonNoConsent
	}
	return ReasonApproved
}

// isAnswerShape reports whether s is an acceptable form/declaration value:
// at most MaxAnswerLen bytes of printable ASCII. Shape only, not correctness.
func isAnswerShape(s string) bool {
	if len(s) > MaxAnswerLen {
		return false
	}
	for i := 0; i < len(s); i++ {
		c := s[i]
		if c < 0x20 || c > 0x7e {
			return false
		}
	}
	return true
}

// isCanonicalAddress reports whether s is a valid, lowercase g1 address.
// Requiring the canonical lowercase form keeps one key per account.
func isCanonicalAddress(s string) bool {
	if len(s) < 3 || len(s) > 64 || s[0] != 'g' || s[1] != '1' {
		return false
	}
	for i := 0; i < len(s); i++ {
		c := s[i]
		if !((c >= 'a' && c <= 'z') || (c >= '0' && c <= '9')) {
			return false
		}
	}
	return address(s).IsValid()
}
