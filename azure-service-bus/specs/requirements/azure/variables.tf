variable "principal_id" {
  description = "Object id of the identity the service's worker runs as: the service principal behind its ARM_CLIENT_ID (its object id, not the application id), or a managed identity's principal id."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-fA-F-]{36}$", var.principal_id))
    error_message = "principal_id must be an object id (a UUID)."
  }
}

variable "principal_type" {
  description = "Type of the principal: ServicePrincipal (also for managed identities), User or Group. Knowing it lets Azure assign a principal created moments before, without waiting for replication."
  type        = string
  default     = "ServicePrincipal"

  validation {
    condition     = contains(["ServicePrincipal", "User", "Group"], var.principal_type)
    error_message = "principal_type must be ServicePrincipal, User or Group."
  }
}

variable "servicebus_namespace_id" {
  description = "Resource id of the existing Service Bus namespace the service creates queues and topics in (the worker's SERVICEBUS_NAMESPACE): /subscriptions/<id>/resourceGroups/<rg>/providers/Microsoft.ServiceBus/namespaces/<name>."
  type        = string

  validation {
    condition     = can(regex("(?i)^/subscriptions/[0-9a-f-]{36}/resourceGroups/[^/]+/providers/Microsoft\\.ServiceBus/namespaces/[^/]+$", var.servicebus_namespace_id))
    error_message = "servicebus_namespace_id must be the namespace's resource id: /subscriptions/<id>/resourceGroups/<rg>/providers/Microsoft.ServiceBus/namespaces/<name>."
  }
}

variable "tfstate_container_id" {
  description = "Resource Manager id of the blob container holding the OpenTofu state (the worker's AZURE_TFSTATE_CONTAINER): /subscriptions/<id>/resourceGroups/<rg>/providers/Microsoft.Storage/storageAccounts/<account>/blobServices/default/containers/<name>. Null when the state stays on the worker (trials only)."
  type        = string
  default     = null

  validation {
    condition     = var.tfstate_container_id == null || can(regex("(?i)^/subscriptions/[0-9a-f-]{36}/resourceGroups/[^/]+/providers/Microsoft\\.Storage/storageAccounts/[^/]+/blobServices/default/containers/[^/]+$", var.tfstate_container_id))
    error_message = "tfstate_container_id must be null or the container's Resource Manager id (.../storageAccounts/<account>/blobServices/default/containers/<name>)."
  }
}

variable "role_name" {
  description = "Name of the custom role. Role names are unique in the tenant. Null uses nullplatform-service-bus-<namespace name>."
  type        = string
  default     = null
}
