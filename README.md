# Environment setup script
This script is used to install and start the required services to run the Custodian stack.

The script is tailored for RHEL, but can be modified to run on other flavours of linux.
- The main script is the install.sh script. This will run through the other scripts, building the completed system. The other scripts are sectioned out to allow for ease of modification/improvements and to allow for re-running sections of the code instead of the whole script all at once if need be.

To access the dashboard, run `kubectl -n kube-system edit service kubernetes-dashboard`
change `ClusterIP` to `NodePort`, and save and exit the editor. This will allow the dashboard to be accessed.

To get the login token for the dashboard run `kubectl describe secret -n kube-system microk8s-dashboard-token`

## 1. Prereqs

1. RHEL Subscription set-up

## 2. Scripts
### 2.1 install.sh

This script calls the other 4 main scripts, details of which will follow.

### 2.2 prereqs.sh

Provided there is a valid RHEL subscription set up, this script will install:
- snapd
- zip
- git
- iptables
- podman

If this script needs to be run on other systems, line 5-10 will need to be modified to use different package managers E.G aptitude or apt. Snap is also only rrquired on non-ubuntu systems, as ubuntu ships with it by default.

### 2.3 microk8s.sh

Microk8s will wait to be initialised, then will enable the following add-ons:
- host-access
- dashboard
- dns
- ingress
- registry
- community
- traefik
- openebs

Note: the order of the addons is important e.g the "community" addon contains the "traefik" and "openEBS" add-ons. They will fail to be added if the order is wrong. 

### 2.4 build-images.sh

The script will check to see if the configuration to allow the local unsecured repository is in place, if not it will create it. This is to allow the script to be re-run without appending unneeded lines to the config file.

It will then wait until the repository is initialised and accepting connections before building the docker images with podman.

### 2.5 cleanup.sh

This script removes all kubernetes resources, disables microk8s, and uninstalls all binaries installed in the previous steps.

## 3. Dockerfiles

### 3.1 Custodian Frontend

This dockerfile builds and starts the frontend application. It is a multistage build that uses a node image to build the react components, then switches to a smaller, secure image for the actual running of the frontend code.

### 3.2 Custodian Backend

This dockerfile installs openJDK 19, nodeJS and the postgresql-client application binaries. It currently starts the application on port 5000, but that can be changed.

### 3.3 Custodian Database

This dockerfile uses the postgis image, and copies an initialisation file 'a-custodian.sql' to the entrypoint directory: /docker-entrypoint-initdb.d.

### 3.4 Custodian Queue

This dockerfile uses the rabbitmq image, and copies a configuration folder for the 'Audit' queue into the container before starting the service.

## 4. YAML files

Below is an explanation for each of the kubernetes YAML files.

### 4.1 Custodian

- custodian-db-persistent-volume-claim.yaml:
    The volume claim for the postgres database container used for the custodian backend.

- custodian-db-persistent-volume.yaml:
    The volume for the postgres database container used for the custodian backend.
    Take care to change the last line, 'path' to a path that exists on the server E.G "/home/$USER/custodian-postgres"

- custodian-deployment.yaml:
    The main pod configuration is in this file. The database, frontend, backend and queue are all configured and deployed from here. The storage volume for the database is also refrenced at the end of the file.

    If a custom image repository is set up, the appropriate url must be used to pull the image. hoever, the current configuration will work with a local image repository.

- custodian-ingress.yaml:
    The ingress rules for the custodian pod are here. This section is not yet complete and requires additional work to function correctly. The configuration is based off of traefik rules, so if a different ingress controller is used in the future, this file will have to be rewritten.

- custodian-services.yaml:
    This file details the services for each container within the pod. Here is where any ports can be modified to suit the needs of the future environment configuration.


### 4.1 Keycloak

The keycloak directory contains 3 yaml files:

- keycloak-ingress.yaml: 
    The value of 'keycloak.killpeck.com' will need to be changed to an appropriate url within your network.

- keycloak-service.yaml:
    This is the service for the keycloak application. 'keycloak.killpeck.com' will need to be replaced here as well.

- keycloak.yaml:
    This contains the config for deploying the 'Keycloak' namespace, as well as the keycloak pod.

## 5. Final considerations and known issues

### Script failing the first time around
The script will fail because of the shell not loading the new user created into the current session. All it needs is new shell instance.

Solution: rerun script