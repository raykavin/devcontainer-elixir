# Production image: a self-contained release (mix release) on Debian slim.
# make build passes the toolchain selected for the dev container.
ARG ELIXIR_OTP=1.20-otp-29

FROM elixir:${ELIXIR_OTP}-slim AS build

ARG RELEASE_NAME=""

WORKDIR /build

# C compiler for dependencies with NIFs, Git for Git dependencies
RUN apt-get update && \
    apt-get install -y --no-install-recommends build-essential ca-certificates git && \
    rm -rf /var/lib/apt/lists/*

RUN mix local.hex --force && mix local.rebar --force

COPY . .

RUN RELEASE_NAME=${RELEASE_NAME} sh scripts/sh/release.sh --path /release

# Stable command name for the entrypoint and the health check
RUN ln -s "$(basename /release/releases/*/*.rel .rel)" /release/bin/app

FROM debian:trixie-slim AS runtime

ARG APP_USER_ID=1001
ARG APP_GROUP_ID=1001
ARG TZ=America/Belem

# PHX_SERVER starts the HTTP endpoint of Phoenix releases; others ignore it
ENV TZ=${TZ} \
    LANG=C.UTF-8 \
    PHX_SERVER=true

# Libraries used by the Erlang runtime, plus curl for HEALTHCHECK_URL
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        ca-certificates curl libncurses6 libsctp1 libssl3t64 libstdc++6 tzdata && \
    rm -rf /var/lib/apt/lists/*

# Set timezone
RUN ln -snf /usr/share/zoneinfo/${TZ} /etc/localtime && \
    echo ${TZ} > /etc/timezone

# Create non-root user and group
RUN groupadd -g ${APP_GROUP_ID} app && \
    useradd -u ${APP_USER_ID} -g app -d /app -s /usr/sbin/nologin app

COPY --from=build --chown=app:app /release /app
COPY --chmod=755 scripts/sh/healthcheck.sh /usr/local/bin/healthcheck.sh

USER app

WORKDIR /app

HEALTHCHECK --interval=60s --timeout=10s --start-period=15s --retries=3 \
    CMD ["/usr/local/bin/healthcheck.sh"]

# Settings come from environment variables read by config/runtime.exs
ENTRYPOINT ["/app/bin/app"]
CMD ["start"]
