data "aws_availability_zones" "available" { state = "available" }
data "aws_caller_identity" "current" {}
resource "random_id" "suffix" { byte_length = 4 }

locals {
  name       = "${var.project}-${var.environment}"
  azs        = slice(data.aws_availability_zones.available.names, 0, 2)
  public_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_cidrs = ["10.0.11.0/24", "10.0.12.0/24"]
  db_cidrs      = ["10.0.21.0/24", "10.0.22.0/24"]
}
