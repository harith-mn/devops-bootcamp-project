#!/bin/bash
set -euo pipefail

EC2_ID="$(terraform -chdir=../terraform output -raw ansible_controller_id)"
KEY_PATH="../tmp/id_ed25519"

if [ -z "$EC2_ID" ]; then
  echo "Error: missing ansible_controller_id from terraform output" >&2
  exit 1
fi

if [ -z "$KEY_PATH" ]; then
  echo "Error: missing ssh private key on tmp/" >&2
  exit 1
fi

KEY_B64=$(base64 -w 0 "$KEY_PATH")

CMD_ID=$(aws ssm send-command \
  --instance-ids "${EC2_ID}" \
  --document-name "AWS-RunShellScript" \
  --parameters "commands=[
    \"cloud-init status --wait\",
    \"mkdir -p /home/ubuntu/.ssh\",
    \"chmod 700 /home/ubuntu/.ssh\",
    \"echo '${KEY_B64}' | base64 -d > /home/ubuntu/.ssh/id_ed25519\",
    \"chmod 600 /home/ubuntu/.ssh/id_ed25519\",
    \"chown -R ubuntu:ubuntu /home/ubuntu/.ssh\"
  ]" \
  --query "Command.CommandId" --output text)

aws ssm wait command-executed --command-id "$CMD_ID" --instance-id "$EC2_ID"

echo "SSH key successfully sent to ${EC2_ID}"
