FROM debian:12

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    gcc-multilib \
    g++-multilib \
    binutils \
    make \
    autoconf \
    autoconf-archive \
    gawk \
    automake \
    bison \
    flex \
    gettext \
    autopoint \
    pkg-config \
    python3 \
    python3-dev \
    help2man \
    texinfo \
    xorriso \
    mtools \
    dosfstools \
    cpio \
    libfreetype6-dev \
    libdevmapper-dev \
    liblzma-dev \
    libzstd-dev \
    libfuse3-dev \
    libparted-dev \
    libefiboot-dev \
    libefivar-dev \
    git \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace

CMD ["/bin/bash"]
