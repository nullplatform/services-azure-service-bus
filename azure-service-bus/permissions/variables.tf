variable "subscription_id" {
  description = "Azure subscription of the Service Bus namespace"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group of the Service Bus namespace"
  type        = string
}

variable "namespace_name" {
  description = "Service Bus namespace of the entity"
  type        = string
}

variable "entity_type" {
  description = "queue or topic"
  type        = string

  validation {
    condition     = contains(["queue", "topic"], var.entity_type)
    error_message = "entity_type must be queue or topic."
  }
}

variable "entity_name" {
  description = "Name of the queue or topic"
  type        = string
}

variable "policy_name" {
  description = "Name of the shared access policy: one per link, derived from the link id"
  type        = string
}

variable "send" {
  description = "Grant Send"
  type        = bool
  default     = true
}

variable "listen" {
  description = "Grant Listen"
  type        = bool
  default     = true
}

variable "manage" {
  description = "Grant Manage (Azure requires Send and Listen with it)"
  type        = bool
  default     = false

  validation {
    condition     = !var.manage || (var.send && var.listen)
    error_message = "manage requires send and listen."
  }
}
