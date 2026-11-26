# Hosted demo

A browsable demo of Bureau 404 for people who do not have a gno.land wallet.
It is **not** the gno.land testnet deployment the hackathon requires; that is
described in [`docs/deployment.md`](../../docs/deployment.md).

What the container does (`entrypoint.sh`):

1. creates three throwaway keys that exist only inside the container;
2. starts a single-node gno.land dev chain (`gnodev local`, chain ID
   `bureau404-demo`) with the Bureau and the Grass Club loaded, at the same
   Gno version as the Onyx testnet;
3. serves gnoweb on `$PORT` (default 8888);
4. replays the smoke scenario (`scripts/smoke-test.sh`) once, so the pages
   show real notices, certificates and club members.

Properties:

- **Read-only for visitors.** Only gnoweb is exposed. The chain's RPC listens
  on `127.0.0.1` inside the container, so the Actions forms render but
  transactions cannot be sent. The free expression evaluator (for example
  `PreviewAppeal(...)`) works.
- **Ephemeral.** State is in memory. Every restart or redeploy starts a fresh
  chain and reseeds it (about a minute).
- **Safe defaults.** gnodev's unsafe `/reset` and `/reload` endpoints,
  interactive mode and file watching are off. The process runs as a non-root
  user.

Build and run locally (needs Docker):

```sh
docker build -f deploy/demo/Dockerfile -t bureau404-demo .
docker run --rm -p 8888:8888 bureau404-demo
# http://localhost:8888/r/bureau404dev/bureau404/v1
```

Railway: a service built from this repository with the Dockerfile path
`deploy/demo/Dockerfile`, the variable `PORT=8888`, and a public domain on
port 8888. `SEED=0` skips the replayed scenario.
