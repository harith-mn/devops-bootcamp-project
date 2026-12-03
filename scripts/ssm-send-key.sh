#!/bin/bash

set -euo pipefail

KEY_B64="$(terraform output -raw ans_private_key_b64)"
EC2_ID="$(terraform output -raw ans_ctrl_instance_id)"

if [ -z "$KEY_B64" ] || [ -z "$EC2_ID" ]; then
  echo "Error: missing ans_private_key_b64 or ans_ctrl_instance_id from terraform output" >&2
  exit 1
fi

aws ssm send-command \
  --instance-ids "${EC2_ID}" \
  --document-name "AWS-RunShellScript" \
  --parameters "{\"commands\":[
    \"mkdir -p /home/ubuntu/.ssh\",
    \"echo '${KEY_B64}' | base64 -d > /home/ubuntu/.ssh/id_ed25519\",
    \"chmod 700 /home/ubuntu/.ssh\",
    \"chmod 600 /home/ubuntu/.ssh/id_ed25519\",
    \"chown -R ubuntu:ubuntu /home/ubuntu/.ssh\"
  ]}"
