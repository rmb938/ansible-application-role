# {{ ansible_managed }}

vault {
  # The address is set via BAO_ADDR in /etc/openbao-proxy/openbao-proxy.env so it can be overwritten
  retry {
    # Setting to a large number, the proxy doesn't have unlimited retries.
    num_retries = 2147483647
  }
}

auto_auth {
  method "cert" {
    mount_path = "auth/step-cert"
    config {
      client_cert = "/opt/openbao/tls/openbao-proxy.crt"
      client_key = "/opt/openbao/tls/openbao-proxy.key"
      reload = true
    }
  }
}

api_proxy {
  use_auto_auth_token = "force"
}

listener "tcp" {
  // TODO: see if we can switch this to a unix socket under /run
  address = "127.0.0.1:8100"
  tls_disable = true # no tls locally, probably not great but no easy way around it
}
