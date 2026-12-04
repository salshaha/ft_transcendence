# The official Vault image runs as the non-root "vault" user, so the
# IPC_LOCK capability is not effective and the container's default
# memlock limit (8 MB) is too small for mlockall(). Disable mlock for
# this local containerized lab; use a platform with mlock support for
# production deployments.
disable_mlock = true
ui = true
api_addr = "http://vault:8200"
cluster_addr = "http://vault:8201"

storage "file" {
  path = "/vault/file"
}

listener "tcp" {
  address         = "0.0.0.0:8200"
  cluster_address = "0.0.0.0:8201"
  tls_disable     = 1
}
