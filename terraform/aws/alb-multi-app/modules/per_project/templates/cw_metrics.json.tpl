{
  "agent": {
    "metrics_collection_interval": 60,
    "run_as_user": "cwagent",
    "region": "${region}",
    "usage_metadata": [
      {
        "ObservabilitySolution": "ec2_health"
      }
    ]
  },
  "metrics": {
    "namespace": "tf_server",
    "append_dimensions": {
      "InstanceId": "$${aws:InstanceId}"
    },
    "aggregation_dimensions": [
      ["InstanceId"]
    ],
    "metrics_collected": {
      "cpu": {
        "totalcpu": true,
        "measurement": ["cpu_usage_active", "cpu_usage_steal"]
      },
      "mem": {
        "measurement": ["mem_used_percent"]
      },
      "disk": {
        "resources": ["/"],
        "measurement": ["disk_used_percent"],
        "drop_device": true
      },
      "swap": {
        "measurement": ["swap_used_percent"]
      }
    }
  }
}