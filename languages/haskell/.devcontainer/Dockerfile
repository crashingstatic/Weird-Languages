# Student container for the Haskell module of the Paradigms Course.
# It has GHC, cabal and the test libraries, already built. Nothing else.
#
# Build it from languages/haskell/, not from this folder:
#   docker build -f .devcontainer/Dockerfile -t weird-langs:haskell .

# The official Haskell image, for amd64 and arm64. The digest keeps it at the exact
# version the exercises were tested with (GHC 9.10.3, cabal 3.14.1.1).
FROM haskell:9.10.3-slim-bookworm@sha256:61f92129747dfe41ce9d701e7b1ed04cdd82248466abc8757067fe5fab748633

RUN apt-get update && \
    apt-get install -y --no-install-recommends less && \
    rm -rf /var/lib/apt/lists/*

# --- Non-root user ---
RUN groupadd --gid 1000 student && \
    useradd --uid 1000 --gid 1000 --create-home --shell /bin/bash student && \
    mkdir -p /workspaces/haskell && \
    chown student:student /workspaces/haskell

USER student
WORKDIR /workspaces/haskell

# Let the student install more tools without sudo.
ENV PATH="/home/student/.local/bin:${PATH}"

# Build the test libraries now, so the first test starts quickly and works offline. They
# go in the home folder because your own folder is mounted over /workspaces/haskell.
ENV COURSE_BUILD_DIR=/home/student/course-build
COPY --chown=student:student check haskell-course.cabal cabal.project ./
RUN ./check --setup

CMD ["bash"]
