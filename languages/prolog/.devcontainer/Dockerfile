# Student container for the Prolog module of the Paradigms Course. It has SWI-Prolog, and nothing
# else.
#
# Build it from languages/prolog/, not from this folder:
#   docker build -f .devcontainer/Dockerfile -t weird-langs:prolog .

# The official SWI-Prolog image, for amd64 and arm64. The digest keeps it at the exact version
# the exercises were tested with.
FROM swipl:11.0.4@sha256:6a57368c70ee23e7db8a272d23c490401fa35b679b0c248b04813a5922524b8b

RUN apt-get update && \
    apt-get install -y --no-install-recommends less && \
    rm -rf /var/lib/apt/lists/*

# --- Non-root user ---
RUN groupadd --gid 1000 student && \
    useradd --uid 1000 --gid 1000 --create-home --shell /bin/bash student && \
    mkdir -p /workspaces/prolog && \
    chown student:student /workspaces/prolog

USER student
WORKDIR /workspaces/prolog

CMD ["bash"]
