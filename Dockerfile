# Image Python officielle imposée par le sujet (Alpine, très légère)
FROM python:3.13.0-alpine3.20

# Dossier de travail dans le conteneur (créé s'il n'existe pas)
WORKDIR /app

# Copie du script de la machine hôte vers /app dans le conteneur
COPY sum.py /app/sum.py

# Commande qui ne se termine jamais : le conteneur reste actif pour Jenkins
CMD ["tail", "-f", "/dev/null"]
