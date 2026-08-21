variable "aws_region" {
  description = "AWS region where the Terraform state foundation is created."
  type        = string
}

variable "aws_account_id" {
  description = "Expected AWS account ID. Used as a safety control to prevent deployment to the wrong account."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.aws_account_id))
    error_message = "aws_account_id must contain exactly 12 digits."
  }
}

variable "state_bucket_prefix" {
  description = "Prefix used to derive the permanent Terraform state bucket name."
  type        = string
}
