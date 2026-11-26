# The Lawbook (plain language)

This is the same policy the realm enforces, written for people who would
rather not read Gno. The authoritative version is `gno/bureau/rules.gno`
(also served on chain at `<realm>:laws`). Bureau 404 is fiction; none of this
has any legal meaning.

## The permits

| Permit ID | Department | Certificate | Form (law X-02) | Declaration (law X-03) |
|---|---|---|---|---|
| `grass` | Department of Outdoor Affairs | Permit to Touch Grass | `FORM-404` | `OUTDOORS` |
| `opinion` | Department of Public Discourse | License to Have an Opinion | `FORM-1984` | `SUBJECTIVE` |
| `busy` | Department of Employment & Leisure | Certificate of Being Unemployed but Busy | `FORM-9TO5` | `OCCUPIED` |

Answers are case-sensitive ASCII. There are no hidden passwords: reading the
law is the loophole.

## How to get a permit

1. **Apply.** `Apply("<permit>")`. You are rejected under law X-01 (prior
   rejection required). The rejection is recorded as a numbered notice. This is
   the first step, not a failure.
2. **Find a witness.** Someone else who has also applied (and so been rejected)
   for the same permit.
3. **Get authorized.** Your witness signs `AuthorizeWitness("<permit>", "<your
   address>")`. Only they can sign it and only they can revoke it, until it is
   used.
4. **Check for free.** `PreviewAppeal(you, permit, form, declaration, witness)`
   through `vm/qeval` or gnoweb's expression evaluator tells you what an appeal
   would return, without a transaction.
5. **Appeal.** `Appeal("<permit>", "<form>", "<declaration>", "<witness
   address>")`. If everything conforms, you receive a credential such as
   `B404-V1-GRASS-1`, and your witness's authorization is used up.

## General provisions

- **Signature.** Every act must be signed by the citizen performing it, from
  their own wallet (a call or their own `run` script). Acts relayed through
  another realm are refused.
- **Rejection is a record.** Rejections are committed on chain as notices.
- **Appeals.** 8 per permit, after the initial application. Every evaluated
  appeal counts, including the successful one. After the eighth, that permit
  cannot be obtained under this policy. You can still be a witness.
- **Order of examination.** Form, then declaration, then witness (named, not
  yourself, rejected for the same permit, with an active authorization naming
  you). The first defect found is the reason given.
- **Witnesses.** A witness can authorize at most 20 different applicants per
  permit; revoked and used authorizations still occupy a slot. An
  authorization that was used cannot be reissued for the same pair. An
  approved citizen can still be a witness.
- **Issuance.** At most one credential per citizen per permit, ID
  `B404-V1-<PERMIT>-<SEQUENCE>`. Credentials cannot be transferred, sold or
  revoked. A credential is genuine only if the realm's register says so.
- **Identity.** The Bureau counts wallet addresses, not people.
- **No exceptions.** There is no administrator and no amendment procedure.
  Policy V1 is fixed. A new policy would be a new realm.

## Reason codes

| Code | Law | Meaning |
|---|---|---|
| `PRIOR_REJECTION_REQUIRED` | X-01 | Your first application. Everyone gets this. |
| `WRONG_FORM` | X-02 | The form is not the one in the law. |
| `WRONG_DECLARATION` | X-03 | The declaration is not the one in the law. |
| `MISSING_WITNESS` | X-04 | No witness named. |
| `SELF_WITNESS` | X-04 | You named yourself. |
| `WITNESS_NOT_REJECTED` | X-04 | Your witness never applied for this permit. |
| `NO_WITNESS_CONSENT` | X-04 | Your witness has not authorized you. |
| `WITNESS_CONSENT_REVOKED` | X-04 | Your witness authorized you, then revoked it. |
| `APPROVED` | X-05 | Approved. |

`X` is the department's letter: `G` (grass), `O` (opinion), `B` (busy).
