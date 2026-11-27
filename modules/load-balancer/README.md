# Module load-balancer

Crée l'Application Load Balancer qui reçoit le trafic web depuis Internet et
le répartit entre les instances, avec son Target Group et son health check.

## Ressources créées

| Ressource | Rôle |
|---|---|
| Application Load Balancer | Point d'entrée, placé dans les sous-réseaux publics |
| Target Group | Liste des instances cibles, avec health check |
| Listener HTTP (port 80) | Transmet les requêtes au Target Group |

Les instances ne sont pas enregistrées ici : c'est l'Auto Scaling Group du
module `compute` qui s'enregistre dans le Target Group.

## Health check

| Paramètre | Valeur |
|---|---|
| Chemin | `health_check_path` (défaut `/`) |
| Code attendu | 200 |
| Intervalle | 30 secondes |
| Timeout | 5 secondes |
| Seuil Healthy / Unhealthy | 2 / 2 |

## Utilisation

```hcl
module "load_balancer" {
  source = "../../modules/load-balancer"

  project_name          = "cloud5"
  environment           = "dev"
  vpc_id                = module.network.vpc_id
  public_subnet_ids     = module.network.public_subnet_ids
  alb_security_group_id = module.security.alb_security_group_id
}
```

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `project_name` | string | obligatoire | Préfixe des noms de ressources |
| `environment` | string | obligatoire | `dev`, `test` ou `prod` |
| `vpc_id` | string | obligatoire | ID du VPC (sortie du module network) |
| `public_subnet_ids` | list(string) | obligatoire | Au moins deux sous-réseaux publics (sortie du module network) |
| `alb_security_group_id` | string | obligatoire | Security Group du Load Balancer (sortie du module security) |
| `target_port` | number | `80` | Port des instances |
| `health_check_path` | string | `/` | Chemin testé par le health check |

`target_port` doit être égal à `app_port` du module security.

## Sorties

| Nom | Description | Utilisé par |
|---|---|---|
| `target_group_arn` | ARN du Target Group | compute |
| `alb_dns_name` | Nom DNS du Load Balancer, soit l'URL de l'application | environnement |

## Coûts et limites

- L'Application Load Balancer est facturé tant qu'il existe : le détruire après
  chaque démonstration.
- Seul un listener HTTP (port 80) est créé. Le port 443 est ouvert dans le
  Security Group, mais HTTPS demande un certificat, non traité à ce stade.
- La création de l'ALB n'a pas encore été testée dans le Learner Lab.