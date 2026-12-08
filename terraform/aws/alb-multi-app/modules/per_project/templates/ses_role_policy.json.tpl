{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowSESSend",
      "Effect": "Allow",
      "Action": [
        "ses:SendEmail",
        "ses:SendRawEmail"
      ],
      "Resource": [
        "${identity_arn}",
        "${config_set_arn}"
      ],
      "Condition": {
        "StringEquals": {
          "ses:FromAddress": "${from_address}"
        }
      }
    }
  ]
}