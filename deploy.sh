#!/bin/bash

CI_USER=$TF_VAR_ci_user

R='\033[0;31m'
G='\033[0;32m'
B='\033[0;34m'
NC='\033[0m'

set -e

echo -e "${B} [1/3] Terraform: Provisioning infrastructure (...) ${NC}"
terraform apply -auto-approve -compact-warnings > terraform_deploy.log 2>&1 || { echo -e "${R} Terraform failed - Check terraform_deploy.log ${NC}"; exit 1; }
echo -e "${G} Done. (Logs saved to terraform_deploy.log)"


echo -e "${B} [2/3] Ansible: Configuring K3s cluster (...) ${NC}"
ansible-playbook -i ansible/inventory.ini ansible/playbooks/k3s-setup.yml > ansible_deploy.log 2>&1 || { echo -e "${R} Ansible failed - Check ansible_deploy.log ${NC} "; exit 1; }
echo -e "${G} Done. (Logs saved to ansible_deploy.log) ${NC}"

echo -e "${B} [3/3] Finalizing: Checking Cluster Status (...) ${NC}"
echo "--------------------------------------------------"
ssh -o StrictHostKeyChecking=no "$CI_USER"@10.0.0.101 "sudo kubectl get nodes -o wide"
echo "--------------------------------------------------"