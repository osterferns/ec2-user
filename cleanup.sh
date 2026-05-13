#! /bin/bash

microk8s.kubectl delete -f custodian/custodian-db-persistent-volume.yaml \
              -f custodian/custodian-db-persistent-volume-claim.yaml \
              -f custodian/custodian-services.yaml \
              -f custodian/custodian-deployment.yaml \
              -f custodian/custodian-ingress.yaml \
              -f keycloak/keycloak.yaml \
              -f keycloak/keycloak-ingress.yaml \
              -f keycloak/keycloak-service.yaml

microk8s.disable dashboard dns registry ingress host-access traefik openebs community
microk8s.disable hostpath-storage:destroy-storage
sudo snap remove microk8s
sudo yum remove snapd zip git iptables docker -y
sudo rm /snap
sudo rm /etc/containers/config.lock