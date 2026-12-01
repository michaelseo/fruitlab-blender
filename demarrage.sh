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
/usr/sbin/sshd
sleep infinity
