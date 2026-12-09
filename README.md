# services-azure-service-bus

Nullplatform **dependency service** that creates an **Azure Service Bus queue, or a topic with its
subscriptions**, inside an existing Service Bus namespace. Each application link gets its own shared
access policy on that queue or topic, and receives its connection string as a secret environment variable.
Variables are named `<SLUG>_SERVICEBUS_*`, where `<SLUG>` is the service's slug in upper case.

## What it does

| Capability | Notes |
| :---- | :---- |
| Entity | A **queue** or a **topic**, chosen at creation. A topic takes a list of **subscriptions**, editable after creation |
| Name | Given at creation, or derived as `<service slug>-<first 8 characters of the service id>`, so services sharing a namespace never collide. Fixed after creation |
| Settings | **Max delivery count** (default 10) before a message goes to the dead-letter queue, and an optional **message time to live** (ISO 8601, e.g. `P14D`). Both apply to the queue or to every subscription, and are editable. Expired messages are dead-lettered |
| Namespace | A prerequisite, set by the organization on the worker. The service never creates or deletes namespaces |
| Delete | Refused while applications are still linked; then deletes the queue or topic, **with its messages and subscriptions** |
| State | OpenTofu, in an Azure Storage container when configured (key `azure-service-bus/<service id>/...`), on the worker's disk otherwise. Update, delete and unlink re-import their resources when the local state was lost |

## Links

**Connect** (`unique`: one per application) creates a shared access policy named `np-link-<link id>` **on
the queue or topic** (not on the namespace), with the rights chosen when linking:

| Permission | Default | Grants |
| :---- | :---- | :---- |
| Send | on | sending messages |
| Listen | on | receiving: from the queue, or from any subscription of the topic |
| Manage | off | managing the entity. Azure requires Send and Listen with it |

The application receives these variables. nullplatform names each one `<service slug>_<attribute>` in
upper case, so a service `orders-events` delivers `ORDERS_EVENTS_SERVICEBUS_CONNECTION_STRING`, and two
Service Bus services linked to one application never collide:

| Variable | Value |
| :---- | :---- |
| `<SLUG>_SERVICEBUS_CONNECTION_STRING` | The policy's connection string, as a secret variable |
| `<SLUG>_SERVICEBUS_NAMESPACE` | `<namespace>.servicebus.windows.net` |
| `<SLUG>_SERVICEBUS_ENTITY_NAME` | The queue or topic name |
| `<SLUG>_SERVICEBUS_SUBSCRIPTIONS` | Topics: the subscriptions, comma-separated. Empty for a queue |

Unlinking deletes the policy, which revokes the connection string at once.

## Layout

```
azure-service-bus/
  entrypoint/   entrypoint (agent calls it), service and link (route an action to its workflow)
  workflows/    one YAML per action: create, update, delete, read, link, link-update, unlink
  scripts/      one script per action; lib/context (configuration, the service's entity) and lib/tofu
  deployment/   OpenTofu: the queue, or the topic and its subscriptions
  permissions/  OpenTofu: the shared access policy of a link
  specs/        service-spec.json.tpl, links/connect.json.tpl and requirements/azure (the worker's Azure role)
  publish/      publishes the service as the package np-azure-service-bus (release workflow only)
  values.yaml   static configuration, optional
Dockerfile      worker image: worker-bridge + OpenTofu + this service
mise.toml       run it on your machine as a package (`np package run`)
```

## Configuration

The worker's environment, set by the organization when installing (see below):

| Variable | Required | Purpose |
| :---- | :---- | :---- |
| `SERVICEBUS_NAMESPACE` | yes | The existing namespace the queues and topics are created in |
| `SERVICEBUS_RESOURCE_GROUP` | yes, or `RESOURCE_GROUP` | Its resource group |
| `ARM_CLIENT_ID`, `ARM_CLIENT_SECRET`, `ARM_TENANT_ID`, `ARM_SUBSCRIPTION_ID` | yes | The Azure identity. `AZURE_*` names, as a nullplatform Azure agent carries them, work too |
| `AZURE_TFSTATE_STORAGE_ACCOUNT`, `AZURE_TFSTATE_CONTAINER` | no, but set them beyond a trial | Where the OpenTofu state lives. Without them it stays on the worker's disk and is lost with the pod |
| `AZURE_TFSTATE_RESOURCE_GROUP` | no | Resource group of that storage account; defaults to the namespace's |

[`values.yaml`](./azure-service-bus/values.yaml) can pin the namespace and resource group; a value there wins
over the environment.

The SKU of the namespace limits what works: **Basic** has queues only (no topics), and Premium is
needed for messages over 256 KB.

## Install in your organization

The service is published as the package `np-azure-service-bus` (specification "Azure Service Bus"),
visible to every organization. How installing a package works, how to upgrade and when to fork instead
are in the [package installation guide](https://docs.nullplatform.com/docs/packages/install).

Installing it touches two layers:

| Layer | What | Module |
| :---- | :---- | :---- |
| infrastructure (Azure credentials) | The worker's role on the namespace and the tfstate container | [`azure-service-bus/specs/requirements/azure`](./azure-service-bus/specs/requirements/azure) |
| nullplatform (nullplatform API key) | The installation of the package and the agent channel | tofu-modules' `service_package_installation` |

Pick ONE release of this repository (the latest is on its
[releases page](https://github.com/nullplatform/services-azure-service-bus/releases)) and use its version in
every `ref` and `package_version` below: the role is the one the worker of that same release needs.

```hcl
# ── infrastructure layer ─────────────────────────────────────────────
# Run with an identity that can create roles and role assignments on the namespace
# (Owner or User Access Administrator there).
module "service_bus_requirements" {
  source = "git::https://github.com/nullplatform/services-azure-service-bus.git//azure-service-bus/specs/requirements/azure?ref=vX.Y.Z"

  principal_id            = "<object id of the worker's service principal>" # not its client id
  servicebus_namespace_id = "<the namespace's resource id>"
  tfstate_container_id    = "<the tfstate container's Resource Manager id>" # null without Azure state
}

# ── agent ────────────────────────────────────────────────────────────
# In tofu-modules' nullplatform/agent:
  worker_orchestrated_packages = ["np-azure-service-bus"]

  worker = {
    patches = [{
      target = { package = "np-azure-service-bus" }
      merge = {
        spec = {
          containers = [{
            name    = "worker"
            envFrom = [{ secretRef = { name = "<agent-secret>" } }] # the ARM_* credentials
            env = [
              { name = "SERVICEBUS_NAMESPACE",          value = "<namespace>" },
              { name = "SERVICEBUS_RESOURCE_GROUP",     value = "<its resource group>" },
              { name = "AZURE_TFSTATE_STORAGE_ACCOUNT", value = "<tfstate account>" },
              { name = "AZURE_TFSTATE_CONTAINER",       value = "<tfstate container>" },
            ]
          }]
        }
      }
    }]
  }

# ── nullplatform layer ───────────────────────────────────────────────
module "azure_service_bus" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/service_package_installation?ref=v9.16.0"

  nrn                  = var.nrn
  package_slug         = "np-azure-service-bus"
  package_version      = "X.Y.Z" # a release of this repository, without the v
  agent_tags_selectors = { cluster = "runtime" } # must match the agent's TAGS
}
```

The `envFrom` is required: the agent module injects the Azure environment only into the `containers`
package's worker, so any other package's worker starts with none of it.

Prerequisites: an agent whose `TAGS` match the channel's `tags_selectors`, with
`public.ecr.aws/nullplatform/*` in `worker.allowedRegistries`, and an existing Service Bus namespace.

### Azure permissions

The identity of the worker manages entities and policies (control plane), so the data-plane roles
(Azure Service Bus Data Owner/Sender/Receiver) do not help. The
[requirements module](./azure-service-bus/specs/requirements/azure) grants it, **on the namespace**, a custom
role with exactly these (granting **Contributor** there by hand works too):

- `Microsoft.ServiceBus/namespaces/read`
- `Microsoft.ServiceBus/namespaces/queues/*` and `Microsoft.ServiceBus/namespaces/topics/*`
  (entities, subscriptions and their authorization rules, including `.../authorizationRules/listKeys/action`
  to read the link's connection string)

And `Storage Blob Data Contributor` on the tfstate container, when used. Nothing at subscription level:
the provider does not register resource providers.

## Local testing

The steps only need Azure credentials, so the service runs on your machine against a test namespace:
export `ARM_*` (or `AZURE_*`), `SERVICEBUS_NAMESPACE` and `SERVICEBUS_RESOURCE_GROUP` in your shell and
use `np package run` (below), which forwards them to the worker. Each push to a pull request also
publishes `beta/agent-plugins/services/azure-service-bus:test-<branch>-<sha>` (see [Image tags](#image-tags))
to try the change on an agent behind a channel no production workload selects.

## Run locally as a package

`np package run` runs this service on your machine the way production does: a
local controlplane-agent that registers with the platform, spawns the worker
image built from this repo, and hands it every action routed to it. No cluster,
no publish. The two tasks in `mise.toml` are the whole contract with the CLI:

| Command | Runs | Does |
|---|---|---|
| `np package build --image` | `mise run build:image` | Builds `azure-service-bus-worker:dev` |
| `np package run` | `mise run run` | Builds the image, then starts the local agent |

Prerequisites: **Docker** with host networking (Linux as is; on Docker Desktop
enable *host networking*), **[mise](https://mise.jdx.dev)** (`mise trust` once
here), an **`NP_API_KEY`** for the agent to register with, and `np` from the
**alpha** channel, which carries `np package run`:

```bash
curl -fsSL https://cli.nullplatform.com/install.sh | VERSION=alpha sh   # ~/.local/bin/np
np package run --help                                                   # must list --no-forward-env
```

```bash
export NP_API_KEY=...
eval "$(aws configure export-credentials --format env)"   # cloud credentials as variables
np package run --log-level DEBUG                          # Ctrl+C to stop
```

The agent is tagged `package:azure-service-bus` and `local:<your user>`. It receives an
action only when the service's notification channel selects those tags, so
point a channel at `local:<your user>` to route work to your machine.

> **Tags decide who gets the work.** Never start a local agent with tags a
> production channel selects: it would receive production actions.

`np package run` forwards your shell's environment to the agent container,
minus what describes your machine (`PATH`, `HOME`, `DOCKER_*`, `KUBECONFIG`,
`AWS_PROFILE` and the other file-pointing AWS variables), and the `run` task
passes the same variables to the worker through an `NP_WORKER_RULES` entry.
Every secret in your shell crosses too, and is readable with `docker inspect`;
pass `--no-forward-env` to forward nothing.

| Variable | Default | Purpose |
|---|---|---|
| `NP_API_KEY` | required | The key the agent registers with (`--api-key` also sets it) |
| `NP_LOG_LEVEL` | `INFO` | Agent log level (`--log-level` also sets it) |
| `NP_PACKAGE_SLUG` | `azure-service-bus` | The slug in the `package:<slug>` tag, when published under another slug |
| `NP_LOCAL_USER` | `$USER` | The value of the `local:<user>` tag |
| `NP_AGENT_IMAGE` | `controlplane-agent:latest` | The agent image; needs worker rules (0.11.1+) |

The local run never changes what the platform runs. To ship the change, merge
it: the release publishes the image and registers the artifact.

## CI

| Workflow | When | What |
|---|---|---|
| branch-validation | PR | branch named `feat/…`, `fix/…`, `chore/…` |
| conventional-commit | PR | commit messages (release-please reads them) |
| shellcheck | PR | every bash script |
| trivy | PR | IaC misconfiguration and image scan, to the Security tab |
| beta | PR (opened, push, reopened) | publish-test-image-oci: pushes `beta/<image>:test-<branch>-<short sha>` and registers it as a nullplatform artifact |
| release | push to `main` | release-please → build and push `vX.Y.Z` and `latest` to ECR Public → nullplatform artifact → GitHub release |
| auto-merge-release | after release | merges the release PR |
| dependabot | daily / weekly | base image and shared workflow bumps |

## Image tags

| Image | Moved by | Use it to |
|---|---|---|
| `agent-plugins/services/<name>:vX.Y.Z` | its release, once | pin an exact version |
| `agent-plugins/services/<name>:latest` | each release | follow the last released version |
| `beta/agent-plugins/services/<name>:test-<branch>-<short sha>` | each push to a pull request of this repository | deploy a change to a test scope before merging it |

Beta images live in a separate repository that the beta role can write and the production role cannot, so a beta can never overwrite a released image. Pull requests from this repository can assume the beta role (fork and bot pull requests are skipped), and the tag carries the commit SHA, so two pull requests never overwrite each other by accident. Nothing deletes beta tags: they are ephemeral by convention. Each beta is also registered as its own nullplatform oci_image artifact (the `beta/` repository, under `NP_ARTIFACT_NRN`), separate from the release artifact, so it can be deployed to a test scope from the platform.

## Publishing

After adding the **Public ECR** service to the application, set in this repository:

| Name | Kind | Value |
|---|---|---|
| `AWS_ROLE_ARN_ECR_PUSH` | secret | the publisher role ARN the Public ECR service returns |
| `NP_ARTIFACT_NRN` | variable | the NRN of the organization that owns the artifacts |

`ARTIFACT_NP_API_KEY` comes from the organization. The release checks all three before building and fails with a clear error if one is missing. Beta images assume the role in the organization secret `AWS_BETA_ROLE_ARN` (no role is written in the workflow) and push to the image's `beta/` repository in ECR Public, which the dispatcher creates together with the production one. In this template repository neither workflow runs.
