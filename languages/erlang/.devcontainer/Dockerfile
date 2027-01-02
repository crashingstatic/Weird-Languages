# Student container for the Erlang module of the Paradigms Course. It has Erlang, and nothing else.
#
# Build it from languages/erlang/, not from this folder:
#   docker build -f .devcontainer/Dockerfile -t weird-langs:erlang .

# The official Erlang image, for amd64 and arm64. The digest keeps it at the exact version the
# exercises were tested with.
FROM erlang:29.2.1-slim@sha256:750997bf21a2fd5d619fc739c7ef4655d6294754da862793b802715dbddc566d

# --- Non-root user, with a home folder, which Erlang needs to start several nodes ---
RUN groupadd --gid 1000 student && \
    useradd --uid 1000 --gid 1000 --create-home --shell /bin/bash student && \
    mkdir -p /workspaces/erlang && \
    chown student:student /workspaces/erlang

ENV LANG=C.UTF-8
USER student
WORKDIR /workspaces/erlang

CMD ["bash"]
