# The Lawbook (plain language)

This is the policy Bureau 404 v2 enforces, written for people who would
rather not read Gno. The authoritative version is the realm's source:
`gno/bureau2/rules.gno` (the laws), and the Official Gazette files
`schedules.gno`, `definitions.gno` and `errata.gno`. The realm serves the laws
on chain at `<realm>:laws` and `<realm>:laws/<permit>`, and the Gazette
through gnoweb's Source tab. Bureau 404 is fiction; none of this has any legal
meaning.

This page explains the rules and walks through one permit for one fixed test
address. It does not reprint the Gazette-only schedules: finding them is the
game.

## General Provisions

These apply to every department. They are rendered verbatim at `<realm>:laws`.

| § | Name | In plain language |
|---|---|---|
| 1 | Personal Jurisdiction | Your answers come from your own Case Reference. Someone else's correct answer is void for you (`BORROWED_PAPERWORK`). |
| 2 | Rejection is a record | Every rejection is a numbered public notice, kept forever. |
| 3 | Signature | You sign every act yourself, from your wallet. Acts relayed through another realm are refused. |
| 4 | Lex Posterior | When two laws of one department conflict, the higher-numbered law wins. |
| 5 | Definitions | Words defined in `definitions.gno` mean what the definition says, however unreasonable. |
| 6 | Errata | Errata in `errata.gno` override the text they correct. |
| 7 | Witnesses | Every appeal needs a witness who holds a file for the same permit: a citizen who authorized you, or a stranger from the Witness Pool. Never yourself. |
| 8 | Limits | Eight appeals per file. An exhausted file can be reopened after 1,000 blocks, with a new Case Reference. |
| 9 | No Administrator | Nobody can change the rules, approve anyone by hand or revoke anything. New departments open on dates fixed in the source. |

## Your Case Reference

`Apply` stores the block height of your application and shows your Case
Reference, for example `G-4719-8203`: the department's letter, then eight
digits. The digits are computed, never stored:

```
h    = sha256(applicant + "|" + permitID + "|" + applyHeight + "|" + PolicySalt)
d[i] = h[i] % 10, for i = 0..7
```

`PolicySalt` is the public constant `B404-V2-THE-STAMP-IS-THE-POINT` in
`rules.gno`. Digits are counted as humans count (Definition D-3): the "first
digit" is the leftmost one. Schedule rows are labelled 0 to 9, and a digit
picks the row with its value.

Anyone can recompute anyone's digits: the inputs are public. That is
deliberate; the puzzle is reading the law, not keeping a secret (see
[security.md](security.md)). What you cannot do is copy someone else's
answers: they are computed from their address and their application height,
so they are wrong for you.

`ReopenFile` gives an exhausted file a new application height, and so a new
Case Reference and new answers.

## The departments

| # | Permit ID | Certificate | Department | What it teaches | Opens |
|---|---|---|---|---|---|
| 0 | `grass` | Permit to Touch Grass | Outdoor Affairs | conflict of laws (§4) | at deployment |
| 1 | `opinion` | License to Have an Opinion | Public Discourse | defined terms and errata (§5, §6) | at deployment |
| 2 | `busy` | Certificate of Being Unemployed but Busy | Employment & Leisure | a block-height window, and lunch | at deployment |
| 3 | `forms` | Permit to Fill Out Forms | Forms and Formality | a self-referential form | at deployment |
| 4 | `procrastinate` | Licence to Procrastinate | Deferred Matters | an inverse window, a minimum delay and an erratum | 2026-12-14 00:00 UTC (unix `1797206400`) |
| 5 | `exit` | Exit Visa | Departures | composition: your own credentials are inputs | 2026-12-18 01:00 UTC (unix `1797555600`) |

Opening is checked against block time. No transaction or key opens a
department. Before it opens, its laws are already published, and every write
returns `ERROR:NOT_YET_OPEN opens_at=<unix>`.

Each department's laws follow one pattern:

1. **Prior rejection.** Your first `Apply` is always rejected
   (`PRIOR_REJECTION_REQUIRED`). This is the first step, not a failure.
2. **Form.** A law names a schedule and a digit of your Case Reference.
3. **Declaration.** Another law does the same, or describes a rule.
4. **Witness.** General Provision §7.
5. **Issuance.** One credential per citizen, never transferred or revoked.

Where the schedule is not printed on the department's lawbook page, the page
says "published in the Official Gazette" and links to the Source tab. Only the
grass schedules (A, B, L) and the busy Duty Roster (R) are printed on chain.

Things worth knowing before you start:

- **Grass.** Read every law to the end. G-02 and G-06 disagree in winter.
- **Opinion.** Capitalised words are defined terms. Definitions can be
  corrected by errata.
- **Busy.** The Shift is the hundreds digit of the block height and changes
  every 100 blocks (about six minutes on Onyx). The Department accepts the
  current Shift or the one before it, and closes for Lunch (100 blocks) when
  the Shift equals one of your digits. An appeal during Lunch returns
  `ERROR:OFFICE_CLOSED_FOR_LUNCH reopens_at=<height>` and is not counted.
  `<realm>:permit/busy` shows the height, the Shift number and the blocks left.
- **Forms.** The form names its own length. The declaration counts appeals,
  this one included.
- **Procrastinate.** Appealing earlier than 1,000 blocks after you applied is
  `ERROR:TOO_EARLY`; appealing while the Department is open is
  `ERROR:OFFICE_OPEN`. Then there is an erratum.
- **Exit.** You need three other permits of this Bureau first
  (`ERROR:PREREQUISITES_MISSING held=<n>`). The form is built from one of
  your own credentials, the declaration from all eight digits.

## Worked example: the Permit to Touch Grass

This walkthrough uses the fixed test address
`g1v9kxjcm9ta047h6lta047h6lta047h6lzd40gh` (`testutils.TestAddress("alice")`
in the tests), applying for grass at block height 1,700,000. The test
`TestLawbookWalkthrough` in `gno/bureau2/case_test.gno` checks every number
below. Your own address and height give different digits and different
answers.

1. **Apply.** `Apply("grass")` returns
   `REJECTED:PRIOR_REJECTION_REQUIRED notice=<n> case=G-7310-2999 appeals_left=8`.
   The digits are 7 3 1 0 2 9 9 9.
2. **Read G-02.** "the form listed in Schedule A against the first digit".
   The first digit is 7, and Schedule A row 7 is `FORM-1-OF-1`.
3. **Keep reading.** G-06, Winter Filing Season: in December, January and
   February, use Schedule B against the first digit. §4 says the
   higher-numbered law wins. In winter the form is Schedule B row 7,
   `FORM-FOG-8`; from March to November it is `FORM-1-OF-1`.
4. **Read G-03.** The declaration is Schedule L against the second digit, in
   capital letters. The second digit is 3, and Schedule L row 3 is
   `UNDER-SKY`.
5. **Check for free.** `PreviewAppeal("g1v9kx...", "grass", "FORM-FOG-8",
   "UNDER-SKY", "POOL")` returns `READY_TO_FILE appeals_left_after=7`.
   Preview checks that an appeal can be filed now (file state, windows,
   witness or pool); it does not judge your answers.
6. **Appeal.** In December, `Appeal("grass", "FORM-FOG-8", "UNDER-SKY",
   "POOL")` returns `APPROVED:B404-V2-GRASS-<k> notice=<m>`.

What the Clerk says if you get it wrong (in December):

| You file | Result | Why |
|---|---|---|
| `FORM-1-OF-1`, `UNDER-SKY` | `REJECTED:SUPERSEDED_FORM` | Schedule A was right until G-06 overruled it |
| `FORM-FOG-8`, `OUTDOORS` | `REJECTED:WRONG_DECLARATION` | Schedule L row 0 is not your row |
| `FORM-DRIZZLE-7`, `UNDER-SKY` | `REJECTED:BORROWED_PAPERWORK` | That is the winter form of `testutils.TestAddress("bob")` (`G-6470-2479` at the same height), not yours |

Each rejection is a numbered notice. Notices get more helpful with each
appeal: the first three cite the law, the next three point to the law and the
Gazette file, and the last two name the digit and the schedule. They never
state the answer.

## Witnesses

Every appeal names a witness (§7), in one of two ways.

**A friend.** Your witness holds a file for the same permit (they applied, and
were rejected or approved) and signs
`AuthorizeWitness("<permit>", "<your address>")`. They can revoke it with
`RevokeWitness` until it is used; an approval uses it up. A witness can
authorize at most 20 applicants per permit.

**The Witness Pool.** Write the witness `POOL`. The appeal then takes one
offer from that permit's pool, left by a stranger with
`OfferPoolWitness("<permit>", <count>)`:

- A witness must hold a file for the permit, and offers at most 5 at a time
  per permit. A pool holds at most 50 offers.
- Your answers are judged before the pool is touched. A wrong appeal never
  uses an offer; an approval uses exactly one.
- The claim skips your own offers. If no usable offer exists, the result is
  `ERROR:POOL_EMPTY`, and nothing is recorded or counted.
- `RevokePoolWitness("<permit>")` withdraws all your open offers at once.
- The credential records the real witness, and `<realm>:verify/<credential>`
  says it came from the pool.

The pool refills when approved citizens pay it forward: every approval links
to `OfferPoolWitness`.

## Appeals, reopening and preview

- **Order of examination.** Form, then declaration, then witness. The first
  defect is the reason given, and it counts as an appeal.
- **Eight appeals per file.** After the eighth, `ReopenFile("<permit>")` is
  allowed once 1,000 blocks have passed since your last appeal. It resets your
  appeals and gives you a new Case Reference
  (`REOPENED notice=<id> case=<ref> appeals_left=8`).
- **Clean Appeal.** A file approved on its first appeal (counted from the
  application, or from the last reopening) is marked Clean Appeal on its
  certificate.
- **Preview** (`PreviewAppeal`, free through `vm/qeval`) returns
  `READY_TO_FILE appeals_left_after=<n>` or the `ERROR:*` the appeal would
  return. With a named witness it adds ` witness=<reason>` when that witness
  would be refused. It never says whether your answers are right.

## Result codes

Rejections (`REJECTED:<reason>`) are recorded as notices and count as
appeals:

| Reason | Law | Meaning |
|---|---|---|
| `PRIOR_REJECTION_REQUIRED` | `<X>-01` | Your first application. Everyone gets this. |
| `WRONG_FORM` | the form law | Not your form. |
| `WRONG_DECLARATION` | the declaration law | Not your declaration. |
| `BORROWED_PAPERWORK` | §1 | A valid entry of this permit's form schedule, but someone else's. |
| `SUPERSEDED_FORM` | G-06 | Grass: the ordinary-season form during Winter Filing Season. |
| `UNCORRECTED_TEXT` | the declaration law | The declaration follows text that an erratum corrected. |
| `PERSONAL_CHOICE` | O-02 | Opinion: a form you chose. |
| `STALE_SHIFT` | B-03 | Busy: a Shift that is neither current nor the one before. |
| `SELF_DOUBT` | F-02 | Forms: the right word with the wrong number. The result string adds `claimed=<n> actual=<length>`. |
| `OFF_BY_ONE` | F-03 | Forms: the appeal count, off by one. |
| `MISSING_WITNESS`, `SELF_WITNESS`, `WITNESS_NOT_REJECTED`, `NO_WITNESS_CONSENT`, `WITNESS_CONSENT_REVOKED` | the witness law | The witness is missing, is you, holds no file for this permit, has not authorized you, or revoked it. |
| `APPROVED` | the issuance law | `APPROVED:B404-V2-<CODE>-<sequence> notice=<m>`. |

`<X>` is the department's letter: `G`, `O`, `B`, `F`, `P`, `X`.

`ERROR:*` results record nothing, use no appeal and change no state. The
gameplay ones: `NOT_APPLIED`, `ATTEMPT_LIMIT`, `NOT_YET_OPEN`,
`OFFICE_CLOSED_FOR_LUNCH`, `TOO_EARLY`, `OFFICE_OPEN`,
`PREREQUISITES_MISSING`, `POOL_EMPTY`, `POOL_FULL`, `POOL_OFFER_LIMIT`,
`BAD_COUNT`, `APPEALS_REMAINING`, `COOLING_OFF`, `USER_SIGNATURE_REQUIRED`,
plus the `MALFORMED_*` and witness-authorization errors. `ALREADY_APPLIED:*`
and `ALREADY_ISSUED:<credential>` report a file that already exists.

## Bureau v1 (still live, unchanged)

V1 (`gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1`)
has three departments with fixed answers printed in its lawbook, named
witnesses only, and credentials `B404-V1-<PERMIT>-<n>`. Its rules are in
`gno/bureau/rules.gno` and at `<v1 realm>:laws`.
