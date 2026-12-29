FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    PATH="/usr/games:${PATH}"

RUN apt-get update \
    && apt-get install --no-install-recommends -y \
        cowsay \
        fortune-mod \
        fortunes-min \
        netcat-openbsd \
    && useradd --system --no-create-home --home-dir /app \
        --shell /usr/sbin/nologin wisecow \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY --chown=wisecow:wisecow wisecow.sh ./wisecow.sh

RUN chmod 0755 ./wisecow.sh \
    && chown wisecow:wisecow /app

USER wisecow

EXPOSE 4499

CMD ["/app/wisecow.sh"]
