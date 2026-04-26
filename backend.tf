# Remote state backend.
# First create the S3 bucket and DynamoDB lock table, then uncomment and update this block.
# terraform {
#   backend "s3" {
#     bucket         = "REPLACE_WITH_TFSTATE_BUCKET"
#     key            = "aws-native-3tier/prod/terraform.tfstate"
#     region         = "ap-south-1"
#     dynamodb_table = "REPLACE_WITH_LOCK_TABLE"
#     encrypt        = true
#   }
# }
