# DoraHacks BUIDL page

Copy each field as it is. The links are the same as in
[`submission.md`](submission.md).

## The two lines at the top of Details (required since 2026-12-11)

The organizers ask every build that received GNOT to put these two lines at
the top of My BUIDLs → the build → Edit → Details.

```text
Mainnet deployment link: https://gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2
Mainnet realm or package path: gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2
```

## Project name

```text
Bureau 404
```

## One-sentence pitch

```text
A game where the government rejects everyone - you get a case number and contradictory rules, and you have to find the loophole on chain.
```

## Short description

```text
A game where the government rejects everyone. You apply for a Permit to Touch Grass and get a rejection letter with a case number. The rules turn that number into two answers, but two of the rules contradict each other, and you work out which one wins. Copying a friend fails, because your answers are your own. Get it right and the contract approves you by itself: no clerk, no admin. Other contracts on gno.land can then check your permit. It is live on gno.land mainnet, with a free copy of the same code on the Onyx testnet, and you can win alone with one wallet.
```

## Long description

````markdown
**A game where the government rejects everyone - you get a case number and contradictory rules, and you have to find the loophole on chain.**

Play it now: https://playbureau404.up.railway.app
Watch the 80-second demo: https://x.com/0xileri/status/2129921085680304186

## Why

Smart contracts are public, but almost nobody reads them. People click, sign and hope. Bureau 404 turns reading the rules into the game. The contract is the law, the laws contradict each other, and the only way to get approved is to read them.

## How a game goes

1. **Apply.** You ask for permission to touch grass. You are rejected, in a real transaction, with a numbered letter and a case number.
2. **Find the loophole.** The rules turn your case number into two answers: a form and a place. One rule sends you to one list, a later rule sends you to another. Which one wins?
3. **Appeal.** A stranger from the public Witness Pool vouches for you, and the contract approves you by itself.
4. **Use your permit.** The Grass Club is a separate contract. It asks the Bureau about you in the same transaction and lets you in.

Steps 1 to 4 take three signatures with one wallet.

## What is different about it

- **Your answers are your own.** Your case number comes from your address, the permit and the block you applied in. Send a friend's correct form and you are rejected for `BORROWED_PAPERWORK`.
- **Six departments, six different tricks.** Four opened at launch: laws that conflict, words that do not mean what you think, an office that closes for lunch, and a form that counts itself.
- **Two open by themselves,** on 14 December and 18 December 2026. The dates are fixed in the deployed source, so nobody has to send a transaction.
- **Nobody runs it.** There are no admin keys, no custody of funds and no token. The contract never stores text a player typed.
- **Other contracts can use the permits.** Any realm can require one with one call:

```go
if d := permitcheck.Require(bureau.HasPermit, caller.Address().String(), "grass"); d != "" {
	return d
}
```

## Why gno.land

The source code is readable on chain, so the source code can be the puzzle. Some of the lists you need are printed on the contract's pages, and others are only in its source files. The pages are Markdown written by the contract itself. There is no backend, indexer, database or oracle.

## How judges can verify

JUDGES.md lists every claim with the exact command, the expected output and a transaction link: https://github.com/0xileri/bureau404/blob/main/JUDGES.md

It starts with a 2-minute quickstart. One script, `scripts/check-judges.sh`, reads the live claims from the public chain and prints PASS or FAIL, with no wallet and nothing to install beyond bash, curl and awk.

## Known limits

- The Witness Pool can run dry. We stocked it ourselves, and players add to it.
- Anyone can work out anyone's answers from public data. That is the design: what fails is copying.
- An address is not a person, and the Grass Club is our own example, not outside adoption.

Built by 0xileri with AI coding help from Claude. The voice in the demo video is synthetic.

Bureau 404 is satire. It is not a real government, an identity authority or an official gno.land product, and its permits confer no rights.
````

## Demo video

```text
https://x.com/0xileri/status/2129921085680304186
```

If the form accepts only YouTube links, use the same video at
`https://youtu.be/bFsBUmqyXok`.

## Repository

```text
https://github.com/0xileri/bureau404
```

## Live links

```text
Play: https://playbureau404.up.railway.app
Mirror: https://0xileri.github.io/bureau404/
Bureau v2 on mainnet: https://gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2
permitcheck on mainnet: https://gno.land/p/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/permitcheck
Grass Club v2 on mainnet: https://gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2 (in the approval review queue)
Bureau v2 on Onyx: https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2
Grass Club v2 on Onyx: https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2
permitcheck on Onyx: https://onyx.testnets.gno.land/p/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/permitcheck
```

## Realm path

```text
gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2
```

## Tech list

```text
Gno (v1.8.0-rc.1) on gno.land mainnet (gnoland-1) and the Onyx testnet (onyx-1)
bureau2 - the Bureau v2 realm: laws, case numbers, appeals, Witness Pool, pages (gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2)
grassclub2 - the Grass Club v2 realm, which admits permit holders only (gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2)
permitcheck - a pure package any realm can use to require a permit (gno.land/p/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/permitcheck)
gno.land/p/nt/bptree/v0 - the on-chain B+tree package we import
gnoweb - shows the realm's own Markdown pages
Adena - the browser wallet that signs
Plain HTML, CSS and JavaScript for the website, with no build step
```

## How judges can verify

```text
Every claim has an exact command, the expected output and a transaction link in JUDGES.md, which starts with a 2-minute quickstart: https://github.com/0xileri/bureau404/blob/main/JUDGES.md
```
