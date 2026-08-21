locals {
  state_bucket_name = "${var.state_bucket_prefix}-${var.aws_account_id}-${var.aws_region}"

  common_tags = {
    ManagedBy = "Terraform"
    Project   = "terraform-aws-bootstrap-work"
    Purpose   = "terraform-state"
  }
}
