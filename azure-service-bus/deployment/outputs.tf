output "entity_id" {
  description = "Azure resource id of the queue or topic"
  value       = var.entity_type == "queue" ? azurerm_servicebus_queue.this[0].id : azurerm_servicebus_topic.this[0].id
}

output "endpoint" {
  description = "Namespace endpoint (sb://<namespace>.servicebus.windows.net/)"
  value       = data.azurerm_servicebus_namespace.this.endpoint
}

output "subscriptions" {
  description = "Subscriptions created on the topic"
  value       = sort(keys(azurerm_servicebus_subscription.this))
}
