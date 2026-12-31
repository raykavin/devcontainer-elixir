# ELIXIR_OTP and TZ are injected by docker-compose.yml. ELIXIR_OTP is a tag of
# the official elixir image and names a compatible Elixir and Erlang/OTP pair.
ARG ELIXIR_OTP=1.20-otp-29

FROM elixir:${ELIXIR_OTP} AS toolchain

# There is no prebuilt Elixir dev container image. The generic one provides the
# vscode user, sudo, Git and a C compiler (for dependencies with NIFs).
FROM mcr.microsoft.com/devcontainers/base:2-trixie AS development

ARG ELIXIR_OTP=1.20-otp-29
ARG TZ=America/Belem

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=${TZ}
# The BEAM needs a UTF-8 locale
ENV LANG=C.UTF-8
# One Mix home per toolchain inside the mix_home volume: archives (Hex, phx_new)
# and Dialyzer PLTs built for one Erlang/OTP release can fail on another
ENV MIX_HOME=/home/vscode/.mix/${ELIXIR_OTP}
# ElixirLS compiles itself with Mix.install; keep the result across rebuilds
ENV MIX_INSTALL_DIR=/home/vscode/.mix/${ELIXIR_OTP}/installs
# Keep the IEx history between sessions
ENV ERL_AFLAGS="-kernel shell_history enabled"

# inotify-tools: file events for code reloaders and test watchers.
# libodbc2 and libsctp1: loaded by the matching OTP applications.
RUN apt-get update && apt-get install -y --no-install-recommends \
    fish inotify-tools libodbc2 libsctp1 \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Erlang/OTP, Elixir and rebar3
COPY --from=toolchain /usr/local/ /usr/local/

RUN ln -snf /usr/share/zoneinfo/${TZ} /etc/localtime \
    && echo ${TZ} > /etc/timezone

# New named volumes copy the ownership of these directories
RUN install -d -o vscode -g vscode /home/vscode/.mix /home/vscode/.hex /home/vscode/.claude

# fish becomes the default shell in make setup-shell, after the image is built.
# Changing it here breaks tools that run `su vscode -c "..."` with a POSIX script.

USER vscode

CMD ["fish"]
