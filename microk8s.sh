#! /bin/bash

# Enable packages
echo "Enabling Microk8s packages..."
microk8s status --wait-ready
microk8s enable host-access
microk8s enable dashboard
microk8s enable dns
microk8s enable ingress
microk8s enable registry
microk8s enable community
microk8s enable traefik
microk8s enable openebs