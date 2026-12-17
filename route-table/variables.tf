variable "name" {
  description = "Name of the route table."
  type        = string
}

variable "location" {
  description = "Azure region for the route table."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the existing resource group."
  type        = string
}

variable "bgp_route_propagation_enabled" {
  description = "Whether BGP routes are propagated to this route table."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags to apply to the route table."
  type        = map(string)
  default     = {}
}
