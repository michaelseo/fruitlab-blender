#!/bin/bash
# Démarrage de l'image Fruit Lab sur RunPod : clé SSH du compte (variable PUBLIC_KEY injectée par RunPod
# quand la machine est créée avec startSsh), serveur SSH, puis attente des commandes.
mkdir -p /root/.ssh
chmod 700 /root/.ssh
if [ -n "${PUBLIC_KEY:-}" ]; then
  echo "$PUBLIC_KEY" >> /root/.ssh/authorized_keys
  chmod 600 /root/.ssh/authorized_keys
fi
ssh-keygen -A >/dev/null 2>&1
# minuterie d'autodestruction armée dès le démarrage, sans attendre l'installation (incident du 2026-12-02 :
# PC en veille avant la connexion SSH -> la minuterie d'installer_pod.sh n'a jamais été armée)
if command -v runpodctl >/dev/null 2>&1 && [ -n "${RUNPOD_POD_ID:-}" ] && [ -n "${FRUITLAB_MAX_MIN:-}" ]; then
  nohup bash -c "sleep $(( (FRUITLAB_MAX_MIN + 5) * 60 )); runpodctl pod delete $RUNPOD_POD_ID || runpodctl remove pod $RUNPOD_POD_ID" >/dev/null 2>&1 &
fi
/usr/sbin/sshd
sleep infinity
