# EC2 Patch Audit — Step Functions + SSM

## Overview

Audits every EC2 instance in the account (or a tagged subset) for pending
**apt security updates**, without needing SSH or agents beyond SSM. A Step
Functions state machine discovers instances, runs a check on each one via
SSM `SendCommand`, aggregates the results, and publishes a report to SNS.

Everything is native Terraform — no CloudFormation. The "meaty" content
(IAM policy documents, the check script, the state machine definition)
lives in its own file under `templates/`, and Terraform stitches it
together; nothing is hand-escaped inline in `.tf` files.

## Layout

```
main.tf                                 — wires everything together
variables.tf / outputs.tf / provider.tf
lambda/
  list\_instances.py                     — lists running EC2 instances (optionally tag-filtered)
  aggregate\_report.py                   — turns Map results into a plain-text report
templates/
  apt-security-check.sh                 — the actual check, plain bash, no escaping
  trust-policy-lambda.json              — assume-role policy shared by both lambda roles
  trust-policy-states.json              — assume-role policy for the Step Functions role
  policy-step-functions-execution.json.tftpl  — permissions for orchestration (needs account\_id/region)
  policy-lambda-list-instances.json     — ec2:DescribeInstances only, static
  step-functions.json.tftpl             — the ASL state machine definition
```

## Architecture

```
terraform apply
   │
   ├─► SNS topic + subscriptions
   ├─► IAM roles (Step Functions, both lambdas) — trust \& permission policies
   │      read from templates/\*.json / \*.json.tftpl, not inlined
   ├─► SSM Document — content built from templates/apt-security-check.sh
   ├─► Lambda: list\_instances, aggregate\_report
   │
   ├─► Step Functions state machine (templates/step-functions.json.tftpl)
   │      1. ListInstances        (Lambda)
   │      2. Map over instances
   │           a. SendCommand      (SSM, runs the apt-security-check doc)
   │           b. Wait / poll      (GetCommandInvocation until done)
   │      3. AggregateResults     (Lambda)
   │      4. PublishReport        (SNS Publish, SDK integration)
   │
   └─► null\_resource: starts one execution right after apply
```

## Usage

```bash
terraform init
terraform apply \\
  -var 'sns\_topic\_subscribers=\["you@example.com"]' \\
  -var 'instance\_tag\_key=PatchAudit' \\
  -var 'instance\_tag\_value=true'
```

After apply, the state machine runs once automatically. Check your inbox
(SNS subscriber) for the report, or re-trigger manually:

```bash
aws stepfunctions start-execution \\
  --state-machine-arn "$(terraform output -raw state\_machine\_arn)" \\
  --input '{}'
```

Tear down just the per-run pieces without touching roles/SNS/the SSM doc:

```bash
terraform destroy -target=aws\_sfn\_state\_machine.patch\_audit \\
                   -target=aws\_lambda\_function.aggregate\_report \\
                   -target=aws\_lambda\_function.list\_instances
```

\---

## What the Check Actually Does (`templates/apt-security-check.sh`)

On each targeted instance, via the SSM document:

1. Runs `apt-get update -qq` (metadata refresh only, no packages changed)
2. Runs `apt-get -s dist-upgrade` (simulate-only, `-s`) and filters the
simulated actions for packages coming from a `-security` pocket
3. Emits a JSON blob: `{"instance\_id", "pending\_security\_packages": \[...], "count": N}` to stdout, which SSM captures as the command output

No packages are ever actually installed — every apt invocation is
simulate-only (`-s`). The script is a real, independently readable `.sh`
file — Terraform just reads it line by line (`split("\\n", file(...))`)
into the SSM document's `runCommand` list; there's no manual
quote-escaping to keep in sync.

## What the Aggregator Lambda Does (`aggregate\_report.py`)

1. Receives the Map state's list of per-instance SSM results
2. Parses each instance's JSON output (or records a failure if the
command errored / instance was unreachable via SSM)
3. Builds a plain-text report: total instances checked, how many have
pending security updates, and the package list per instance
4. Returns `{"report\_text": ..., "instances\_with\_updates": N}` for the
next state to publish to SNS

\---

## Key Variables

|Variable|Description|
|-|-|
|`sns\_topic\_subscribers`|List of emails to notify with the report|
|`instance\_tag\_key` / `instance\_tag\_value`|Optional filter — if unset, all running instances are checked|
|`ssm\_command\_timeout\_seconds`|Per-instance timeout for the apt check|
|`map\_max\_concurrency`|How many instances Step Functions checks in parallel|
|`project\_name`|Prefix used for resource names|

\---

## Design Decisions

* **Policy documents and the script are files, not string literals** —
`templates/\*.json\[.tftpl]` and `templates/apt-security-check.sh` are
each independently readable/lintable, and `.tftpl` is only used where a
file genuinely needs a variable (account ID, region, topic ARN).
* **SDK integrations over glue Lambdas** — `SendCommand`,
`GetCommandInvocation`, and `Publish` are called directly from Step
Functions via optimized SDK integrations. Only listing instances and
aggregating results (real logic) get actual Lambdas.
* **Simulate-only checks** — every apt command run on target instances is
dry-run; this audits, it never patches.
* **No SSH, no bastion, no open ports** — SSM Session Manager's existing
agent/channel is reused, so there's nothing new to expose on the
instances themselves.

