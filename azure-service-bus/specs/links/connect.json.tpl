{
  "name": "Connect",
  "slug": "connect",
  "unique": true,
  "assignable_to": "any",
  "use_default_actions": true,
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
      "required": [],
      "properties": {
        "permissions": {
          "type": "object",
          "title": "Permissions",
          "description": "Rights of this application's shared access policy on the queue or topic. Manage requires Send and Listen",
          "properties": {
            "send": {
              "type": "boolean",
              "title": "Send",
              "description": "Send messages",
              "default": true
            },
            "listen": {
              "type": "boolean",
              "title": "Listen",
              "description": "Receive messages (from the queue, or from the topic's subscriptions)",
              "default": true
            },
            "manage": {
              "type": "boolean",
              "title": "Manage",
              "description": "Manage the entity (rarely needed)",
              "default": false
            }
          },
          "editableOn": ["create"],
          "visibleOn": ["create", "read"],
          "order": 1
        },
        "servicebus_connection_string": {
          "type": "string",
          "title": "Connection string",
          "description": "Connection string of this link's shared access policy, exported as the secret <SERVICE_SLUG>_SERVICEBUS_CONNECTION_STRING",
          "export": {"type": "environment_variable", "secret": true},
          "secret": true,
          "visibleOn": [],
          "editableOn": [],
          "order": 2
        },
        "servicebus_namespace": {
          "type": "string",
          "title": "Namespace",
          "description": "Fully qualified namespace (<namespace>.servicebus.windows.net), exported as <SERVICE_SLUG>_SERVICEBUS_NAMESPACE",
          "export": true,
          "visibleOn": ["read"],
          "editableOn": [],
          "order": 3
        },
        "servicebus_entity_name": {
          "type": "string",
          "title": "Queue or topic",
          "description": "Name of the queue or topic, exported as <SERVICE_SLUG>_SERVICEBUS_ENTITY_NAME",
          "export": true,
          "visibleOn": ["read"],
          "editableOn": [],
          "order": 4
        },
        "servicebus_subscriptions": {
          "type": "string",
          "title": "Subscriptions",
          "description": "Topics only: the topic's subscriptions, comma-separated, exported as <SERVICE_SLUG>_SERVICEBUS_SUBSCRIPTIONS",
          "export": true,
          "visibleOn": ["read"],
          "editableOn": [],
          "order": 5
        },
        "policy_name": {
          "type": "string",
          "title": "Shared access policy",
          "description": "Name of the policy this link created on the entity",
          "visibleOn": ["read"],
          "editableOn": [],
          "order": 6
        }
      }
    },
    "values": {}
  }
}
