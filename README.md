# tf-modules

Use the [virtual-network module](./virtual-network) as the VNet stack entry point. It automatically calls the separate subnet, NSG, route, public IP, NAT Gateway, and association modules according to the options you configure. See its [usage guide](./virtual-network/README.md).

Use the [virtual-machine module](./virtual-machine) to create a Linux or Windows VM with a NIC and optional public IP. Connect it to a subnet from the VNet stack, and use Terraform `for_each` to provision multiple VM configurations. See the [VM usage guide](./virtual-machine/README.md).