"""
EC2 power scheduler.

Invoked on a schedule (see terraform: EventBridge Scheduler) with a payload
shaped like {"action": "start"} or {"action": "stop"}. Looks up the current
state of each managed instance and only issues an API call when the instance
isn't already in the desired state, so repeated invocations are idempotent.
"""
from __future__ import annotations

import json
import logging
import os
from typing import Literal

import boto3

logger = logging.getLogger()
logger.setLevel(os.environ.get("LOG_LEVEL", "INFO"))

_REGION = os.environ["AWS_REGION_TARGET"]
_INSTANCE_IDS = [i.strip() for i in os.environ["MANAGED_INSTANCE_IDS"].split(",") if i.strip()]

_ec2 = boto3.client("ec2", region_name=_REGION)

Action = Literal["start", "stop"]
_DESIRED_STATE = {"start": "running", "stop": "stopped"}
_TRANSITION_LABEL = {"start": "starting", "stop": "stopping"}


def lambda_handler(event: dict, context) -> dict:
    action: str | None = event.get("action")

    if action not in ("start", "stop"):
        logger.error("Rejected invocation with invalid action=%r", action)
        return _response(400, {"error": "action must be 'start' or 'stop'"})

    logger.info("Running action=%s against %d instance(s)", action, len(_INSTANCE_IDS))

    current = _describe_states(_INSTANCE_IDS)
    outcomes = [_apply_action(instance_id, action, current.get(instance_id, "unknown"))
                for instance_id in _INSTANCE_IDS]

    return _response(200, outcomes)


def _describe_states(instance_ids: list[str]) -> dict[str, str]:
    resp = _ec2.describe_instances(InstanceIds=instance_ids)
    states: dict[str, str] = {}
    for reservation in resp["Reservations"]:
        for instance in reservation["Instances"]:
            states[instance["InstanceId"]] = instance["State"]["Name"]
    return states


def _apply_action(instance_id: str, action: Action, current_state: str) -> dict:
    if current_state == _DESIRED_STATE[action]:
        logger.info("instance=%s already %s, skipping", instance_id, current_state)
        return {"instance_id": instance_id, "previous_state": current_state, "action": "no_action"}

    if action == "stop":
        _ec2.stop_instances(InstanceIds=[instance_id])
    else:
        _ec2.start_instances(InstanceIds=[instance_id])

    label = _TRANSITION_LABEL[action]
    logger.info("instance=%s %s (was %s)", instance_id, label, current_state)
    return {"instance_id": instance_id, "previous_state": current_state, "action": label}


def _response(status_code: int, body) -> dict:
    return {"statusCode": status_code, "body": json.dumps(body)}
