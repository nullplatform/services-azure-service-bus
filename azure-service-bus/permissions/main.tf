# One shared access policy per link, on the entity (not on the namespace), so a
# link only reaches the queue or topic of its service and can be revoked alone.
locals {
  namespace_id = "/subscriptions/${var.subscription_id}/resourceGroups/${var.resource_group_name}/providers/Microsoft.ServiceBus/namespaces/${var.namespace_name}"
}

resource "azurerm_servicebus_queue_authorization_rule" "this" {
  count = var.entity_type == "queue" ? 1 : 0

  name     = var.policy_name
  queue_id = "${local.namespace_id}/queues/${var.entity_name}"
  send     = var.send
  listen   = var.listen
  manage   = var.manage
}

resource "azurerm_servicebus_topic_authorization_rule" "this" {
  count = var.entity_type == "topic" ? 1 : 0

  name     = var.policy_name
  topic_id = "${local.namespace_id}/topics/${var.entity_name}"
  send     = var.send
  listen   = var.listen
  manage   = var.manage
}
