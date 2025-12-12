# FakeVPS - Environnement d'apprentissage Linux

Un serveur Linux conteneurisé pour apprendre et pratiquer l'administration système, Apache, Nginx et SSL/TLS sans avoir besoin d'un véritable VPS.

## 🚀 Installation

```bash
# Télécharger et lancer le conteneur
docker pull ayyubmgc/fakevps
docker run -d -p 2222:22 --name myvps ayyubmgc/fakevps

# Se connecter via SSH
ssh root@localhost -p 2222
```

**Mot de passe :** `root`


👉 [Ressource utile ](cours.md)
