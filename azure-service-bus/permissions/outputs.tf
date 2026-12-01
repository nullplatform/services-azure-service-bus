output "connection_string" {
  description = "Primary connection string of the link's policy"
  value = (var.entity_type == "queue"
    ? azurerm_servicebus_queue_authorization_rule.this[0].primary_connection_string
  : azurerm_servicebus_topic_authorization_rule.this[0].primary_connection_string)
  sensitive = true
}
