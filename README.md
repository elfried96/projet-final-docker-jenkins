# Projet final : Docker et Jenkins

Projet final du module DevOps & CI, ECE Paris, MSc M1 2026/2027.

Groupe : Elfried KINZOUN, Abdoul Jalil DIABY, Doriane Jessica Olawole ZOMAHOUN.

Le script `sum.py` additionne deux nombres passés en arguments. Il est exécuté dans un conteneur Docker, et un pipeline Jenkins automatise la construction de l'image, les tests, la publication sur Docker Hub et le nettoyage.

## Contenu

| Fichier | Rôle |
|---|---|
| `sum.py` | Script Python qui additionne deux nombres |
| `Dockerfile` | Image `python:3.13.0-alpine3.20` qui contient `sum.py` et reste active |
| `test_variables.txt` | Jeu de tests : deux nombres et la somme attendue par ligne |
| `Jenkinsfile` | Pipeline : Build, Run, Test, Deploy, puis section `post` |
| `.dockerignore` | Limite le contexte de build au strict nécessaire |

## Partie 1 : Docker

```bash
docker build -t sum-app .
docker run -it --rm sum-app python /app/sum.py 5 10
```

Lancé sans commande, le conteneur reste actif (`tail -f /dev/null`), ce qui permet à Jenkins d'y exécuter le script avec `docker exec`.

## Partie 2 : Jenkins

Job de type Pipeline dont le script est le `Jenkinsfile` de ce dépôt. Son premier stage, Checkout, clone ce dépôt (branche `main`) dans le dossier de travail de Jenkins ; le job peut aussi être configuré en « Pipeline script from SCM » sur ce dépôt. Prérequis sur la machine Jenkins :

- l'utilisateur `jenkins` appartient au groupe `docker` ;
- un identifiant Jenkins de type « Username with password », d'ID `dockerhub`, contient le nom d'utilisateur Docker Hub et un jeton d'accès.

## Image publiée

```bash
docker pull elfried96/sum-app:latest
docker run --rm elfried96/sum-app python /app/sum.py 5 10
```
