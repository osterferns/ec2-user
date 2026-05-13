#! /bin/bash

# Install prerequisites
chmod +x prereqs.sh
source prereqs.sh

# Set up microK8s
chmod +x microk8s.sh
source microk8s.sh

# Building Docker images and pushing to local image registry
chmod +x build-images.sh
source build-images.sh

# Deploying Custodian
chmod +x build.sh
source build.sh