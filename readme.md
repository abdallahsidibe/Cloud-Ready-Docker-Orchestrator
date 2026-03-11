# Infrastructure-as-Code : Stack Docker avec Terraform

Ce projet déploie une architecture 3-tiers conteneurisée comprenant un reverse-proxy **Nginx**, un backend **Node.js** (simulé via une commande inline) et une base de données **PostgreSQL**.

##  Architecture

L'infrastructure est composée des éléments suivants :
- **Réseau :** Un bridge Docker dédié (`app_net`) pour la résolution DNS interne.
- **Volume :** Persistance des données pour PostgreSQL (`postgres_data`).
- **Nginx :** Expose le service sur le port hôte `8080`.
- **Backend :** Service Node.js accessible uniquement via le réseau interne.
- **PostgreSQL :** Base de données sécurisée, accessible par le backend.

---

##  Déploiement

1.  **Initialisation :**
    ```bash
    terraform init
    ```
2.  **Planification :**
    ```bash
    terraform plan
    ```
3.  **Application :**
    ```bash
    terraform apply -auto-approve
    ```

---

##  Tests de Connectivité & Validation

Une fois l'infrastructure déployée, suivez ces étapes pour valider le bon fonctionnement de la stack.

### 1. Accès Externe (Hôte ➔ Nginx)
Vérifiez que Nginx est bien exposé et qu'il redirige le trafic vers le backend.

```bash
# Test de l'endpoint de santé propre à Nginx
curl -i http://localhost:8080/health

# Test du proxy vers le backend (doit retourner du JSON)
curl -i http://localhost:8080/