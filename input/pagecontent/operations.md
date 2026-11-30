This page lists the FHIR operations that AU eRequesting defines. Each operation has an OperationDefinition with its parameters, rules and examples.

### Operations

|Operation|Resource|Purpose|Called by|Result value set|
|---|---|---|---|---|
|[$transfer](OperationDefinition-au-erequesting-transfer.html)|Task|Moves the whole fulfilment of an order to a new filler. The server creates a new fulfilment Task set and cancels the prior one.|[Filler](ActorDefinition-au-erequesting-actor-filler.html)|[AU eRequesting Transfer Result](ValueSet-au-erequesting-transfer-result.html)|
|[$patient-view](OperationDefinition-au-erequesting-patient-view.html)|Task|Returns one order, found by its group identifier (barcode), with its fulfilment history.|[Patient](ActorDefinition-au-erequesting-actor-patient.html)|[AU eRequesting Patient View Result](ValueSet-au-erequesting-patient-view-result.html)|
|[$patient-view-all](OperationDefinition-au-erequesting-patient-view-all.html)|Task|Optional. Returns all orders of a patient, found by the IHI that the caller supplies, with the fulfilment history of each order.|[Patient](ActorDefinition-au-erequesting-actor-patient.html)|[AU eRequesting Patient View All Result](ValueSet-au-erequesting-patient-view-all-result.html)|
|[$filler-view](OperationDefinition-au-erequesting-filler-view.html)|ServiceRequest|Returns the request resources of one order, found by its group identifier, so that a filler can decide whether to take the order. It returns no Tasks.|[Filler](ActorDefinition-au-erequesting-actor-filler.html)|[AU eRequesting Filler View Result](ValueSet-au-erequesting-filler-view-result.html)|
{:.grid}

All four operations are type-level operations, for example `POST [base]/Task/$transfer` and `POST [base]/ServiceRequest/$filler-view`. `$patient-view`, `$patient-view-all` and `$filler-view` are working names.

### Capabilities

|Operation|[Server](CapabilityStatement-au-erequesting-server.html)|[Filler](CapabilityStatement-au-erequesting-filler.html)|[Patient](CapabilityStatement-au-erequesting-patient.html)|
|---|---|---|---|
|$transfer|SHALL|SHOULD|—|
|$patient-view|SHALL|—|SHOULD|
|$patient-view-all|MAY|—|MAY|
|$filler-view|SHALL|SHOULD|—|
{:.grid}

`$patient-view-all` is optional: a server **MAY** support it. A patient-facing client uses `$patient-view` when the server does not support `$patient-view-all`.

The Placer actor does not use these operations. The server **SHALL NOT** allow a filler system to call `$patient-view` or `$patient-view-all`.

### Rules for all operations

- Each operation returns a `result` parameter of type Coding. The codes come from one code system, [AU eRequesting Request Operation Result](CodeSystem-au-erequesting-request-operation-result.html). Each operation binds `result` to its own value set (see the table above).
- Authentication and authorisation failures are HTTP `401 Unauthorized` or `403 Forbidden`, not result codes.
- `$patient-view`, `$patient-view-all` and `$filler-view` do not change any resource (`affectsState` = `false`).
- The Task codes and tags that `$transfer` sets are described in [Task codes for transferred and declined requests](workflow.html#task-codes-for-transferred-and-declined-requests).
