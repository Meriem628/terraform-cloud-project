# Module security

Crée les Security Groups de la plateforme : un pour le Load Balancer, un pour
les instances applicatives et un pour la base de données, avec leurs règles
d'entrée et de sortie.

## Ressources créées

| Ressource | Rôle |
|---|---|
| Security Group `alb` | Pare-feu du Load Balancer |
| Security Group `app` | Pare-feu des instances applicatives |
| Security Group `db` | Pare-feu de la base de données |
| Règles d'entrée et de sortie | Une ressource par règle |

## Règles appliquées

| Security Group | Entrée | Sortie |
|---|---|---|
| `alb` | TCP 80 et 443 depuis Internet (`0.0.0.0/0`) | Port `app_port` vers le SG `app` |
| `app` | Port `app_port` depuis le SG `alb` uniquement | TCP 80 et 443 vers Internet, port `db_port` vers le SG `db` |
| `db` | Port `db_port` depuis le SG `app` uniquement | Aucune |

Chemin autorisé : Internet → alb → app → db. Toute autre connexion est refusée.

## Utilisation

```hcl
module "security" {
  source = "../../modules/security"

  project_name = "cloud5"
  environment  = "dev"
  vpc_id       = module.network.vpc_id
}
```

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `project_name` | string | obligatoire | Préfixe des noms de ressources |
| `environment` | string | obligatoire | `dev`, `test` ou `prod` |
| `vpc_id` | string | obligatoire | ID du VPC (sortie du module network) |
| `app_port` | number | `80` | Port web des instances |
| `db_port` | number | `3306` | Port de la base (3306 MySQL, 5432 PostgreSQL) |
| `instance_profile_name` | string | `LabInstanceProfile` | Instance profile IAM existant attribué aux instances |

## Sorties

| Nom | Description | Utilisé par |
|---|---|---|
| `alb_security_group_id` | ID du SG du Load Balancer | load-balancer |
| `app_security_group_id` | ID du SG des instances | compute |
| `db_security_group_id` | ID du SG de la base | database |
| `instance_profile_name` | Nom de l'instance profile IAM | compute |
## Choix de sécurité

- Seul le Load Balancer est ouvert à Internet.
- Les sources des règles sont des Security Groups et non des adresses IP : les
  règles restent valables quand l'Auto Scaling remplace une instance.
- Aucun accès SSH n'est ouvert : les instances sont privées et configurées
  automatiquement par `user_data`, aucun accès administratif n'est nécessaire.
- La base n'a aucune règle de sortie.

## Limites connues

- Le port 443 est ouvert sur le Load Balancer, mais l'utilisation de HTTPS
  demande un certificat, non traité à ce stade.
- Les rôles IAM demandés par le cahier des charges ne sont pas encore dans ce
  module : leur création dépend des droits du Learner Lab.
- Les règles de sortie des instances (80 et 443) n'ont pas encore été testées
  avec l'installation réelle de nginx.
- Les rôles IAM ne sont pas créés : le module lit l'instance profile existant
  `LabInstanceProfile` (rôle `LabRole`) fourni par le Learner Lab. Ses droits,
  probablement plus larges que le moindre privilège, ne sont pas maîtrisés par le projet.