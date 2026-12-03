variable "subscription_id" {
  description = "Azure subscription of the Service Bus namespace"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group of the Service Bus namespace"
  type        = string
}

variable "namespace_name" {
  description = "Existing Service Bus namespace the entity is created in"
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

variable "subscriptions" {
  description = "Subscriptions of a topic (ignored for a queue)"
  type        = list(string)
  default     = []
}

variable "max_delivery_count" {
  description = "Deliveries before a message is dead-lettered (queue, or each subscription)"
  type        = number
  default     = 10
}

variable "message_ttl" {
  description = "ISO 8601 message time to live; null keeps the Azure default"
  type        = string
  default     = null
}
