#!/bin/bash

# variables
REPO_DIR="/home/${target_user}/devops-bootcamp-project"

# install ansible
apt-get update -y
apt-get install -y software-properties-common
add-apt-repository --yes --update ppa:ansible/ansible
apt install -y ansible

# fetch ansible role (docker)
ansible-galaxy role install geerlingguy.docker

# clone project repo (public) and transfer ownership
if [ ! -d "$REPO_DIR/.git" ]; then
  git clone https://github.com/harith-mn/devops-bootcamp-project.git "$REPO_DIR"
fi
chown -R "${target_user}:${target_user}" "$REPO_DIR"
