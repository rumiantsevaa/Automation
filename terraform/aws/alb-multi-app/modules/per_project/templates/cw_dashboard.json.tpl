{
  "widgets": [
    {
      "type": "metric",
      "x": 0,
      "y": 0,
      "width": 12,
      "height": 6,
      "properties": {
        "title": "${instance_name} — CPU Utilization",
        "region": "${region}",
        "metrics": [
          ["tf_server", "cpu_usage_active", "InstanceId", "${instance_id}", { "label": "CPU Active (Agent)" }],
          ["tf_server", "cpu_usage_steal", "InstanceId", "${instance_id}", { "label": "CPU Steal (Agent)" }]
        ],
        "period": 60,
        "stat": "Average",
        "view": "timeSeries"
      }
    },
    {
      "type": "metric",
      "x": 12,
      "y": 0,
      "width": 12,
      "height": 6,
      "properties": {
        "title": "${instance_name} — Memory Utilization",
        "region": "${region}",
        "metrics": [
          ["tf_server", "mem_used_percent", "InstanceId", "${instance_id}", { "label": "Memory Used %" }]
        ],
        "period": 60,
        "stat": "Average",
        "view": "timeSeries"
      }
    },
    {
      "type": "metric",
      "x": 0,
      "y": 6,
      "width": 12,
      "height": 6,
      "properties": {
        "title": "${instance_name} — Disk Usage %",
        "region": "${region}",
        "metrics": [
          ["tf_server", "disk_used_percent", "InstanceId", "${instance_id}", { "label": "Root Partition (/)" }]
        ],
        "period": 60,
        "stat": "Average",
        "view": "timeSeries"
      }
    },
    {
      "type": "metric",
      "x": 12,
      "y": 6,
      "width": 12,
      "height": 6,
      "properties": {
        "title": "${instance_name} — Swap Utilization",
        "region": "${region}",
        "metrics": [
          ["tf_server", "swap_used_percent", "InstanceId", "${instance_id}", { "label": "Swap Used %" }]
        ],
        "period": 60,
        "stat": "Average",
        "view": "timeSeries"
      }
    }
  ]
}