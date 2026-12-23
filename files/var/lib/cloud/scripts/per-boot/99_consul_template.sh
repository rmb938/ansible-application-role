#!/bin/bash

set -exuo pipefail

set -a
source /etc/cloud-environment
set +a

# No CONSUL_ROLE = not a Consul member (e.g. a Packer build clone): nothing to start,
# and not an error, or cloud-init reports one and the image build fails. The
# consul-template-consul unit has ConditionEnvironment=CONSUL_ROLE for the same reason.
if [[ ! -v CONSUL_ROLE ]]; then
  echo "CONSUL_ROLE is not set, not starting consul-template services"
  exit 0
fi

if [[ ! -f "/run/custom-per-boot-success" ]]; then
  echo "Custom Per Boot scripts where not successful, not starting consul-template services"
  exit 1
fi

for service_file in /etc/systemd/system/consul-template-*.service; do
  # Extract the service name from the file path
  service_name=$(basename "$service_file" | sed 's/\.service$//')

  # Queue the start without waiting for it: the unit may wait on Vault/Consul
  # for a long time, and its Restart=always keeps retrying until they are up.
  # A blocking start would hold up cloud-final, and with set -e one failed
  # unit would stop the later ones from being started at all.
  if sudo systemctl start --no-block "$service_name"; then
    echo "Queued start of service: $service_name"
  else
    echo "Failed to queue start of service: $service_name"
  fi
done
