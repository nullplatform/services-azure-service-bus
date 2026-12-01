# The namespace is a prerequisite: this module only reads it. Each service instance owns
# one queue, or one topic and its subscriptions, inside it.
data "azurerm_servicebus_namespace" "this" {
  name                = var.namespace_name
  resource_group_name = var.resource_group_name
}

resource "azurerm_servicebus_queue" "this" {
  count = var.entity_type == "queue" ? 1 : 0

  name                                 = var.entity_name
  namespace_id                         = data.azurerm_servicebus_namespace.this.id
  max_delivery_count                   = var.max_delivery_count
  default_message_ttl                  = var.message_ttl
  dead_lettering_on_message_expiration = true
}

resource "azurerm_servicebus_topic" "this" {
  count = var.entity_type == "topic" ? 1 : 0

  name                = var.entity_name
  namespace_id        = data.azurerm_servicebus_namespace.this.id
  default_message_ttl = var.message_ttl
}

resource "azurerm_servicebus_subscription" "this" {
  for_each = var.entity_type == "topic" ? toset(var.subscriptions) : toset([])

  name                                 = each.value
  topic_id                             = azurerm_servicebus_topic.this[0].id
  max_delivery_count                   = var.max_delivery_count
  default_message_ttl                  = var.message_ttl
  dead_lettering_on_message_expiration = true
}
