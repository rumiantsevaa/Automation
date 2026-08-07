# EC2 Patch Audit — Step Functions + SSM
 
## Overview
 
Audits every EC2 instance in the account (or a tagged subset) for pending
**apt security updates**, without needing SSH or agents beyond SSM. A Step
Functions state machine discovers instances, runs a check on each one via
SSM `SendCommand`, aggregates the results, and publishes a report to SNS.
 
Two independent layers, deployed by a single `terraform apply`:
 
- **Permanent stack** (CloudFormation, `cfn-permanent-infra.yaml`) — the
  durable pieces: IAM roles, the SSM command document, the SNS topic.
  These rarely change and are safe to leave running indefinitely.
- **Per-run stack** (Terraform-managed) — the Step Functions state machine
  and the aggregator Lambda. This is the "means to walk the instances" —
  cheap to redeploy, and an execution is kicked off automatically on every
  `apply`.
## Architecture
 
```
terraform apply
   │
   ├─► CloudFormation stack (permanent)
   │      ├─ IAM Role: Step Functions execution
   │      ├─ IAM Role: Lambda execution (aggregator)
   │      ├─ SSM Document: AptSecurityCheck (command document)
   │      └─ SNS Topic: patch-audit-reports
   │
   ├─► SNS subscriptions (from sns_topic_subscribers var)
   │
   ├─► Lambda: aggregate_report.py (formats the final report)
   │
   ├─► Step Functions state machine
   │      1. ListInstances        (EC2 DescribeInstances, SDK integration)
   │      2. Map over instances
   │           a. SendCommand      (SSM, runs AptSecurityCheck doc)
   │           b. Wait / poll      (GetCommandInvocation until done)
   │      3. AggregateResults     (Lambda)
   │      4. PublishReport        (SNS Publish, SDK integration)
   │
   └─► null_resource: starts one execution right after apply
```
 
## Usage
 
```bash
terraform init
terraform apply \
  -var 'sns_topic_subscribers=["you@example.com"]' \
  -var 'instance_tag_key=PatchAudit' \
  -var 'instance_tag_value=true'
```
 
After apply, the state machine runs once automatically. Check your inbox
(SNS subscriber) for the report, or re-trigger manually:
 
```bash
aws stepfunctions start-execution \
  --state-machine-arn "$(terraform output -raw state_machine_arn)" \
  --input '{}'
```
 
Tear down the per-run layer without touching the permanent roles/SNS topic:
 
```bash
terraform destroy -target=aws_sfn_state_machine.patch_audit \
                   -target=aws_lambda_function.aggregate_report
```
 
---
 
## What the Check Actually Does (`AptSecurityCheck` SSM document)
 
On each targeted instance:
 
1. Runs `apt-get update -qq` (metadata refresh only, no packages changed)
2. Runs `apt-get -s dist-upgrade` (simulate-only, `-s`) and filters the
   simulated actions for packages coming from a `-security` pocket
3. Emits a JSON blob: `{"instance_id", "pending_security_packages": [...],
   "count": N}` to stdout, which SSM captures as the command output
No packages are ever actually installed — every apt invocation is
simulate-only (`-s` / `--dry-run`).
 
## What the Aggregator Lambda Does (`aggregate_report.py`)
 
1. Receives the Map state's list of per-instance SSM results
2. Parses each instance's JSON output (or records a failure if the
   command errored / instance was unreachable via SSM)
3. Builds a plain-text report: total instances checked, how many have
   pending security updates, and the package list per instance
4. Returns `{"report_text": ..., "instances_with_updates": N}` for the
   next state to publish to SNS
---
 
## Key Variables
 
| Variable | Description |
|---|---|
| `sns_topic_subscribers` | List of emails to notify with the report |
| `instance_tag_key` / `instance_tag_value` | Optional filter — if unset, all running instances are checked |
| `ssm_command_timeout_seconds` | Per-instance timeout for the apt check |
| `map_max_concurrency` | How many instances Step Functions checks in parallel |
| `project_name` | Prefix used for the CFN stack and resource names |
 
---
 
## Design Decisions
 
- **Roles are permanent, execution is not** — IAM roles and the SSM
  document don't need to churn every run, so they live in a CloudFormation
  stack that's applied once (idempotent) and left alone. The state machine
  and Lambda, which are cheap and might be iterated on often, are plain
  Terraform resources re-applied each time.
- **SDK integrations over glue Lambdas** — `DescribeInstances`,
  `SendCommand`, `GetCommandInvocation`, and `Publish` are called directly
  from Step Functions via optimized SDK integrations. Only the aggregation
  step (real formatting logic) gets an actual Lambda.
- **Simulate-only checks** — every apt command run on target instances is
  dry-run; this audits, it never patches.
- **No SSH, no bastion, no open ports** — SSM Session Manager's existing
  agent/channel is reused, so there's nothing new to expose on the
  instances themselves.
 
