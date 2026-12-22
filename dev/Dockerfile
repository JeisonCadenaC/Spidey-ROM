# Entorno de compilación: misma base que .github/workflows/ci.yml (ubuntu-24.04 + JDK 17)
FROM ubuntu:24.04

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -yq --no-install-recommends \
        7zip attr bc brotli build-essential ca-certificates ccache clang cmake cpio curl \
        ffmpeg file fuse3 git golang-go libbrotli-dev libbz2-dev libfuse3-dev libgtest-dev \
        liblz4-dev liblzma-dev libpcre2-dev libprotobuf-dev libselinux1-dev libunwind-dev \
        libusb-1.0-0-dev libzstd-dev lld llvm lz4 openjdk-17-jdk-headless perl pkg-config \
        protobuf-compiler python3 python3-pip python3-venv rsync sudo unzip uuid-dev webp \
        xxd zip zlib1g-dev zstd \
    && rm -rf /var/lib/apt/lists/*

# Ubuntu 24.04 ya trae el usuario "ubuntu" (uid 1000). extract_fw necesita sudo.
# verifypw=any: "ubuntu" también está en el grupo sudo, y sin esto "sudo -v" pide contraseña.
RUN printf 'ubuntu ALL=(ALL) NOPASSWD:ALL\nDefaults:ubuntu verifypw=any\n' > /etc/sudoers.d/ubuntu \
    && chmod 440 /etc/sudoers.d/ubuntu && visudo -c \
    && mkdir -p /work && chown ubuntu:ubuntu /work

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod 755 /usr/local/bin/entrypoint.sh

USER ubuntu
# UTF-8: apktool trae ficheros de prueba con nombres Unicode
ENV HOME=/work/home LANG=C.UTF-8
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
