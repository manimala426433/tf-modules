# Virtual Machine Network Security Group

Creates an NSG for a VM network interface, allows the administration port from configured sources, denies that port from all other sources, and associates the NSG with the NIC. It composes the existing `network-security-group/v1` and `network-security-rule/v1` modules.

Linux VMs use SSH (TCP 22); Windows VMs use RDP (TCP 3389). `admin_source_address_prefixes` defaults to `["VirtualNetwork"]`. To connect from outside the VNet, provide a trusted client CIDR, such as your public IP with a `/32` mask. Avoid `*`. Any subnet-level NSG must also allow the traffic.

See [`variables.tf`](./variables.tf) for inputs and [`outputs.tf`](./outputs.tf) for outputs.
