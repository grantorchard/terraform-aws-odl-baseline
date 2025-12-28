### --- Capture current context --- ###

data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}
data "aws_region" "current" {}

### --- Create bucket, block public access, enable versioning, and enforce HTTPS access --- ###
resource "aws_s3_bucket" "this" {
  bucket = var.name
  lifecycle {
    ignore_changes = [ tags ]
  }
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket = aws_s3_bucket.this.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id
  versioning_configuration {
    status = "Enabled"
  }
}

### --- Cloudtrail Setup ---###
resource "aws_cloudtrail" "this" {
    depends_on = [ aws_s3_bucket_policy.this ]
  name                          = var.name
  s3_bucket_name                = aws_s3_bucket.this.id
  region = "ap-southeast-2"
  enable_log_file_validation = true

  event_selector {
    exclude_management_event_sources = []
    include_management_events = true
    read_write_type = "All"
    data_resource {
      type = "AWS::S3::Object"
      values = [
        "arn:aws:s3"
      ]
    }
  }
  insight_selector {
    insight_type = "ApiCallRateInsight"
  }
  insight_selector {
    insight_type = "ApiErrorRateInsight"
  }
}


data "aws_iam_policy_document" "this" {
  statement {
    sid    = "AWSCloudTrailAclCheck"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }

    actions   = ["s3:GetBucketAcl"]
    resources = [aws_s3_bucket.this.arn]
    condition {
      test     = "StringEquals"
      variable = "aws:SourceArn"
      values   = ["arn:${data.aws_partition.current.partition}:cloudtrail:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:trail/${var.name}"]
    }
  }
  statement {
    sid    = "AWSCloudTrailWrite"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }

    actions   = ["s3:PutObject"]
    resources = ["${aws_s3_bucket.this.arn}/AWSLogs/${data.aws_caller_identity.current.account_id}/*"]

    condition {
      test     = "StringEquals"
      variable = "s3:x-amz-acl"
      values   = ["bucket-owner-full-control"]
    }
    condition {
      test     = "StringEquals"
      variable = "aws:SourceArn"
      values   = ["arn:${data.aws_partition.current.partition}:cloudtrail:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:trail/${var.name}"]
    }
  }
 }

resource "aws_s3_bucket_policy" "this" {
  bucket = aws_s3_bucket.this.id
  policy = data.aws_iam_policy_document.this.json
}




# arn:aws:cloudtrail:ap-southeast-2:311141537821:trail/grant-cloudtrail-wiz
# arn:aws:cloudtrail:ap-southeast-2:311141537821:trail/${var.name}


# arn:aws:s3:::${var.name}/prefix/AWSLogs/311141537821/*
# arn:aws:cloudtrail:ap-southeast-2:311141537821:trail/${var.name}

