output "role_definition_id" {
  description = "Resource id of the custom role on the namespace."
  value       = azurerm_role_definition.service_bus.role_definition_resource_id
}

output "role_name" {
  description = "Name of the custom role."
  value       = azurerm_role_definition.service_bus.name
}

output "role_assignment_ids" {
  description = "Ids of the role assignments made to the worker's identity: the namespace one, and the tfstate container one when tfstate_container_id is set."
  value = compact([
    azurerm_role_assignment.service_bus.id,
    try(azurerm_role_assignment.tfstate[0].id, ""),
  ])
}
