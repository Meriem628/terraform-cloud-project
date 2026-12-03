# Terraform Cloud Project

Infrastructure AWS modulaire, sécurisée et reproductible, décrite avec Terraform et
validée par un pipeline CI/CD GitHub Actions. Elle héberge une application Web de
démonstration (nginx) derrière un Load Balancer, avec une base de données MySQL
placée dans des sous-réseaux privés.

Projet Terraform 5 : « Infrastructure Cloud avec CI/CD » (parcours Cloud et Réseaux).

## Sommaire

1. [Architecture](#1-architecture)
2. [Structure du dépôt](#2-structure-du-dépôt)
3. [Prérequis](#3-prérequis)
4. [Authentification sans secret en clair](#4-authentification-sans-secret-en-clair)
5. [Déploiement : init, plan, apply, destroy](#5-déploiement--init-plan-apply-destroy)
6. [Modules](#6-modules)
7. [Variables et sorties principales](#7-variables-et-sorties-principales)
8. [Environnements](#8-environnements)
9. [Pipeline CI/CD](#9-pipeline-cicd)
10. [Choix de sécurité](#10-choix-de-sécurité)
11. [Coûts et limites connus](#11-coûts-et-limites-connus)
12. [Dépannage](#12-dépannage)
13. [Conventions](#13-conventions)

---

## 1. Architecture

```
                      Internet
                         │
                ┌────────▼────────┐
                │ Internet Gateway│
                └────────┬────────┘
   VPC 10.20.0.0/16      │
 ┌───────────────────────▼─────────────────────────┐
 │ Sous-réseaux PUBLICS  (us-east-1a / us-east-1b) │
 │   10.20.1.0/24            10.20.2.0/24          │
 │        [ Application Load Balancer ]    [NAT]   │
 └───────────────────────┬─────────────────────────┘
                         │  Security Group alb → app
 ┌───────────────────────▼─────────────────────────┐
 │ Sous-réseaux PRIVÉS APP                         │
 │   10.20.11.0/24           10.20.12.0/24         │
 │      [ EC2 ]  Auto Scaling Group (2 à 4)  [ EC2 ]│
 └───────────────────────┬─────────────────────────┘
                         │  Security Group app → db
 ┌───────────────────────▼─────────────────────────┐
 │ Sous-réseaux PRIVÉS DB                          │
 │   10.20.21.0/24           10.20.22.0/24         │
 │               [ RDS MySQL ]                     │
 └─────────────────────────────────────────────────┘

 Hors du VPC : S3 (état Terraform, stockage), IAM (instance profile du lab)
```

Chemin d'une requête : Internet → Internet Gateway → Load Balancer → instances → base de données.

| Composant | Rôle |
|---|---|
| VPC `10.20.0.0/16` | Réseau virtuel contenant toutes les ressources |
| 2 sous-réseaux publics | Load Balancer et NAT Gateway |
| 2 sous-réseaux privés App | Instances applicatives |
| 2 sous-réseaux privés DB | Base de données RDS |
| Internet Gateway | Accès à Internet du VPC |
| NAT Gateway (une seule) | Sortie Internet des instances privées (installation de nginx) |
| Application Load Balancer | Reçoit le trafic HTTP et le répartit entre les instances |
| Launch Template + Auto Scaling Group | Instances EC2 réparties sur deux zones, remplacées en cas de panne |
| RDS MySQL | Base de données dans un groupe de sous-réseaux privés |
| Bucket S3 de stockage | Ressources, journaux ou sauvegardes (versioning, chiffrement, cycle de vie) |
| Bucket S3 de l'état | Stockage distant, chiffré et verrouillé du fichier d'état Terraform |

## 2. Structure du dépôt

```
terraform-cloud-project/
├── .github/workflows/terraform.yml   Pipeline CI/CD
├── bootstrap/backend/                Code Terraform du bucket d'état (voir section 5.1)
├── docs/                             Documentation complémentaire
├── environments/
│   ├── dev/                          Un dossier par environnement
│   ├── test/
│   └── prod/
├── modules/
│   ├── network/
│   ├── security/
│   ├── load-balancer/
│   ├── compute/
│   ├── database/
│   └── storage/
├── scripts/
│   ├── bootstrap-backend.ps1         Crée le bucket de l'état (AWS CLI)
│   └── create-storage-bucket.ps1     Crée le bucket de stockage d'un environnement
├── .gitignore
├── LICENSE
└── README.md
```

Chaque module contient `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf` et un `README.md`.

## 3. Prérequis

| Outil ou compte | Détail |
|---|---|
| Terraform | Version 1.10.0 ou plus (le verrouillage de l'état par S3 l'exige). Testé avec 1.16.4 |
| Provider AWS | `hashicorp/aws` version `~> 5.0` (téléchargé par `terraform init`) |
| AWS CLI | Version 2 |
| Git | Pour cloner le dépôt |
| PowerShell | Les commandes et scripts de ce dépôt sont écrits pour PowerShell (Windows) |
| Compte AWS | Développé dans un **AWS Academy Learner Lab**, région `us-east-1` |

## 4. Authentification sans secret en clair

Aucune clé d'accès ni aucun mot de passe n'est écrit dans le dépôt. Les secrets passent par
des variables d'environnement, ou par les secrets GitHub dans le pipeline.

### Identifiants AWS (Learner Lab)

Dans le Learner Lab : **Start Lab**, puis **AWS Details → AWS CLI : Show**. Recopier les trois
valeurs dans la session PowerShell :

```powershell
$env:AWS_ACCESS_KEY_ID     = "..."
$env:AWS_SECRET_ACCESS_KEY = "..."
$env:AWS_SESSION_TOKEN     = "..."
aws sts get-caller-identity
```

Ces identifiants **expirent à chaque session** : les renouveler à chaque nouvelle session.

### Mot de passe de la base

```powershell
$env:TF_VAR_db_password = "mot-de-passe-d-au-moins-12-caracteres"
```

- 12 caractères minimum (vérifié par une validation Terraform).
- Éviter `/`, `@`, `"`, l'apostrophe et l'espace : RDS les refuse.
- La variable disparaît à la fermeture de la fenêtre PowerShell.

## 5. Déploiement : init, plan, apply, destroy

### 5.1 Préparer le bucket de l'état (une seule fois)

Le bucket qui stocke l'état Terraform doit exister avant le premier `terraform init`.
Dans le Learner Lab, une règle de l'organisation (SCP) interdit l'action
`s3:GetBucketObjectLockConfiguration`, que la ressource Terraform `aws_s3_bucket` utilise.
Le bucket est donc créé avec AWS CLI par `scripts/bootstrap-backend.ps1`
(versioning, chiffrement AES-256, accès public bloqué).

Le code Terraform de `bootstrap/backend/` est conservé : il fonctionne sur un compte sans
cette restriction, mais pas dans le Learner Lab.

Le nom du bucket contient le numéro de compte AWS (`cloud5-bootstrap-tfstate-<ID_COMPTE>`).
**Sur un autre compte**, modifier ce nom dans `scripts/bootstrap-backend.ps1` et dans le
`backend.tf` de chaque environnement (un bloc `backend` n'accepte pas de variables).

### 5.2 Créer le bucket de stockage d'un environnement

Pour la même raison, le bucket du module `storage` est créé par un script, avant le déploiement :

```powershell
.\scripts\create-storage-bucket.ps1 -Environment dev
```

Si PowerShell refuse d'exécuter le script :
`powershell -ExecutionPolicy Bypass -File .\scripts\create-storage-bucket.ps1 -Environment dev`

### 5.3 Déployer

```powershell
cd environments\dev
Copy-Item terraform.tfvars.example terraform.tfvars   # une seule fois
terraform init
terraform plan
terraform apply
```

- `terraform.tfvars` est ignoré par Git. Il contient uniquement des valeurs non sensibles.
- Le mot de passe de la base vient de `$env:TF_VAR_db_password` (section 4).
- Le plan annonce 45 ressources à créer pour un environnement vide.
- Compter 10 à 20 minutes (NAT Gateway et base RDS). Attendre ensuite 5 à 10 minutes
  que nginx soit installé et que les instances passent à `healthy`.

L'URL de l'application s'affiche à la fin :

```powershell
terraform output alb_url
```

### 5.4 Détruire

```powershell
terraform destroy
```

Le bucket de stockage n'est pas créé par Terraform : il n'est pas supprimé par `destroy`.
Le supprimer à la main (s'il contient des objets ou des versions, les supprimer d'abord) :

```powershell
aws s3 rb s3://cloud5-dev-storage-<ID_COMPTE>
```

Le bucket de l'état et son contenu sont à conserver tant que le projet existe.

## 6. Modules

| Module | Crée | Entrées principales | Sorties |
|---|---|---|---|
| `network` | VPC, 6 sous-réseaux, Internet Gateway, NAT Gateway optionnelle, 3 tables de routage | `project_name`, `environment`, `vpc_cidr`, `availability_zones`, `enable_nat_gateway` | `vpc_id`, `public_subnet_ids`, `private_app_subnet_ids`, `private_db_subnet_ids` |
| `security` | 3 Security Groups (alb, app, db), leurs règles, lecture de l'instance profile du lab | `vpc_id`, `app_port`, `db_port`, `instance_profile_name` | `alb_security_group_id`, `app_security_group_id`, `db_security_group_id`, `instance_profile_name` |
| `load-balancer` | ALB, Target Group avec health check, listener HTTP | `vpc_id`, `public_subnet_ids`, `alb_security_group_id`, `target_port` | `target_group_arn`, `alb_dns_name` |
| `compute` | Launch Template (script `user_data.sh`), Auto Scaling Group, politique de mise à l'échelle | sous-réseaux App, Security Group, `target_group_arn`, `instance_type`, `min_size`, `max_size` | `autoscaling_group_name` |
| `database` | DB Subnet Group, Parameter Group, instance RDS MySQL | sous-réseaux DB, Security Group, `db_password`, `db_instance_class` | `db_address` |
| `storage` | Versioning, chiffrement, blocage public et cycle de vie d'un bucket existant | `bucket_name` | `bucket_name` |

Le détail de chaque module se trouve dans son propre `README.md`.

## 7. Variables et sorties principales

Variables d'un environnement (`environments/<env>/variables.tf`) :

| Variable | Exemple | Description |
|---|---|---|
| `aws_region` | `us-east-1` | Région de déploiement |
| `project_name` | `cloud5` | Préfixe de nommage |
| `environment` | `dev` | Nom de l'environnement (validé : celui du dossier) |
| `owner` | `Meriem` | Valeur du tag `Owner` |
| `app_port` | `80` | Port web, partagé par le Security Group et le Target Group |
| `instance_type` | `t3.micro` | Type des instances |
| `min_size` / `max_size` | `2` / `4` | Bornes de l'Auto Scaling Group |
| `db_instance_class` | `db.t3.micro` | Classe de l'instance RDS |
| `enable_nat_gateway` | `true` | Crée la NAT Gateway (payante) |
| `db_password` | (secret) | Mot de passe de la base, jamais dans un fichier du dépôt |

Sorties d'un environnement :

| Sortie | Description |
|---|---|
| `alb_url` | URL de l'application (Load Balancer) |
| `autoscaling_group_name` | Nom de l'Auto Scaling Group, utile pour les tests de panne et de capacité |
| `db_address` | Adresse de la base RDS, joignable uniquement depuis les instances |

## 8. Environnements

Les trois environnements utilisent les **mêmes modules**. Chacun a son dossier, ses
valeurs (`terraform.tfvars.example`), ses ressources nommées `cloud5-<env>-...` et son propre
fichier d'état dans le bucket S3 (`dev/`, `test/` ou `prod/terraform.tfstate`).

| Environnement | Rôle | Déploiement par le pipeline |
|---|---|---|
| `dev` | Développement et essais | Lancement manuel, sans approbation |
| `test` | Validation fonctionnelle | Lancement manuel, approbation requise |
| `prod` | Environnement final | Lancement manuel, approbation requise, branche `main` uniquement |

## 9. Pipeline CI/CD

Fichier : `.github/workflows/terraform.yml`.

| Déclencheur | Jobs |
|---|---|
| **Pull Request** touchant `environments/`, `modules/` ou le pipeline | `Format` (`terraform fmt -check -recursive`), puis `Plan` pour `dev`, `test` et `prod` en parallèle (`init`, `validate`, `plan`) |
| **Lancement manuel** (Actions → Terraform → Run workflow, choix de l'environnement) | `Format`, `Plan` de l'environnement choisi, puis `Apply` |

- Le plan lisible (`plan.txt`) s'affiche dans le résumé du job et est conservé en artefact.
  Le fichier binaire `tfplan` n'est jamais publié : il peut contenir des valeurs sensibles.
- `Apply` est lié à un **environnement GitHub** : pour `test` et `prod`, il attend
  l'approbation d'un relecteur. Pour `prod`, il refuse de démarrer hors de la branche `main`.
- Un seul déploiement à la fois par environnement (`concurrency`).
- Le pipeline n'a aucun job de destruction : on détruit à la main (section 5.4).

### Secrets GitHub à créer

**Settings → Secrets and variables → Actions** :

| Secret | Contenu |
|---|---|
| `AWS_ACCESS_KEY_ID` | Identifiant du Learner Lab |
| `AWS_SECRET_ACCESS_KEY` | Clé secrète du Learner Lab |
| `AWS_SESSION_TOKEN` | Jeton de session du Learner Lab |
| `TF_VAR_DB_PASSWORD` | Mot de passe de la base |

Les trois secrets AWS **expirent avec la session du lab** : les remplacer avant chaque
exécution du pipeline.

### Environnements GitHub à créer

**Settings → Environments** : `dev` (sans protection), `test` (relecteurs requis),
`prod` (relecteurs requis, branche `main` uniquement). Si un environnement n'existe pas
quand un job le cite, GitHub le crée **sans protection** : les créer avant de lancer un déploiement.

## 10. Choix de sécurité

| Exigence | Mise en œuvre |
|---|---|
| Le Load Balancer accepte HTTP/HTTPS depuis Internet | Security Group `alb` : ports 80 et 443 depuis `0.0.0.0/0` |
| Les instances n'acceptent le trafic Web que depuis le Load Balancer | Security Group `app` : port web depuis le Security Group `alb` uniquement |
| La base n'accepte que les instances | Security Group `db` : port 3306 depuis le Security Group `app` uniquement, aucune règle de sortie |
| Base non accessible depuis Internet | `publicly_accessible = false`, sous-réseaux sans route vers Internet |
| Aucun secret dans Git | Variables d'environnement et secrets GitHub ; `.gitignore` exclut les états, plans, `terraform.tfvars` et clés |
| Valeurs sensibles masquées | Variable `db_password` en `sensitive` ; GitHub masque les secrets dans les journaux |
| Accès administratif limité | Aucun accès SSH ouvert : les instances sont privées et configurées par `user_data` |
| Buckets S3 sans accès public | Les 4 options du blocage d'accès public activées |
| Chiffrement | État Terraform, buckets S3 et stockage RDS chiffrés |
| État protégé | Bucket versionné et chiffré, verrouillage `use_lockfile`, un fichier d'état par environnement |
| Moindre privilège pour le pipeline | `permissions: contents: read` ; les identifiants du lab sont des secrets GitHub |

## 11. Coûts et limites connus

### Ressources facturées

Les ressources suivantes sont facturées tant qu'elles existent. **Détruire l'environnement
dès la fin d'une démonstration.**

- NAT Gateway et son Elastic IP (la NAT Gateway est la ressource réseau la plus coûteuse) ;
- Application Load Balancer ;
- instances EC2 (2 au minimum) ;
- instance RDS et son stockage (le mode Multi-AZ double son coût) ;
- stockage S3 (négligeable).

L'estimation chiffrée figure dans le rapport.

### Limites

- **Learner Lab** : les identifiants expirent à chaque session et le budget est limité.
- **Buckets S3** : la SCP du lab empêche Terraform de créer un bucket. Ils sont créés par
  scripts AWS CLI, et `terraform destroy` ne les supprime pas.
- **IAM** : aucun rôle n'est créé. Les instances utilisent `LabInstanceProfile` (rôle `LabRole`),
  dont les droits sont plus larges que le moindre privilège.
- **HTTPS** : le port 443 est ouvert sur le Security Group du Load Balancer, mais seul un
  listener HTTP est créé. HTTPS demande un certificat.
- **Haute disponibilité** : une seule NAT Gateway ; si sa zone tombe, les instances privées
  perdent leur sortie Internet. La base n'est pas en Multi-AZ par défaut.
- **Auto Scaling** : la page nginx consomme peu de CPU, la politique à 50 % ne se déclenche
  pas d'elle-même. Les tests modifient la capacité à la main.
- **Pipeline** : l'`apply` recalcule son propre plan après l'approbation. Le relecteur lit
  le plan du job précédent, qui peut différer si l'infrastructure a changé entre-temps.
  L'approbation est faite par le propriétaire du dépôt.
- **Fichiers `.terraform.lock.hcl`** : enregistrés pour les environnements, pas pour les modules.

## 12. Dépannage

| Symptôme | Cause probable | Action |
|---|---|---|
| `ExpiredToken`, `InvalidClientTokenId`, `AccessDenied` sur toutes les commandes | La session du lab a expiré | Start Lab, puis recopier les trois valeurs `$env:AWS_...` (et les secrets GitHub pour le pipeline) |
| `Error acquiring the state lock` | Un verrou est resté après une exécution interrompue | Vérifier qu'aucun `terraform` ne tourne (`Get-Process terraform`), puis `terraform force-unlock <ID>` |
| Erreur `Invalid target "module"` avec `-target` | PowerShell coupe l'argument au point | Mettre l'argument entre apostrophes : `'-target=module.compute'` |
| `Access denied ... AWSServiceRoleForAutoScaling` au premier déploiement | Le rôle de service vient d'être créé et n'est pas encore utilisable | Relancer `terraform apply` quelques minutes plus tard |
| `403` sur `GetBucketObjectLockConfiguration` | SCP du Learner Lab | Ne pas créer de bucket avec Terraform (section 5.1) |
| Le plan du module `storage` ou l'`apply` échoue sur le bucket | Le bucket de stockage n'existe pas | Lancer `scripts\create-storage-bucket.ps1` (section 5.2) |
| Page en erreur 502 ou 503 juste après l'`apply` | nginx est en cours d'installation | Attendre 5 à 10 minutes |
| Cibles `unhealthy` durablement | Le script `user_data` a échoué (accès Internet, NAT) | Vérifier la NAT Gateway et la route du sous-réseau App |
| `Le mot de passe doit contenir au moins 12 caractères` | `TF_VAR_db_password` absent de la fenêtre ou trop court | Le redéfinir (section 4) |
| Job `Format` en échec dans le pipeline | Un fichier n'est pas formaté | `terraform fmt -recursive`, puis commit |
| Job `Initialiser` en échec dans le pipeline | Secrets AWS périmés | Remplacer les trois secrets par ceux de la session en cours |

## 13. Conventions

- **Nommage** : `<projet>-<environnement>-<ressource>` (par exemple `cloud5-dev-vpc`).
- **Tags obligatoires** : `Project`, `Environment`, `Owner`, `ManagedBy`, posés par `default_tags`
  du provider (les buckets créés par script reçoivent les mêmes tags, avec `ManagedBy = AWS-CLI`).
- **Variables** en `snake_case`, typées, documentées, avec des validations sur les valeurs critiques.
- **Format** : `terraform fmt -recursive` avant chaque commit.
- **Commits** : une modification cohérente par commit, avec un message explicite.

## Licence

Voir le fichier [LICENSE](LICENSE).