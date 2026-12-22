# Micro Bridge as a Seat Robot API server, built from its source with Free Pascal.
# README.md tells every step and why.
#
#     docker build -t micro-bridge .
#     docker run -d -p 8080:8080 micro-bridge

# ---- 1. Build mbrobot from the source in vendor/ -------------------------------------------------
# Micro Bridge's engine is 32-bit x86 assembler, so it is compiled for i386 Linux. The stage itself is
# amd64 with the i386 compiler added: in an i386 image, apt could not resolve names on GitHub's runners.
FROM debian:bookworm-slim AS build
# fp-compiler: Free Pascal 3.2.2 for i386-linux. libc6-dev: the C runtime the threads (cthreads)
# link against. python3: the build scripts.
RUN dpkg --add-architecture i386 \
 && apt-get update \
 && apt-get install -y --no-install-recommends fp-compiler:i386 fp-units-base:i386 fp-units-rtl:i386 \
        fp-units-fcl:i386 libc6-dev:i386 python3 \
 && rm -rf /var/lib/apt/lists/*
COPY vendor/ /src/
COPY build/ /port/build/
COPY port/ /port/port/
RUN sh /port/build/build.sh /src/MicroBridge_SourceCode /work /port/port

# ---- 2. The server ----------------------------------------------------------------------------------
# An ordinary x86-64 image with the 32-bit C library added: mbrobot runs natively on any x86-64
# host, and under Rosetta or QEMU on ARM.
FROM debian:bookworm-slim
ARG VERSION=dev
RUN dpkg --add-architecture i386 \
 && apt-get update \
 && apt-get install -y --no-install-recommends libc6:i386 python3 \
 && rm -rf /var/lib/apt/lists/*
COPY --from=build /work/mbrobot /opt/microbridge/bin/mbrobot
COPY systems/ /opt/microbridge/systems/
COPY vendor/MicroBridge_SourceCode/bidsys/ /tmp/vendor-bidsys/
COPY vendor/MicroBridge_SourceCode/LICENSE /opt/microbridge/LICENSE-MicroBridge
COPY vendor/MicroBridge_SourceCode/readme.txt /tmp/readme.txt
COPY server/ /opt/microbridge/server/
COPY test/ /opt/microbridge/test/
COPY LICENSE /opt/microbridge/LICENSE
# The SAY tables of the source release go over the older copies in systems/bidsys. Every table file
# gets its name in upper case: the code opens ALERT.SAY, the zip holds alert.SAY, and only Windows
# ignores the difference.
RUN for f in /tmp/vendor-bidsys/*; do \
        u=$(basename "$f" | tr 'a-z' 'A-Z'); \
        case "$u" in *.SAY) cp "$f" "/opt/microbridge/systems/bidsys/$u";; esac; \
    done \
 && echo "${VERSION}, Micro Bridge source $(grep -o '[0-9]\{4\}-[0-9]\{2\}-[0-9]\{2\}' /tmp/readme.txt | head -1)" \
        > /opt/microbridge/VERSION \
 && rm -rf /tmp/vendor-bidsys /tmp/readme.txt
ENV MB_HOME=/opt/microbridge \
    MB_PORT=8080
EXPOSE 8080
USER nobody
ENTRYPOINT ["python3", "-I", "/opt/microbridge/server/mbseat.py"]
