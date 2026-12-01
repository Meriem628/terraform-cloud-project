# Module storage

Configure un bucket S3 **existant** : versioning, chiffrement, blocage de
l'accès public et règle de cycle de vie.

## Pourquoi le bucket n'est pas créé par Terraform

Dans le Learner Lab AWS Academy, une SCP interdit l'action
`s3:GetBucketObjectLockConfiguration`, que la ressource `aws_s3_bucket` utilise
à chaque lecture. Le bucket est donc créé par le script
`scripts/create-storage-bucket.ps1`, puis configuré par ce module, qui reçoit
seulement son nom.

Sur un compte sans cette restriction, il suffirait d'ajouter une ressource
`aws_s3_bucket` dans ce module.

## Ressources créées

| Ressource | Rôle |
|---|---|
| Versioning | Conserve les versions successives des fichiers |
| Chiffrement | AES-256 sur tous les fichiers |
| Blocage de l'accès public | Les 4 options activées |
| Règle de cycle de vie | Supprime les anciennes versions après N jours et les envois inachevés après 7 jours |

## Utilisation

1. Créer le bucket :

```powershell
.\scripts\create-storage-bucket.ps1 -Environment dev
```

2. Appeler le module avec le nom affiché :

```hcl
module "storage" {
  source      = "../../modules/storage"
  bucket_name = "cloud5-dev-storage-<numero-de-compte>"
}
```

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `bucket_name` | string | obligatoire | Nom du bucket existant |
| `noncurrent_version_expiration_days` | number | `30` | Jours avant suppression des anciennes versions |

## Sorties

| Nom | Description |
|---|---|
| `bucket_name` | Nom du bucket configuré |

## Limites

- Le bucket est créé hors de Terraform : sa suppression doit aussi se faire hors
  de Terraform (`terraform destroy` retire la configuration, pas le bucket).
- Les tags du bucket sont posés par le script, avec `ManagedBy = AWS-CLI`.
- Non testé dans le Learner Lab : la configuration par Terraform du versioning,
  du chiffrement, du blocage public et du cycle de vie.