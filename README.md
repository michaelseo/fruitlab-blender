# fruitlab-blender

Image système pour les machines louées sur RunPod : **Blender 5.3.0**, ffmpeg, bibliothèques d'affichage pour
Eevee sans écran (EGL et Vulkan vers le pilote NVIDIA) et accès SSH par clé uniquement.

Elle évite d'installer ces logiciels à chaque location (1 à 9 minutes selon la machine) : la machine est prête
en quelques secondes.

- `Dockerfile` : la recette de l'image.
- `demarrage.sh` : au démarrage, ajoute la clé SSH du compte RunPod (`PUBLIC_KEY`) et lance le serveur SSH.
- `.github/workflows/image-runpod.yml` : GitHub Actions fabrique l'image et la publie sur
  `ghcr.io/michaelseo/fruitlab-blender:5.3.0` à chaque envoi sur `main`.

Aucune donnée personnelle, aucune clé ni aucun fichier de projet dans ce dépôt.
