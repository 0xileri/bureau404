# Hosted demo of Bureau 404 (see deploy/demo/README.md).
# Build from the repository root:
#   docker build -f deploy/demo/Dockerfile -t bureau404-demo .

# --- Build the pinned Gno toolchain -----------------------------------------
FROM golang:1.25.9-bookworm AS toolchain
# Pinned to the release the Onyx testnet runs; keep in sync with scripts/env.sh.
ARG GNO_REF=v1.8.0-rc.1
ARG GNO_COMMIT=fc79041f4cd1a7b3ed4b316dc5ac14162eb78730
ENV GOTOOLCHAIN=local
RUN git clone --quiet --depth 1 --branch "$GNO_REF" https://github.com/gnolang/gno.git /gno \
	&& test "$(git -C /gno rev-parse HEAD)" = "$GNO_COMMIT" \
	&& rm -rf /gno/.git
RUN make -C /gno install.gnodev install.gnokey

# --- Runtime -----------------------------------------------------------------
FROM debian:bookworm-slim
RUN apt-get update \
	&& apt-get install -y --no-install-recommends bash ca-certificates curl \
	&& rm -rf /var/lib/apt/lists/* \
	&& useradd --create-home --uid 10001 bureau
# gnodev needs GNOROOT at run time for the standard library and examples.
COPY --from=toolchain /gno /gno
COPY --from=toolchain /go/bin/gnodev /go/bin/gnokey /usr/local/bin/
COPY gno /app/gno
COPY scripts /app/scripts
COPY deploy/demo/entrypoint.sh /app/entrypoint.sh
# The demo always serves the packages under the development namespace, even
# after the repository is switched to the deployer's address for the testnet:
# its pages (and Railway's healthcheck path) stay at /r/bureau404dev/..., and
# its links cannot be mistaken for the testnet deployment.
ARG DEMO_NAMESPACE=bureau404dev
RUN chmod +x /app/entrypoint.sh /app/scripts/*.sh \
	&& /app/scripts/set-namespace.sh "$DEMO_NAMESPACE" /app \
	&& grep -q "^module = \"gno.land/r/$DEMO_NAMESPACE/bureau404/v1\"" /app/gno/bureau/gnomod.toml \
	&& chown -R bureau:bureau /app
ENV GNOROOT=/gno \
	APP_DIR=/app \
	PORT=8888
USER bureau
EXPOSE 8888
CMD ["/app/entrypoint.sh"]
