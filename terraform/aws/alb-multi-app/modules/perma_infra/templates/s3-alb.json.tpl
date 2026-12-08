{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ALBLogsAllow",
      "Effect": "Allow",
      "Principal": {
        "AWS": "arn:aws:iam::${elb_account_id}:root"
      },
      "Action": "s3:PutObject",
      "Resource": "arn:aws:s3:::${bucket_name}/alb-logs/*"
    }
  ]
}