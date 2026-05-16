FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive
ENV WINEDEBUG=-all
ENV WINEPREFIX=/home/container/.wine
ENV DISPLAY=:99

RUN dpkg --add-architecture i386 && \
    apt update && \
    apt install -y \
        wine \
        wine32 \
        wine64 \
        winbind \
        xvfb \
        ca-certificates \
        curl \
        procps \
        tini \
        bash \
        findutils && \
    apt clean && \
    rm -rf /var/lib/apt/lists/*

RUN useradd -m -d /home/container -s /bin/bash container

USER container
WORKDIR /home/container

RUN mkdir -p /home/container/.wine/drive_c/users/container/AppData/Local/Plutonium

COPY start.sh /start.sh

USER root
RUN chmod +x /start.sh
USER container

ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["/start.sh"]
