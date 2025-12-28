output "wiz_connector_arn" {
  value = data.aws_iam_role.this.arn
}

output "local_directory" {
  value = basename(path.cwd)
  #value = element(split("/", path.cwd), length(split("/", path.cwd)) -1)
}

# output "directory" {
#   value = path.
# }

output "GetBucketAcl" {
    value = "arn:${data.aws_partition.current.partition}:cloudtrail:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:trail/grant-cloudtrail-wiz"
}

output "PutObject" {
  value = "${aws_s3_bucket.this.arn}/prefix/AWSLogs/${data.aws_caller_identity.current.account_id}/*"
}

output "PutObject2" {
  value = "arn:${data.aws_partition.current.partition}:cloudtrail:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:trail/grant-cloudtrail-wiz"
}

output "bucket_arn" {
  value = aws_s3_bucket.this.arn
}

output "bucket_name" {
    value = module.aws_cloud_events.bucket_name
}

output "bucket_account" {
    value = module.aws_cloud_events.bucket_account
}

output "sqs_url" {
    value = module.aws_cloud_events.sqs_queue_url
}