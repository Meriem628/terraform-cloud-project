# Cree le bucket S3 de stockage d'un environnement.
# AWS CLI est utilise car la SCP du Learner Lab empeche Terraform de creer
# un bucket (lecture de l'Object Lock refusee). Le module Terraform "storage"
# configure ensuite ce bucket (versioning, chiffrement, acces public, cycle de vie).
#
# Utilisation : .\create-storage-bucket.ps1 -Environment dev

param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("dev", "test", "prod")]
    [string]$Environment,

    [string]$ProjectName = "cloud5"
)

$ACCOUNT = aws sts get-caller-identity --query Account --output text
$BUCKET = "$ProjectName-$Environment-storage-$ACCOUNT"

aws s3api create-bucket --bucket $BUCKET --region us-east-1
aws s3api put-bucket-tagging --bucket $BUCKET --tagging "TagSet=[{Key=Project,Value=$ProjectName},{Key=Environment,Value=$Environment},{Key=Owner,Value=Meriem},{Key=ManagedBy,Value=AWS-CLI}]"


Write-Output "Bucket cree : $BUCKET"


