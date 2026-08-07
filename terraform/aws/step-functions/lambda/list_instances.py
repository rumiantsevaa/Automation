"""
Returns the IDs of running EC2 instances, optionally narrowed to a single
tag key/value pair.

Event shape:
{
  "tag_key": "PatchAudit",   # optional, empty string means "no filter"
  "tag_value": "true"        # ignored if tag_key is empty
}
"""

import boto3

ec2 = boto3.client("ec2")


def handler(event, context):
    tag_key = (event.get("tag_key") or "").strip()
    tag_value = (event.get("tag_value") or "").strip()

    filters = [{"Name": "instance-state-name", "Values": ["running"]}]
    if tag_key:
        filters.append({"Name": f"tag:{tag_key}", "Values": [tag_value]})

    instance_ids = []
    paginator = ec2.get_paginator("describe_instances")
    for page in paginator.paginate(Filters=filters):
        for reservation in page.get("Reservations", []):
            for instance in reservation.get("Instances", []):
                instance_ids.append(instance["InstanceId"])

    return {"instance_ids": instance_ids}
