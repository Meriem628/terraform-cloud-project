# Module network

Crée le réseau de la plateforme : un VPC réparti sur au moins deux zones de
disponibilité, avec des sous-réseaux publics, privés applicatifs et privés
base de données, une Internet Gateway, une NAT Gateway optionnelle et les
tables de routage.

## Ressources créées

| Ressource | Quantité | Rôle |
|---|---|---|
| VPC | 1 | Réseau virtuel principal |
| Sous-réseaux publics | 1 par zone | Load Balancer |
| Sous-réseaux privés App | 1 par zone | Instances applicatives |
| Sous-réseaux privés DB | 1 par zone | Base de données RDS |
| Internet Gateway | 1 | Accès à Internet du VPC |
| Elastic IP + NAT Gateway | 1 (si `enable_nat_gateway = true`) | Sortie Internet des sous-réseaux App |
| Tables de routage | 3 | Public, privé App, privé DB |

Les sous-réseaux DB n'ont aucune route vers Internet.

## Utilisation

```hcl
module "network" {
  source = "../../modules/network"

  project_name = "cloud5"
  environment  = "dev"
}
```

Les tags communs (Project, Environment, Owner, ManagedBy) sont ajoutés par
`default_tags` du provider de l'environnement. Le module ajoute seulement `Name`.

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `project_name` | string | obligatoire | Préfixe des noms de ressources |
| `environment` | string | obligatoire | `dev`, `test` ou `prod` |
| `vpc_cidr` | string | `10.20.0.0/16` | Bloc CIDR du VPC |
| `availability_zones` | list(string) | `["us-east-1a", "us-east-1b"]` | Zones utilisées (au moins deux) |
| `public_subnet_cidrs` | list(string) | `["10.20.1.0/24", "10.20.2.0/24"]` | Sous-réseaux publics |
| `private_app_subnet_cidrs` | list(string) | `["10.20.11.0/24", "10.20.12.0/24"]` | Sous-réseaux privés applicatifs |
| `private_db_subnet_cidrs` | list(string) | `["10.20.21.0/24", "10.20.22.0/24"]` | Sous-réseaux privés base de données |
| `enable_nat_gateway` | bool | `true` | Crée la NAT Gateway (payante) |

Les listes de CIDR doivent avoir autant d'éléments que `availability_zones`.

## Sorties

| Nom | Description | Utilisé par |
|---|---|---|
| `vpc_id` | ID du VPC | security |
| `public_subnet_ids` | IDs des sous-réseaux publics | load-balancer |
| `private_app_subnet_ids` | IDs des sous-réseaux privés App | compute |
| `private_db_subnet_ids` | IDs des sous-réseaux privés DB | database |

## Coûts et limites

- La NAT Gateway et l'Elastic IP sont facturées tant qu'elles existent.
  Mettre `enable_nat_gateway = false` les supprime, mais les instances privées
  n'ont alors plus d'accès à Internet (installation de nginx impossible).
- Une seule NAT Gateway est créée, dans le premier sous-réseau public : si cette
  zone tombe, la sortie Internet des instances privées est interrompue.
- La création de la NAT Gateway n'a pas encore été testée dans le Learner Lab.