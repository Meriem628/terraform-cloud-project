# Module compute

Crée les instances applicatives : un Launch Template qui décrit comment créer
une instance (avec le script `user_data.sh` qui installe nginx), et un Auto
Scaling Group qui maintient le nombre d'instances, les répartit sur deux zones
et les enregistre dans le Target Group du Load Balancer.

## Ressources créées

| Ressource | Rôle |
|---|---|
| Recherche d'AMI (`data`) | Trouve l'image Amazon Linux 2023 la plus récente |
| Launch Template | Modèle d'instance : image, type, Security Group, profil IAM, `user_data` |
| Auto Scaling Group | Maintient entre `min_size` et `max_size` instances dans les sous-réseaux privés |
| Politique de mise à l'échelle | Objectif de 50 % de CPU moyen |

## Application de démonstration

Le script `user_data.sh` installe nginx et crée une page qui affiche le nom de
l'instance (`hostname`). Actualiser la page plusieurs fois permet d'observer la
répartition des requêtes entre les instances.

## Utilisation

```hcl
module "compute" {
  source = "../../modules/compute"

  project_name           = "cloud5"
  environment            = "dev"
  private_app_subnet_ids = module.network.private_app_subnet_ids
  app_security_group_id  = module.security.app_security_group_id
  instance_profile_name  = module.security.instance_profile_name
  target_group_arn       = module.load_balancer.target_group_arn
  tags                   = local.common_tags
}
```

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `project_name` | string | obligatoire | Préfixe des noms de ressources |
| `environment` | string | obligatoire | `dev`, `test` ou `prod` |
| `private_app_subnet_ids` | list(string) | obligatoire | Au moins deux sous-réseaux privés (module network) |
| `app_security_group_id` | string | obligatoire | Security Group des instances (module security) |
| `instance_profile_name` | string | obligatoire | Instance profile IAM (module security) |
| `target_group_arn` | string | obligatoire | Target Group (module load-balancer) |
| `instance_type` | string | `t3.micro` | Type des instances |
| `min_size` | number | `2` | Nombre minimal d'instances |
| `max_size` | number | `4` | Nombre maximal d'instances |
| `tags` | map(string) | `{}` | Tags communs appliqués aux instances |

`max_size` doit être supérieur ou égal à `min_size` : ce contrôle a lieu au `terraform plan`.

## Sorties

| Nom | Description | Utilisé par |
|---|---|---|
| `autoscaling_group_name` | Nom de l'Auto Scaling Group | tests de panne et de capacité |

## Choix

- Le health check de l'Auto Scaling Group utilise celui du Target Group : une
  instance dont nginx ne répond plus est remplacée.
- Délai de grâce de 300 secondes après le démarrage, le temps que `user_data`
  installe nginx.
- IMDSv2 est exigé sur les instances.
- Les fins de ligne du script sont converties en LF avant l'envoi, pour éviter
  l'échec d'un script écrit sous Windows.

## Coûts et limites

- Chaque instance est facturée tant qu'elle existe : 2 au minimum. Détruire
  l'environnement après chaque démonstration.
- Un script nginx statique consomme peu de CPU : la politique de mise à
  l'échelle ne se déclenche pas d'elle-même. Pour le test, modifier la capacité
  manuellement.
- Non testé dans le Learner Lab : l'installation de nginx par `user_data`, le
  type `t3.micro`, la recherche de l'AMI et la création de l'Auto Scaling Group.