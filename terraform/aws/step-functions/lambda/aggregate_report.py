"""
Aggregates the Step Functions Map output (one entry per audited instance)
into a single plain-text report and a small summary the caller can use
to decide follow-up actions.

Expected event shape:
{
  "instance_results": [
    {
      "instance_id": "i-0123456789abcdef0",
      "status": "Success" | "Failed" | "TimedOut" | "Cancelled",
      "output": "<raw stdout from the SSM command, ideally JSON>"
    },
    ...
  ]
}
"""

import json


def _parse_instance_output(entry):
    instance_id = entry.get("instance_id", "unknown")
    status = entry.get("status", "Unknown")
    raw_output = entry.get("output", "") or ""

    if status != "Success":
        return {
            "instance_id": instance_id,
            "ok": False,
            "reason": f"SSM command status: {status}",
            "packages": [],
        }

    try:
        parsed = json.loads(raw_output.strip().splitlines()[-1])
        packages = parsed.get("pending_security_packages", [])
        packages = [p for p in packages if p]
        return {
            "instance_id": instance_id,
            "ok": True,
            "reason": None,
            "packages": packages,
        }
    except (ValueError, IndexError, AttributeError):
        return {
            "instance_id": instance_id,
            "ok": False,
            "reason": "Could not parse command output",
            "packages": [],
        }


def handler(event, context):
    raw_results = event.get("instance_results", [])
    parsed = [_parse_instance_output(r) for r in raw_results]

    total = len(parsed)
    unreachable = [p for p in parsed if not p["ok"]]
    with_updates = [p for p in parsed if p["ok"] and p["packages"]]
    clean = [p for p in parsed if p["ok"] and not p["packages"]]

    lines = []
    lines.append("EC2 Apt Security Patch Audit")
    lines.append("=" * 32)
    lines.append(f"Instances checked:        {total}")
    lines.append(f"Up to date:               {len(clean)}")
    lines.append(f"Pending security updates: {len(with_updates)}")
    lines.append(f"Unreachable / errored:    {len(unreachable)}")
    lines.append("")

    if with_updates:
        lines.append("Instances with pending security updates:")
        for entry in with_updates:
            pkg_list = ", ".join(entry["packages"])
            lines.append(f"  - {entry['instance_id']}: {pkg_list}")
        lines.append("")

    if unreachable:
        lines.append("Instances that could not be checked:")
        for entry in unreachable:
            lines.append(f"  - {entry['instance_id']}: {entry['reason']}")
        lines.append("")

    report_text = "\n".join(lines)

    return {
        "report_text": report_text,
        "instances_checked": total,
        "instances_with_updates": len(with_updates),
        "instances_unreachable": len(unreachable),
    }
