#! /bin/bash

# Set up registry
if [ ! -f /etc/containers/config.lock ]
then
    echo '  
    [[registry]]
    location = "localhost:32000"
    insecure = true' | sudo tee -a /etc/containers/registries.conf
    sudo touch /etc/containers/config.lock
else
    echo "Lock file present, will not re-add config"
    
fi

# Test registry setup
until curl http://localhost:32000/v2/; do
  echo "Waiting for registry to come online..."
  sleep 10
done

# Build Backend image
(cd images/custodian-backend && podman build -t localhost:32000/custodian-backend:latest . && podman push localhost:32000/custodian-backend)

# Build Database image
(cd images/custodian-db && podman build -t localhost:32000/custodian-db:latest . && podman push localhost:32000/custodian-db)

# # Build Frontend image
(cd images/custodian-frontend && podman build -t localhost:32000/custodian-frontend:latest . && podman push localhost:32000/custodian-frontend)

# # Build Queue image
(cd images/custodian-queue && podman build -t localhost:32000/custodian-queue:latest . && podman push localhost:32000/custodian-queue)
