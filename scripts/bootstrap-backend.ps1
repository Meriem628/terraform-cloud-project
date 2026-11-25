# Crée et configure le bucket S3 qui stocke l'état Terraform.
# AWS CLI est utilisé car la SCP du Learner Lab bloque aws_s3_bucket dans Terraform.

$BUCKET = "cloud5-bootstrap-tfstate-698225704125"

aws s3api create-bucket --bucket $BUCKET --region us-east-1

aws s3api put-bucket-versioning --bucket $BUCKET --versioning-configuration Status=Enabled

aws s3api put-bucket-encryption --bucket $BUCKET --server-side-encryption-configuration "Rules=[{ApplyServerSideEncryptionByDefault={SSEAlgorithm=AES256}}]"

aws s3api put-public-access-block --bucket $BUCKET --public-access-block-configuration "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"