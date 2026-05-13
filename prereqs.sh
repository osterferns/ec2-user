#! /bin/bash

# Installing prerequisites and enabling repository
# RHEL specific
sudo yum update -y
sudo dnf install -y https://dl.fedoraproject.org/pub/epel/epel-release-latest-8.noarch.rpm
sudo dnf upgrade -y
sudo yum install snapd zip git iptables docker -y
sudo systemctl enable --now snapd.socket
sudo ln -s /var/lib/snapd/snap /snap

# Install microk8s
# Loops until snap socket is ready - without this microk8s installation will fail
until sudo snap install microk8s --classic; do
  echo "Waiting..."
  sleep 10
done
sudo snap alias microk8s.kubectl kubectl

# Add current user to group
echo "adding current user to  Microk8s usergroup..."
sudo usermod -a -G microk8s $USER
sudo chown -f -R $USER ~/.kube

#  Reload shell
echo "Before newgrp creation"
/usr/bin/newgrp microk8s <<EONG
echo "newgrp created"
id
EONG
echo "After newgrp"
source ~/.bash_profile