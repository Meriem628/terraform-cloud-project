# Module database

Crée la base de données MySQL de la plateforme sur Amazon RDS, placée dans des
sous-réseaux privés et protégée par un Security Group qui n'accepte que les
instances applicatives.

## Ressources créées

| Ressource | Rôle |
|---|---|
| DB Subnet Group | Sous-réseaux privés DB où RDS place la base |
| Parameter Group | Paramètres MySQL (jeu de caractères UTF-8) |
| Instance RDS MySQL | La base de données |

La base n'a pas d'adresse IP publique (`publicly_accessible = false`) et son
stockage est chiffré.

## Utilisation

```hcl
module "database" {
  source = "../../modules/database"

  project_name          = "cloud5"
  environment           = "dev"
  private_db_subnet_ids = module.network.private_db_subnet_ids
  db_security_group_id  = module.security.db_security_group_id
  db_password           = var.db_password
}
```

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `project_name` | string | obligatoire | Préfixe des noms de ressources |
| `environment` | string | obligatoire | `dev`, `test` ou `prod` |
| `private_db_subnet_ids` | list(string) | obligatoire | Au moins deux sous-réseaux privés DB (module network) |
| `db_security_group_id` | string | obligatoire | Security Group de la base (module security) |
| `db_password` | string (sensible) | obligatoire | Mot de passe administrateur, 12 caractères minimum |
| `db_name` | string | `appdb` | Nom de la base créée |
| `db_username` | string | `dbadmin` | Utilisateur administrateur |
| `db_instance_class` | string | `db.t3.micro` | Classe de l'instance |
| `allocated_storage` | number | `20` | Stockage en Go |
| `engine_version` | string | `8.4.13` | Version de MySQL |
| `multi_az` | bool | `false` | Réplique dans une seconde zone |
| `backup_retention_period` | number | `1` | Jours de sauvegarde automatique |

## Sorties

| Nom | Description |
|---|---|
| `db_address` | Nom DNS de la base, joignable uniquement depuis les instances |

## Gestion du mot de passe

- Aucune valeur par défaut : le mot de passe n'est jamais écrit dans le dépôt Git.
- La variable est marquée `sensitive` : Terraform masque sa valeur dans le plan.
- En local, le fournir par une variable d'environnement :
  `$env:TF_VAR_db_password = "..."` (PowerShell).
- Dans le pipeline, le fournir par un secret GitHub.
- Caractères interdits par RDS dans le mot de passe : `/`, `@`, `"`, apostrophe
  et espace.
- Limite : Terraform écrit le mot de passe dans le fichier d'état. Celui-ci est
  stocké dans un bucket S3 chiffré, versionné et sans accès public.

## Choix

- Moteur MySQL, version choisie parmi celles proposées par RDS dans la région.
- Le Parameter Group utilise la famille `mysql8.4` : elle doit correspondre à la
  version majeure du moteur. Changer de version majeure impose de la modifier.
- `skip_final_snapshot = true` et `deletion_protection = false` permettent de
  détruire l'environnement avec `terraform destroy`. Pour une production réelle,
  il faudrait les inverser afin de ne pas perdre les données.

## Coûts et limites

- L'instance RDS et son stockage sont facturés tant qu'ils existent : détruire
  l'environnement après chaque démonstration. Activer `multi_az` double le coût.
- La création de l'instance prend plusieurs minutes.
- Non testé dans le Learner Lab : la version `8.4.13`, la classe `db.t3.micro`,
  le chiffrement du stockage et les paramètres du Parameter Group.