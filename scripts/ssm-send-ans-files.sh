#!/bin/bash
set -euo pipefail

cleanup() {
  rm -f ${TAR_PATH}
  if [ -n "${S3_BUCKET:-}" ] && [ -n "${S3_PREFIX:-}" ]; then
    aws s3 rm "s3://${S3_BUCKET}/${S3_PREFIX}/" --recursive >/dev/null 2>&1 || true
  fi
}
trap cleanup EXIT

EC2_ID="$(terraform -chdir=../terraform output -raw ansible_controller_id)"
S3_BUCKET="$(terraform -chdir=../terraform output -raw s3_bucket_name)"
RUN_ID="$(date +%Y%m%d%H%M%S)"
S3_PREFIX="ephemeral-runs/${RUN_ID}"
INI_PATH="../tmp/inventory.ini"
TAR_PATH="../tmp/ansible.tar.gz"
ANS_DIR="../ansible"

if [ -z "$EC2_ID" ]; then
  echo "Error: missing ansible_controller_id from terraform output" >&2
  exit 1
fi

if [ ! -f "$INI_PATH" ]; then
  echo "Error: missing inventory file in tmp/" >&2
  exit 1
fi

mkdir -p "$(dirname "$TAR_PATH")"
if [ ! -d "$ANS_DIR" ]; then
  echo "Error: missing ansible directory at $ANS_DIR" >&2
  exit 1
fi

tar -czf ${TAR_PATH} -C ${ANS_DIR} .
aws s3 cp ${TAR_PATH} "s3://${S3_BUCKET}/${S3_PREFIX}/ansible.tar.gz"
aws s3 cp ${INI_PATH} "s3://${S3_BUCKET}/${S3_PREFIX}/inventory.ini"

CMD_ID=$(aws ssm send-command \
  --instance-ids "$EC2_ID" \
  --document-name "AWS-RunShellScript" \
  --parameters file://<(cat <<EOF
{
  "commands": [
    "cloud-init status --wait",
    "rm -rf /home/ubuntu/ansible-work",
    "mkdir -p /home/ubuntu/ansible-work",
    "aws s3 cp s3://${S3_BUCKET}/${S3_PREFIX}/ansible.tar.gz /home/ubuntu/ansible-work/ansible.tar.gz",
    "aws s3 cp s3://${S3_BUCKET}/${S3_PREFIX}/inventory.ini /home/ubuntu/ansible-work/inventory.ini",
    "tar -xzf /home/ubuntu/ansible-work/ansible.tar.gz -C /home/ubuntu/ansible-work",
    "rm -f /home/ubuntu/ansible-work/ansible.tar.gz",
    "chown -R ubuntu:ubuntu /home/ubuntu/ansible-work"
  ]
}
EOF
) \
  --query "Command.CommandId" \
  --output text)

aws ssm wait command-executed --command-id "$CMD_ID" --instance-id "$EC2_ID"

INVOCATION_JSON=$(aws ssm get-command-invocation \
  --command-id "$CMD_ID" \
  --instance-id "$EC2_ID" \
  --query "{Status:Status,Stdout:StandardOutputContent,Stderr:StandardErrorContent}" \
  --output json)

echo "$INVOCATION_JSON"

CMD_STATUS=$(printf '%s' "$INVOCATION_JSON" | python3 -c "import sys, json; print(json.load(sys.stdin)['Status'])")
if [ "$CMD_STATUS" != "Success" ]; then
  echo "Error: SSM command failed with status: ${CMD_STATUS}" >&2
  exit 1
fi

echo "Ansible inventory & playbooks successfully sent to ${EC2_ID}"
