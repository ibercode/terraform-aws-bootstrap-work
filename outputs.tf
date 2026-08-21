output "state_bucket_name" {
  description = "Name of the permanent Terraform state bucket."
  value       = aws_s3_bucket.terraform_state.bucket
}

output "state_bucket_arn" {
  description = "ARN of the permanent Terraform state bucket."
  value       = aws_s3_bucket.terraform_state.arn
}
