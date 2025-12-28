# module "wiz" {
#   source        = "https://s3-us-east-2.amazonaws.com/wizio-public/deployment-v2/aws/wiz-aws-native-terraform-terraform-module.zip"
#   external-id   = "ea72d577-93f7-46b0-8e13-c6f259ef405c"
#   data-scanning = false
#   lightsail-scanning = false
#   eks-scanning         = false
#   terraform-bucket-scanning = true
#   remote-arn    = "arn:aws:iam::830522659852:role/prod-us36-AssumeRoleDelegator"
#   rolename = "WizAccess-Role-odl_user_2004860"
# }

data "aws_iam_role" "this" {
  name = "WizAccess-Role"
}

resource "wiz_aws_connector" "this" {
  name = "grantorchard_odl_user_2004860"
  auth_params {
    customer_role_arn = data.aws_iam_role.this.arn
  }
  extra_config {
    audit_log_monitor_enabled = true
    dns_log_monitor_enabled = false
    excluded_accounts = []
    excluded_organization_units = []
    included_accounts = []
    included_organization_units = []
    network_log_monitor_enabled = false
    opted_in_regions = []
    skip_organization_scan = true
    cloud_trail_config {
      bucket_name = aws_s3_bucket.this.bucket
      bucket_sub_account = module.aws_cloud_events.bucket_account
      notifications_sqs_options {
        assume_role_account_id = module.aws_cloud_events.bucket_account
        override_queue_url = module.aws_cloud_events.sqs_queue_url
        region = data.aws_region.current.region
      }
    }
    scheduled_security_tool_scanning_settings {
      enabled = true
      public_buckets_scanning_enabled = false 
    }
  }

}

module "aws_cloud_events" {
    # depends_on = [ wiz_aws_connector.this ]
  source = "https://wizio-public.s3.amazonaws.com/deployment-v3/aws/terraform/2317/wiz-aws-cloud-events-terraform-module.zip"
  integration_type = "S3"
  cloudtrail_bucket_arn = aws_s3_bucket.this.arn
  wiz_access_role_arn = data.aws_iam_role.this.arn
}


resource "aws_vpc" "this" {
  cidr_block = "10.0.0.0/16"
}

#arn:aws:iam::311141537821:role/WizAccess-Role
