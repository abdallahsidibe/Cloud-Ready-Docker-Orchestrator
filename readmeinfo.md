#  Docker Microservices Infrastructure with Terraform

![Terraform](https://img.shields.io/badge/Terraform-IaC-623CE4?logo=terraform)
![Docker](https://img.shields.io/badge/Docker-Containerized-2496ED?logo=docker)
![Nginx](https://img.shields.io/badge/Nginx-Reverse%20Proxy-009639?logo=nginx)
![Node.js](https://img.shields.io/badge/Node.js-Backend-339933?logo=node.js)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Database-4169E1?logo=postgresql)

Infrastructure **Docker orchestrée avec Terraform** permettant de déployer une application composée de :

* **Nginx** (Reverse Proxy)
* **Node.js Backend**
* **PostgreSQL Database**

L'objectif est de démontrer :

* Infrastructure as Code avec Terraform
* Communication réseau Docker
* DNS interne Docker
* Tests de connectivité inter-services

---

#  Table des matières

* [Architecture](#architecture)
* [Prérequis](#prérequis)
* [Déploiement](#déploiement)
* [Tests de connectivité](#tests-de-connectivité)
* [Outputs Terraform](#outputs-terraform)
* [Nettoyage](#nettoyage)
* [Structure du projet](#structure-du-projet)

---

#  Architecture

```text
                Internet
                    │
                    ▼
             ┌─────────────┐
             │    Nginx     │
             │ ReverseProxy │
             └──────┬───────┘
                    │
                    ▼
             ┌─────────────┐
             │   Backend   │
             │   Node.js   │
             └──────┬──────┘
                    │
                    ▼
             ┌─────────────┐
             │ PostgreSQL  │
             │  Database   │
             └─────────────┘
```

Tous les services communiquent via le réseau Docker :

```bash
app_net
```

---

#  Prérequis

Avant de commencer, assurez-vous d'avoir installé :

* Docker
* Terraform
* Git

Vérification :

```bash
docker --version
terraform --version
```

---

#  Déploiement

Initialiser Terraform :

```bash
terraform init
```

Déployer l'infrastructure :

```bash
terraform apply
```

Terraform va créer automatiquement :

* les conteneurs
* le réseau Docker
* les variables d'environnement
* les liaisons entre services

---

#  Tests de Connectivité

## 1️⃣ Résolution DNS interne

### Nginx ➜ Backend

Vérifier que **Nginx peut résoudre le service backend via Docker DNS**.

```bash
docker exec -it nginx curl http://backend:3000/
```

Résultat attendu :

* réponse HTTP du backend
* résolution DNS fonctionnelle

Cela confirme :

* le réseau `app_net` fonctionne
* les alias DNS Docker sont actifs

---

# 2️⃣ Flux Réseau DB

### Backend ➜ PostgreSQL

Tester si le port PostgreSQL est ouvert depuis le backend.

```bash
docker exec -it backend nc -zv postgres 5432
```

Résultat attendu :

```text
postgres (172.x.x.x:5432) open
```

Cela confirme :

* communication backend → database
* port PostgreSQL accessible

---

# 3️⃣ Validation PostgreSQL

Vérifier que la base de données est bien créée avec les variables injectées par Terraform.

```bash
docker exec -it postgres psql -U app_user -d app_db -c "\l"
```

Exemple de résultat :

```text
List of databases
Name      | Owner
----------|-------
app_db    | app_user
postgres  | postgres
template0 | postgres
template1 | postgres
```

---

#  Outputs Terraform

Après le déploiement, Terraform affiche des informations utiles :

| Output            | Description                    |
| ----------------- | ------------------------------ |
| `nginx_url`       | URL publique de l'application  |
| `service_ips`     | IP internes des conteneurs     |
| `container_names` | Noms exacts pour `docker exec` |

Exemple :

```bash
Outputs:

nginx_url = "http://localhost:8080"
service_ips = {
  backend = "172.18.0.3"
  postgres = "172.18.0.4"
}
```

---

#  Structure du projet

```text
project/
│
├── terraform/
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
│
├── nginx/
│   └── nginx.conf
│
├── backend/
│   └── app.js
│
└── README.md
```

---

# 🧹 Nettoyage

Pour supprimer **toute l'infrastructure créée** :

```bash
terraform destroy -auto-approve
```

Cela supprime :

* les conteneurs Docker
* le réseau Docker
* les volumes

---

#  Concepts démontrés

* Infrastructure as Code (IaC)
* Docker Networking
* Service Discovery
* Reverse Proxy
* Microservices connectivity testing
* Terraform container orchestration

---

#  Auteur

Projet démonstratif 

**DevOps / Cloud / Container Networking**.
