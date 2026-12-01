# Image RunPod de Fruit Lab : Blender 5.3.0 (même version que le PC), ffmpeg, bibliothèques d'affichage
# et accès SSH, déjà installés. Une machine louée est prête en quelques secondes, sans les 1 à 9 minutes
# d'installation (apt-get + téléchargement de Blender) constatées avec l'image générique runpod/pytorch.
# Légère (~1,5 Go, sans CUDA ni PyTorch) : téléchargement rapide par l'hôte, quelle que soit la machine.
# Fabriquée et publiée par GitHub Actions (voir .github/workflows/image-runpod.yml).
FROM ubuntu:24.04

ARG BLENDER_VERSION=5.3.0
ENV DEBIAN_FRONTEND=noninteractive \
    NVIDIA_DRIVER_CAPABILITIES=all \
    NVIDIA_VISIBLE_DEVICES=all

RUN set -eux; \
    printf 'Acquire::Retries "5";\nAcquire::http::Timeout "30";\n' > /etc/apt/apt.conf.d/80-retries; \
    # archive.ubuntu.com injoignable depuis les machines de GitHub (constaté le 2026-12-01, 152 s d'attente) :
    # miroir Ubuntu d'Azure, où tournent ces machines
    sed -i -e 's|http://archive.ubuntu.com|http://azure.archive.ubuntu.com|g' \
           -e 's|http://security.ubuntu.com|http://azure.archive.ubuntu.com|g' /etc/apt/sources.list.d/ubuntu.sources; \
    apt-get update; \
    apt-get install -y --no-install-recommends openssh-server ca-certificates wget xz-utils; \
    apt-get install -y --no-install-recommends ffmpeg; \
    apt-get install -y --no-install-recommends libglvnd0 libegl1 libgl1 libxi6 libxxf86vm1 libxfixes3 \
      libxrender1 libxkbcommon0 libxkbcommon-x11-0 libsm6 libice6 libvulkan1 libx11-6 libxext6; \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /opt/blender \
 && wget -q "https://download.blender.org/release/Blender5.3/blender-${BLENDER_VERSION}-linux-x64.tar.xz" -O /tmp/b.tar.xz \
 && tar -xf /tmp/b.tar.xz -C /opt/blender --strip-components=1 \
 && rm /tmp/b.tar.xz \
 && /opt/blender/blender --version | head -1

# Eevee sans écran : aiguillage d'EGL et de Vulkan vers le pilote NVIDIA (bibliothèques montées par l'hôte)
RUN mkdir -p /usr/share/glvnd/egl_vendor.d /usr/share/vulkan/icd.d \
 && echo '{"file_format_version":"1.0.0","ICD":{"library_path":"libEGL_nvidia.so.0"}}' \
      > /usr/share/glvnd/egl_vendor.d/10_nvidia.json \
 && echo '{"file_format_version":"1.0.0","ICD":{"library_path":"libGLX_nvidia.so.0","api_version":"1.3"}}' \
      > /usr/share/vulkan/icd.d/nvidia_icd.json

# runpodctl : la machine peut se supprimer elle-même (minuterie de sécurité de installer_pod.sh)
RUN wget -q "https://github.com/runpod/runpodctl/releases/latest/download/runpodctl-linux-amd64" \
      -O /usr/local/bin/runpodctl && chmod +x /usr/local/bin/runpodctl || echo "runpodctl non installé"

RUN mkdir -p /var/run/sshd /root/.ssh && chmod 700 /root/.ssh \
 && sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin prohibit-password/' /etc/ssh/sshd_config \
 && sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config

COPY demarrage.sh /demarrage.sh
RUN sed -i 's/\r$//' /demarrage.sh && chmod +x /demarrage.sh && echo "blender ${BLENDER_VERSION}" > /opt/fruitlab_image
CMD ["/demarrage.sh"]
