# O CI passa o digest exato de oven/bun:latest e a versão exata do yt-dlp (ver .github/workflows/docker-image.yml).
# Para fixar o Bun num build próprio: --build-arg BUN_IMAGE=oven/bun:1.5.0
ARG BUN_IMAGE=oven/bun:latest
FROM ${BUN_IMAGE} AS install
ENV HOME=/app
WORKDIR /app

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=America/Sao_Paulo
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

# Instalar dependências do sistema
RUN apt-get update
RUN apt-get install -y --no-install-recommends \
    curl \
    python3 \
    python3-pip \
    ffmpeg \
    webp \
    build-essential \
    libcairo2-dev \
    libpango1.0-dev \
    libjpeg-dev \
    libgif-dev \
    librsvg2-dev \
    pkg-config \
    xfonts-utils \
    wget \
    cabextract \
    apt-transport-https \
    ca-certificates \
    gnupg \
    libmspack0

RUN wget http://ftp.de.debian.org/debian/pool/contrib/m/msttcorefonts/ttf-mscorefonts-installer_3.8_all.deb \
    && dpkg -i ttf-mscorefonts-installer_3.8_all.deb

# O Deno resolve os desafios de JavaScript do YouTube. O yt-dlp só dá suporte ao Bun até a 1.3.14
# (https://github.com/yt-dlp/yt-dlp/issues/16766), então sem o Deno um Bun mais novo quebraria o YouTube.
ARG YT_DLP_VERSION=
RUN pip3 install --break-system-packages --no-cache-dir --pre "yt-dlp[default,curl-cffi,deno]${YT_DLP_VERSION:+==${YT_DLP_VERSION}}"


RUN apt-get clean && rm -rf /var/lib/apt/lists/*

RUN groupadd app && useradd -g app -s /bin/bash -G audio,video app \
    && mkdir -p /app && chown -R app:app /app

USER app
CMD ["/bin/bash"]