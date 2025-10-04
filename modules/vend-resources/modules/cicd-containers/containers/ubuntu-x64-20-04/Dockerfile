 # checkov:skip=CKV_DOCKER_2: At present this container image is an MS sample
 # checkov:skip=CKV_DOCKER_3: At present this container image is an MS sample
 
FROM ubuntu:20.04
RUN DEBIAN_FRONTEND=noninteractive apt-get update
RUN DEBIAN_FRONTEND=noninteractive apt-get upgrade -y

RUN DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends \
    apt-transport-https \
    apt-utils \
    ca-certificates \
    curl \
    wget \
    unzip \
    git \
    iputils-ping \
    jq \
    lsb-release \
    software-properties-common

# Download the Microsoft repository keys
RUN wget -q https://packages.microsoft.com/config/ubuntu/$(lsb_release -rs)/packages-microsoft-prod.deb
# Register the Microsoft repository keys
RUN dpkg -i packages-microsoft-prod.deb
# Delete the Microsoft repository keys file
RUN rm packages-microsoft-prod.deb
# Update the list of packages after we added packages.microsoft.com
RUN apt-get update
# Install PowerShell
RUN apt-get install -yq powershell
# Install Azure CLI
RUN curl -sL https://aka.ms/InstallAzureCLIDeb | bash

# Can be 'linux-x64', 'linux-arm64', 'linux-arm', 'rhel.6-x64'.
ENV TARGETARCH=linux-x64

WORKDIR /azp

COPY start.sh .
RUN chmod +x start.sh

ENTRYPOINT [ "./start.sh" ]