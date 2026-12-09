#!/bin/bash

# variables
ARCH="$(uname -m)"

# base pkgs
apt-get update -y
apt-get install -y software-properties-common unzip curl

# install aws cli v2
if ! command -v aws >/dev/null 2>&1; then
  curl -s "https://awscli.amazonaws.com/awscli-exe-linux-$${ARCH}.zip" -o /tmp/awscliv2.zip
  unzip -q /tmp/awscliv2.zip -d /tmp
  /tmp/aws/install
  rm -rf /tmp/awscliv2.zip /tmp/aws
fi

# install ansible
add-apt-repository --yes --update ppa:ansible/ansible
apt install -y ansible

# get ansible roles (docker & prometheus node exporter)
sudo -H -u ubuntu ansible-galaxy role install geerlingguy.docker geerlingguy.node_exporter
sudo -H -u ubuntu ansible-galaxy collection install community.docker
