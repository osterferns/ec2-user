#! /bin/bash

microk8s.kubectl apply -f custodian/custodian-db-persistent-volume.yaml \
              -f custodian/custodian-db-persistent-volume-claim.yaml \
              -f custodian/custodian-services.yaml \
              -f custodian/custodian-deployment.yaml \
              -f custodian/custodian-ingress.yaml \
              -f keycloak/keycloak.yaml \
              -f keycloak/keycloak-ingress.yaml \
              -f keycloak/keycloak-service.yaml