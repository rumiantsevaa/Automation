# EC2 Power Scheduler (R2 state / EventBridge Scheduler)

Scheduled EC2 start/stop via Lambda, triggered by **EventBridge Scheduler**.

Terraform state lives in **Cloudflare R2**; the Lambda deployment package must still live in **AWS S3** because Lambda cannot load code from a non-AWS endpoint.

## Layout

* `backend.tf` — R2-backed S3 backend config
* `provider.tf` — AWS provider + required Terraform version
* `variables.tf` / `terraform.tfvars.example` — inputs
* `main.tf` — packaging, IAM, Lambda, two `aws_scheduler_schedule` resources
* `outputs.tf` — ARNs/names for downstream use
* `src/handler.py` — Lambda code

## Notes

* The Lambda only calls `StartInstances`/`StopInstances` when the instance isn't already in the desired state, so repeated/duplicate invocations are safe.
* IAM policy scopes start/stop to `managed_instance_ids` only; `DescribeInstances` remains account-wide since it doesn't support resource-level ARN scoping the way start/stop do.
* R2 backend locking: R2 doesn't support DynamoDB locking, and native S3 conditional-write locking (`use_lockfile`) isn't guaranteed to work against it — treat concurrent-apply protection as your own responsibility (e.g. CI concurrency limits) rather than something the backend gives you for free.
