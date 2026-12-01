{
  "name": "Azure Service Bus",
  "slug": "azure-service-bus",
  "type": "dependency",
  "unique": false,
  "assignable_to": "any",
  "use_default_actions": true,
  "available_actions": [],
  "available_links": ["connect"],
  "selectors": {
    "category": "Messaging",
    "imported": false,
    "provider": "Azure",
    "sub_category": "Message Queue"
  },
  "attributes": {
    "schema": {
      "type": "object",
      "$schema": "http://json-schema.org/draft-07/schema#",
      "required": ["entity_type"],
      "properties": {
        "entity_type": {
          "type": "string",
          "title": "Entity type",
          "description": "A queue (one consumer per message) or a topic (each subscription gets its own copy)",
          "enum": ["queue", "topic"],
          "default": "queue",
          "editableOn": ["create"],
          "visibleOn": ["create", "read"],
          "order": 1
        },
        "entity_name": {
          "type": "string",
          "title": "Name",
          "description": "Name of the queue or topic. Leave empty to derive it from the service name. Letters, digits, '.', '-' and '_', starting and ending with a letter or digit",
          "pattern": "^$|^[A-Za-z0-9]([A-Za-z0-9._-]{0,258}[A-Za-z0-9])?$",
          "maxLength": 260,
          "editableOn": ["create"],
          "visibleOn": ["create", "read"],
          "order": 2
        },
        "subscriptions": {
          "type": "array",
          "title": "Subscriptions",
          "description": "Topics only: the subscriptions to create, one per consuming application or purpose. Up to 50 characters each",
          "items": {
            "type": "string",
            "pattern": "^[A-Za-z0-9]([A-Za-z0-9._-]{0,48}[A-Za-z0-9])?$",
            "maxLength": 50
          },
          "uniqueItems": true,
          "default": [],
          "editableOn": ["create", "update"],
          "visibleOn": ["create", "update", "read"],
          "order": 3
        },
        "max_delivery_count": {
          "type": "integer",
          "title": "Max delivery count",
          "description": "Deliveries before a message goes to the dead-letter queue (queue, or each subscription of a topic)",
          "minimum": 1,
          "maximum": 2000,
          "default": 10,
          "editableOn": ["create", "update"],
          "visibleOn": ["create", "update", "read"],
          "order": 4
        },
        "message_ttl": {
          "type": "string",
          "title": "Message time to live",
          "description": "Optional ISO 8601 duration after which an unconsumed message expires, e.g. P14D or PT1H. Empty keeps the Azure default",
          "pattern": "^$|^P(?=\\d|T\\d)(\\d+Y)?(\\d+M)?(\\d+W)?(\\d+D)?(T(\\d+H)?(\\d+M)?(\\d+S)?)?$",
          "editableOn": ["create", "update"],
          "visibleOn": ["create", "update", "read"],
          "order": 5
        },
        "namespace_name": {
          "type": "string",
          "title": "Service Bus namespace",
          "description": "The namespace that holds the entity",
          "visibleOn": ["read"],
          "editableOn": [],
          "order": 6
        },
        "endpoint": {
          "type": "string",
          "title": "Endpoint",
          "description": "Namespace endpoint (sb://<namespace>.servicebus.windows.net/)",
          "visibleOn": ["read"],
          "editableOn": [],
          "order": 7
        }
      }
    },
    "values": {}
  }
}
