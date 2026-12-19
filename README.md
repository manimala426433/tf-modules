# tf-modules

Use the [virtual-network/v1 module](./virtual-network/v1) as the VNet stack entry point. It automatically calls the separate subnet, NSG, route, public IP, NAT Gateway, and association modules according to the options you configure. See its [usage guide](./virtual-network/v1/README.md).

Use the [virtual-machine/v1 module](./virtual-machine/v1) to create a Linux or Windows VM with a NIC-level NSG and optional public IP. The VM module composes the reusable [virtual-machine-network-security-group/v1 module](./virtual-machine-network-security-group/v1) for its admin access rules and NIC association. Connect it to a subnet from the VNet stack, and use Terraform `for_each` to provision multiple VM configurations. See the [VM usage guide](./virtual-machine/v1/README.md).

Use the [private-endpoint/v1 module](./private-endpoint/v1) directly or configure optional `private_endpoints` on the [storage-account/v1](./storage-account/v1), [key-vault/v1](./key-vault/v1), and [app-service/v1](./app-service/v1) modules. Private Endpoints are created only when configured; see the module guide for supported target subresources and DNS zones.
