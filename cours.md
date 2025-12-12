# Comprendre un serveur Linux moderne

**Apache, Nginx, services et architecture web**

---

## Table des matières

1. [Introduction : qu'est-ce qu'un serveur Linux ?](#1-introduction--quest-ce-quun-serveur-linux-)
2. [Les services système avec systemd](#2-les-services-système-avec-systemd)
3. [Les ports réseau](#3-les-ports-réseau)
4. [Apache : le serveur web historique](#4-apache--le-serveur-web-historique)
5. [Nginx : le serveur web moderne](#5-nginx--le-serveur-web-moderne)
6. [Le cycle de vie d'une requête HTTP](#6-le-cycle-de-vie-dune-requête-http)
7. [Structure d'un serveur web Linux](#7-structure-dun-serveur-web-linux)
8. [Le reverse proxy](#8-le-reverse-proxy)
9. [Héberger plusieurs sites sur un serveur](#9-héberger-plusieurs-sites-sur-un-serveur)
10. [Commandes essentielles Apache](#10-commandes-essentielles-apache)
11. [Commandes essentielles Nginx](#11-commandes-essentielles-nginx)
12. [SSL, TLS et sécurité web](#12-ssl-tls-et-sécurité-web)
13. [Les certificats SSL/TLS](#13-les-certificats-ssltls)
14. [Cryptographie asymétrique](#14-cryptographie-asymétrique)
15. [Autorités de certification](#15-autorités-de-certification)
16. [Let's Encrypt et Certbot](#16-lets-encrypt-et-certbot)
17. [Le handshake TLS](#17-le-handshake-tls)
18. [Tunnels cryptés](#18-tunnels-cryptés)
19. [VPN, SSL/TLS et SSH](#19-vpn-ssltls-et-ssh)
20. [TLS 1.3 et standards modernes](#20-tls-13-et-standards-modernes)
21. [Certificats auto-signés vs CA](#21-certificats-auto-signés-vs-ca)
22. [Résumé](#22-résumé)

---

## 1. Introduction : qu'est-ce qu'un serveur Linux ?

Un serveur Linux est avant tout un ordinateur. Lorsque vous vous connectez via SSH, vous accédez à :

- Un système d'exploitation Linux (Ubuntu, Debian, CentOS, etc.)
- Un terminal en ligne de commande
- Un système de fichiers structuré (`/`, `/home`, `/etc`, `/var`, etc.)
- Des services (programmes s'exécutant en arrière-plan)
- Des ports réseau ouverts ou fermés

**Important** : Un serveur est une machine réelle (ou virtuelle) fonctionnant sans interface graphique.

---

## 2. Les services système avec systemd

### Définition

Un **service** (ou **daemon**) est un programme qui s'exécute en arrière-plan de manière continue, indépendamment des sessions utilisateur.

### Exemples de services courants

| Service | Rôle |
|---------|------|
| `sshd` | Gestion des connexions SSH |
| `apache2` | Serveur web Apache |
| `nginx` | Serveur web Nginx |
| `mysql` | Gestionnaire de base de données |
| `docker` | Gestion des conteneurs |

### Gestion avec systemd

`systemd` est le gestionnaire de services standard sur les distributions Linux modernes.

```bash
systemctl status apache2      # Vérifier l'état du service
systemctl start apache2       # Démarrer le service
systemctl stop apache2        # Arrêter le service
systemctl restart apache2     # Redémarrer le service
systemctl enable apache2      # Activer au démarrage du système
```

> **Note** : `systemd` agit comme chef d'orchestre pour tous les services système.

---

## 3. Les ports réseau

### Concept

Un serveur écoute les connexions entrantes sur des **ports** spécifiques. Chaque port est associé à un service particulier.

### Ports standards

| Port | Usage |
|------|-------|
| 22 | SSH (connexion sécurisée) |
| 80 | HTTP (web non sécurisé) |
| 443 | HTTPS (web sécurisé) |
| 3306 | MySQL/MariaDB |
| 8000-9000 | Développement local |

### Vérifier les ports ouverts

```bash
ss -tlnp
```

Ou alternativement :

```bash
netstat -tlnp
```

### Exemple pratique

Lorsque vous accédez à `http://serveur_ip` dans un navigateur :
- Le navigateur se connecte au port 80
- Un serveur web (Apache ou Nginx) répond à la requête

---

## 4. Apache : le serveur web historique

### Présentation

Apache HTTP Server est le serveur web le plus ancien et le plus répandu. Il est stable, documenté et très compatible.

### Rôle principal

- Recevoir les requêtes HTTP des clients
- Renvoyer des pages HTML, images, fichiers statiques
- Exécuter des scripts (PHP, CGI, etc.)
- Servir des API

### Arborescence importante

| Chemin | Rôle |
|--------|------|
| `/var/www/html` | Dossier racine par défaut des sites web |
| `/etc/apache2` | Configuration principale |
| `/etc/apache2/sites-available` | Sites configurés mais non activés |
| `/etc/apache2/sites-enabled` | Sites actuellement actifs |

### Virtual Hosts

Un **Virtual Host** permet de gérer plusieurs sites sur un seul serveur. Chaque site a sa propre configuration.

**Exemple de configuration** : `/etc/apache2/sites-available/mon-site.conf`

```apache
<VirtualHost *:80>
    ServerName monsite.com
    DocumentRoot /var/www/monsite
</VirtualHost>
```

**Activation du site** :

```bash
a2ensite mon-site
systemctl reload apache2
```

---

## 5. Nginx : le serveur web moderne

### Présentation

Nginx (prononcé "engine-x") est un serveur web moderne, performant et léger, souvent utilisé comme reverse proxy.

### Comparaison Apache vs Nginx

| Caractéristique | Apache | Nginx |
|----------------|--------|-------|
| Architecture | Processus par connexion | Asynchrone, événementiel |
| Performance | Bonne | Excellente |
| Utilisation mémoire | Moyenne | Faible |
| Cas d'usage | Sites PHP, hébergement classique | Reverse proxy, API, haute charge |
| Ancienneté | Historique (1995) | Moderne (2004) |

### Points forts

- **Apache** : Simple, compatible, excellent pour les sites traditionnels
- **Nginx** : Ultra performant, idéal pour les architectures modernes, microservices et reverse proxy

### Arborescence Nginx

- `/etc/nginx/nginx.conf` : Configuration principale
- `/etc/nginx/sites-available` : Sites disponibles
- `/etc/nginx/sites-enabled` : Sites activés

### Configuration d'un serveur

**Exemple de bloc serveur** : `/etc/nginx/sites-available/mon-site`

```nginx
server {
    listen 80;
    server_name monsite.com;
    root /var/www/monsite;
}
```

---

## 6. Le cycle de vie d'une requête HTTP

Voici le cheminement complet d'une requête web :

### Étapes détaillées

1. **Requête du navigateur**
   ```http
   GET /index.html HTTP/1.1
   Host: monsite.com
   ```

2. **Résolution DNS**  
   Le système DNS traduit `monsite.com` en adresse IP

3. **Connexion TCP**  
   Le navigateur se connecte au port 80 (HTTP) ou 443 (HTTPS)

4. **Traitement par le serveur web**  
   Apache ou Nginx analyse la requête et détermine :
   - Quel site virtuel cibler ?
   - Quel répertoire utiliser ?
   - Quel fichier servir ?

5. **Réponse**  
   Le fichier `/var/www/monsite/index.html` est renvoyé au client

6. **Affichage**  
   Le navigateur interprète et affiche le contenu HTML

---

## 7. Structure d'un serveur web Linux

### Arborescence typique

```
/var/www/
    ├── html/              # Site par défaut
    ├── monsite1/          # Premier site
    └── monsite2/          # Deuxième site

/etc/apache2/
    ├── apache2.conf       # Configuration principale
    ├── sites-available/   # Sites configurés
    └── sites-enabled/     # Sites actifs

/etc/nginx/
    ├── nginx.conf         # Configuration principale
    ├── sites-available/   # Sites configurés
    └── sites-enabled/     # Sites actifs
```

---

## 8. Le reverse proxy

### Architecture moderne

Dans de nombreux déploiements, Nginx agit comme proxy devant d'autres services :

```
Internet → Nginx → Apache / Node.js / Python / Java
```

### Responsabilités de Nginx en tant que reverse proxy

- Gestion des connexions simultanées
- Optimisation des performances
- Mise en cache des ressources statiques
- Terminaison SSL/TLS (HTTPS)
- Répartition de charge (load balancing)
- Routage vers différents services backend

### Avantages

Cette architecture permet de combiner les forces de chaque technologie :
- Nginx gère efficacement les connexions
- Les applications backend se concentrent sur la logique métier

---

## 9. Héberger plusieurs sites sur un serveur

### Principe des Virtual Hosts

Les **Virtual Hosts** (Apache) ou **Server Blocks** (Nginx) permettent d'héberger plusieurs sites sur une seule machine.

### Exemples de configuration

Vous pouvez héberger simultanément :

- `monsite.com`
- `blog.monsite.com`
- `api.monsite.com`

Chaque sous-domaine possède :
- Son propre répertoire dans `/var/www/`
- Sa propre configuration
- Potentiellement des technologies différentes

---

## 10. Commandes essentielles Apache

### Gestion du service

```bash
systemctl status apache2       # État du service
systemctl start apache2        # Démarrer
systemctl restart apache2      # Redémarrer
systemctl reload apache2       # Recharger la configuration
```

### Gestion des sites

```bash
a2ensite mon-site              # Activer un site
a2dissite mon-site             # Désactiver un site
```

### Gestion des modules

```bash
a2enmod rewrite                # Activer le module rewrite
a2enmod proxy                  # Activer le module proxy
```

---

## 11. Commandes essentielles Nginx

### Gestion du service

```bash
systemctl status nginx         # État du service
systemctl restart nginx        # Redémarrer
systemctl reload nginx         # Recharger la configuration
```

### Test de configuration

```bash
nginx -t                       # Tester la syntaxe de la configuration
```

---

## 12. SSL, TLS et sécurité web

### Différence entre SSL et TLS

**SSL** (Secure Sockets Layer) et **TLS** (Transport Layer Security) sont souvent confondus, mais il est important de comprendre la distinction :

- **SSL** : Protocole obsolète développé dans les années 1990 (SSL 2.0, SSL 3.0)
- **TLS** : Version moderne et sécurisée qui a remplacé SSL (TLS 1.0, 1.1, 1.2, 1.3)

> **Note** : Bien que le terme "SSL" soit encore couramment utilisé (certificats SSL, SSL/TLS), le protocole réellement utilisé aujourd'hui est **TLS**.

### Le rôle de HTTPS

HTTPS = HTTP + TLS

Lorsqu'un site utilise HTTPS (`https://monsite.com`), trois garanties fondamentales sont assurées :

| Garantie | Description |
|----------|-------------|
| **Confidentialité** | Les données échangées sont chiffrées et illisibles par des tiers |
| **Authentification** | Vous êtes assuré de communiquer avec le véritable serveur |
| **Intégrité** | Les données ne peuvent pas être modifiées pendant le transfert |

### Cas d'usage critiques

HTTPS est indispensable pour :
- Les formulaires de connexion (mots de passe)
- Les transactions financières
- Les API REST
- Tout échange de données sensibles
- Le référencement SEO (Google favorise HTTPS)

---

## 13. Les certificats SSL/TLS

### Définition

Un **certificat SSL/TLS** est un fichier cryptographique que le serveur web utilise pour prouver son identité et établir une connexion sécurisée.

### Contenu d'un certificat

Un certificat contient les informations suivantes :

- **Nom de domaine** (ex : `monsite.com`, `*.monsite.com`)
- **Clé publique** du serveur
- **Signature numérique** d'une autorité de certification
- **Dates de validité** (début et expiration)
- **Informations sur l'émetteur** (organisation, CA)

### Localisation typique

Sur un serveur Linux avec Let's Encrypt :

```
/etc/letsencrypt/live/monsite.com/
    ├── fullchain.pem    # Certificat complet
    ├── privkey.pem      # Clé privée
    ├── cert.pem         # Certificat seul
    └── chain.pem        # Chaîne de certificats
```

---

## 14. Cryptographie asymétrique

### Principe des deux clés

La sécurité TLS repose sur la **cryptographie asymétrique**, utilisant une paire de clés :

#### Clé privée (`privkey.pem`)

- Reste **toujours** sur le serveur
- Ne doit **jamais** être transmise ou partagée
- Sert à **déchiffrer** les données
- Doit être protégée avec des permissions strictes (`chmod 600`)

#### Clé publique (dans le certificat)

- Distribuée librement aux clients
- Sert à **chiffrer** les données
- Incluse dans le certificat SSL/TLS

### Fonctionnement

```
Client                                  Serveur
  |                                        |
  | -------- Clé publique ---------------> |
  |          (dans le certificat)          |
  |                                        |
  | <------ Données chiffrées ------------ |
  |         (avec clé publique)            |
  |                                        |
  | Déchiffrement impossible               | Déchiffrement avec clé privée
```

> **Important** : Ce qui est chiffré avec la clé publique ne peut être déchiffré qu'avec la clé privée correspondante.

---

## 15. Autorités de certification

### Définition

Une **Autorité de Certification** (Certificate Authority - CA) est une organisation de confiance qui :

1. Vérifie l'identité du demandeur de certificat
2. Valide la propriété du nom de domaine
3. Signe numériquement le certificat

### CA majeures

| Autorité | Type | Caractéristiques |
|----------|------|------------------|
| Let's Encrypt | Gratuite | Automatisée, renouvellement tous les 90 jours |
| DigiCert | Payante | Certificats EV, support commercial |
| Sectigo | Payante | Anciennement Comodo |
| GlobalSign | Payante | Reconnaissance internationale |

### Chaîne de confiance

```
Certificat racine (Root CA)
    └── Certificat intermédiaire
            └── Certificat de votre site
```

Les navigateurs possèdent une liste de CA racines reconnues. Si votre certificat est signé par l'une d'elles, la connexion est considérée comme sûre.

---

## 16. Let's Encrypt et Certbot

### Présentation

**Let's Encrypt** est une autorité de certification gratuite, automatisée et ouverte qui a révolutionné l'adoption de HTTPS.

**Certbot** est l'outil officiel pour obtenir et gérer les certificats Let's Encrypt.

### Installation et utilisation

#### Pour Nginx

```bash
sudo apt install certbot python3-certbot-nginx
sudo certbot --nginx
```

#### Pour Apache

```bash
sudo apt install certbot python3-certbot-apache
sudo certbot --apache
```

### Processus automatique

Certbot effectue automatiquement :

1. **Validation du domaine** : Vérifie que vous contrôlez le domaine
2. **Génération des clés** : Crée la paire clé privée/publique
3. **Obtention du certificat** : Demande et reçoit le certificat signé
4. **Configuration du serveur web** : Modifie la config Apache/Nginx
5. **Renouvellement automatique** : Planifie le renouvellement tous les 90 jours

### Vérification du renouvellement automatique

```bash
sudo certbot renew --dry-run
```

---

## 17. Le handshake TLS

### Vue d'ensemble

Le **handshake TLS** est le processus d'établissement d'une connexion sécurisée entre client et serveur.

### Étapes du handshake

1. **Client Hello**  
   Le client envoie une requête de connexion sécurisée, incluant les versions TLS et algorithmes supportés

2. **Server Hello**  
   Le serveur répond en envoyant :
   - Le certificat SSL/TLS
   - La version TLS choisie
   - L'algorithme de chiffrement sélectionné

3. **Vérification du certificat**  
   Le client vérifie :
   - La signature de l'autorité de certification
   - La date de validité
   - La correspondance du nom de domaine

4. **Échange de clés**  
   - Le client génère une **clé de session** temporaire
   - Il la chiffre avec la clé publique du serveur
   - Le serveur la déchiffre avec sa clé privée

5. **Communication chiffrée**  
   Les deux parties utilisent la clé de session pour chiffrer/déchiffrer les données

### Optimisation : Chiffrement hybride

TLS utilise intelligemment deux types de chiffrement :

- **Asymétrique** (RSA, ECC) : Pour l'échange initial de clés (plus lent mais sécurisé)
- **Symétrique** (AES) : Pour le transfert de données (beaucoup plus rapide)

---

## 18. Tunnels cryptés

### Définition

Un **tunnel crypté** est un canal de communication sécurisé établi entre deux points, protégeant les données contre l'interception et la modification.

### Caractéristiques d'un tunnel

- **Confidentialité** : Les données sont chiffrées
- **Intégrité** : Toute modification est détectée
- **Protection contre le man-in-the-middle** : Authentification des parties

### Types de tunnels

| Type | Protocole | Usage |
|------|-----------|-------|
| HTTPS | TLS/SSL | Sécurisation du trafic web |
| SSH | SSH | Accès distant sécurisé, transfert de fichiers |
| VPN | OpenVPN, WireGuard, IPSec | Sécurisation complète du trafic réseau |
| Tunnel SSH | SSH port forwarding | Redirection de ports sécurisée |

### Exemple : Tunnel SSH pour redirection de port

```bash
# Rediriger le port local 8080 vers le port 80 du serveur distant
ssh -L 8080:localhost:80 user@server

# Accéder à un service interne via un tunnel
ssh -L 3306:localhost:3306 user@server
```

---

## 19. VPN, SSL/TLS et SSH

### Comparaison des technologies

#### VPN (Virtual Private Network)

**Exemples** : OpenVPN, WireGuard, IPSec

**Caractéristiques** :
- Chiffre **tout le trafic** de votre machine
- Permet d'accéder à un réseau distant comme si vous y étiez physiquement
- Masque votre adresse IP
- Opère au niveau réseau (couche 3 OSI)

**Cas d'usage** :
- Accès distant à un réseau d'entreprise
- Contournement de restrictions géographiques
- Protection sur réseaux publics

#### SSL/TLS

**Caractéristiques** :
- Chiffre une **application spécifique** (généralement HTTP)
- Fonctionne au niveau applicatif (couche 7 OSI)
- Vérifie l'identité du serveur

**Cas d'usage** :
- Sites web (HTTPS)
- API REST
- Services web

#### SSH (Secure Shell)

**Caractéristiques** :
- Chiffre les connexions terminales
- Permet l'authentification par clé publique
- Peut créer des tunnels pour d'autres protocoles
- Transfère des fichiers (SCP, SFTP)

**Cas d'usage** :
- Administration de serveurs
- Transfert sécurisé de fichiers
- Tunneling de ports
- Exécution de commandes distantes

### Tableau récapitulatif

| Critère | VPN | SSL/TLS | SSH |
|---------|-----|---------|-----|
| Portée | Tout le trafic | Application web | Terminal + tunnels |
| Niveau OSI | Couche 3 (réseau) | Couche 7 (application) | Couche 7 (application) |
| Authentification | Certificats, clés | Certificats | Clés, mots de passe |
| Complexité | Moyenne | Faible | Moyenne |

---

## 20. TLS 1.3 et standards modernes

### Evolution des versions

| Version | Statut | Notes |
|---------|--------|-------|
| SSL 2.0 | Obsolète | Vulnérable, à ne jamais utiliser |
| SSL 3.0 | Obsolète | Vulnérable (attaque POODLE) |
| TLS 1.0 | Déprécié | À éviter |
| TLS 1.1 | Déprécié | À éviter |
| **TLS 1.2** | **Standard actuel** | Largement supporté |
| **TLS 1.3** | **Recommandé** | Plus rapide et plus sécurisé |

### Améliorations de TLS 1.3

**Performance** :
- Handshake plus rapide (1 RTT au lieu de 2)
- Mode "0-RTT" pour les reconnexions

**Sécurité** :
- Suppression des algorithmes faibles (RSA, SHA-1)
- Perfect Forward Secrecy (PFS) obligatoire
- Chiffrement de plus de métadonnées

### Technologies recommandées

**Clés cryptographiques** :
- **ECC** (Elliptic Curve Cryptography) : Clés plus courtes, même niveau de sécurité
- **Diffie-Hellman éphémère** : Génération de nouvelles clés à chaque session

**Perfect Forward Secrecy (PFS)** :
- Garantit que la compromission d'une clé privée ne permet pas de déchiffrer les communications passées
- Chaque session utilise des clés temporaires uniques

### Configuration Nginx pour TLS 1.3

```nginx
server {
    listen 443 ssl http2;
    server_name monsite.com;

    ssl_certificate /etc/letsencrypt/live/monsite.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/monsite.com/privkey.pem;
    
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_prefer_server_ciphers off;
}
```

---

## 21. Certificats auto-signés vs CA

### Certificats auto-signés

#### Création

Vous pouvez générer un certificat auto-signé avec OpenSSL :

```bash
openssl req -x509 -newkey rsa:4096 -keyout key.pem -out cert.pem -days 365 -nodes
```

#### Avantages

- Gratuit
- Rapide à créer
- Utile pour le développement local
- Contrôle total

#### Inconvénients

- Les navigateurs affichent un avertissement de sécurité
- Aucune validation par une tierce partie
- Pas de chaîne de confiance
- Inapproprié pour la production

#### Message d'erreur typique

```
⚠ Votre connexion n'est pas privée
NET::ERR_CERT_AUTHORITY_INVALID
```

### Certificats signés par une CA

#### Avantages

- **Confiance automatique** des navigateurs
- **Validation de l'identité** par une tierce partie
- **Pas d'avertissement** pour les utilisateurs
- **Obligatoire pour la production**

#### Types de validation

| Type | Niveau | Délai | Usage |
|------|--------|-------|-------|
| DV (Domain Validation) | Basique | Minutes | Sites web standards |
| OV (Organization Validation) | Moyen | Jours | Sites d'entreprise |
| EV (Extended Validation) | Élevé | Semaines | Sites e-commerce, banques |

### Recommandation

**Développement** :
- Certificats auto-signés
- Ou `mkcert` pour la confiance locale

**Production** :
- Let's Encrypt (DV, gratuit)
- CA payantes pour EV si nécessaire

---

## 22. Résumé

### Points clés à retenir

**Apache**
- Serveur web historique et éprouvé
- Simple à configurer
- Excellent pour sites PHP et hébergement traditionnel
- Parfait pour débuter

**Nginx**
- Serveur web moderne et performant
- Architecture asynchrone
- Idéal comme reverse proxy
- Optimisé pour les API et architectures microservices

**systemd**
- Gestionnaire de services système
- Contrôle le démarrage, l'arrêt et la surveillance des services

**Ports réseau**
- 22 : SSH
- 80 : HTTP
- 443 : HTTPS

**Virtual Hosts**
- Permettent d'héberger plusieurs sites sur un seul serveur
- Chaque site a sa propre configuration

**`/var/www`**
- Répertoire racine standard des sites web

**SSL/TLS**
- TLS est le protocole moderne (SSL est obsolète)
- Assure confidentialité, authentification et intégrité
- TLS 1.3 est le standard recommandé

**Certificats**
- Preuve d'identité cryptographique d'un serveur
- Signés par une autorité de certification (CA)
- Let's Encrypt offre des certificats gratuits et automatisés

**Cryptographie asymétrique**
- Clé privée : reste sur le serveur, déchiffre
- Clé publique : distribuée aux clients, chiffre

**Tunnels cryptés**
- HTTPS : sécurise le web
- SSH : accès distant et tunneling
- VPN : sécurise tout le trafic réseau

