This operation transfers fulfilment of a diagnostic request from its current filler (or from no filler at all, in the unassigned token-driven flow) to a new service-provider organisation. The placer's original ServiceRequests are preserved. The operation creates a new fulfilment Task set assigned to the transferring organisation, and cancels the previous fulfilment Task set.

`$transfer` moves the **whole** fulfilment. Only one fulfilment is active for a request at any time: after a transfer, the new group Task is the current fulfilment and the previous group Task is cancelled. Moving part of a request to a different filler (partial fulfilment) is not supported by this operation. See [Future: partial fulfilment](#future-partial-fulfilment).

Transfer applies symmetrically to pathology and imaging. Internal hand-offs that occur entirely within a single organisation remain optional and out of scope for the IG.

### Current fulfilment

The **current fulfilment** of a request is the newest group Task (conforming to [AU eRequesting Task Group](StructureDefinition-au-erequesting-task-group.html)) for the requisition, together with the Task Diagnostic Requests and Task Communication Requests that are `partOf` it. The newest group Task is the one with the latest `Task.authoredOn`.

A request has several group Tasks over time if it is transferred more than once. Each `$transfer` creates a new group Task with `Task.authoredOn` = the time of the transfer, so only the newest group Task is current. The server **SHALL** set `Task.authoredOn` of the new group Task later than `Task.authoredOn` of every earlier group Task of the order, so that the rule also holds when an earlier value is later than the time of the transfer. The status and businessStatus of a group Task do not decide whether it is current. For example, when the placer cancels the request after a transfer, the newest group Task is `cancelled` with `Task.businessStatus` = `request-cancelled-placer`, and later `cancel-handled`, but it is still the current fulfilment.

### Transfer eligibility

A request is eligible for transfer when every Task Diagnostic Request in its current fulfilment, other than those for a ServiceRequest with status `revoked`, has one of these statuses:

- `requested` — no filler has claimed the request yet. This includes the unassigned token-driven flow, where no filler holds the request.
- `received` or `accepted` — claimed, but the filler has not yet started work.
- `rejected` — the filler declined the request before accepting it. This does not apply when `Task.businessStatus` is `request-data-issue`: the placer must correct the request first, and the result is `request-data-issue`.
- `failed` — the filler started work but could not complete it.

If any Task Diagnostic Request has entered `in-progress`, `on-hold`, or `completed`, nothing is transferred. Work has started on the request and it stays with its current filler.

A ServiceRequest with status `revoked` was cancelled by the placer. It is left out of the new fulfilment, and the operation does not change that ServiceRequest or its Tasks. If every ServiceRequest in the requisition is `revoked`, the result is `request-cancelled-placer`.

This rule is the same for pathology and imaging.

### Workflow effect

When the result is `ok`, the server **SHALL** make the following changes transactionally (all or none): if any change fails, the server **SHALL** make none of them. This does not require a FHIR transaction Bundle. The IG does not specify how the server makes the changes. The server **SHALL** process concurrent `$transfer` calls for the same requisition one at a time, so a later call sees the result of an earlier one (for example `already-fulfiller` or `fulfilment-active-elsewhere`).

- A new fulfilment Task set is created for the transferring organisation. The server builds it from the placer's order, not from the previous fulfilment Task set:
  - one group Task, conforming to [AU eRequesting Task Group](StructureDefinition-au-erequesting-task-group.html);
  - one Task Diagnostic Request, conforming to [AU eRequesting Task Diagnostic Request](StructureDefinition-au-erequesting-task-diagnosticrequest.html), for each ServiceRequest in the order that is not `revoked`;
  - one Task Communication Request, conforming to [AU eRequesting Task Communication Request](StructureDefinition-au-erequesting-task-communicationrequest.html), for each CommunicationRequest in the order.
- The server populates each Task from the placer's resources, for example `Task.groupIdentifier` (the requisition), `Task.for`, `Task.requester` and `Task.focus`. No state that a previous filler recorded goes into the new set, for example `Task.statusReason`, `Task.output` or a previous `Task.businessStatus`. Each Task in the new set has:
  - `Task.status` = `requested`
  - `Task.owner` = the `organization` parameter
  - `Task.businessStatus` = `transferred-request` (defined in the [AU eRequesting Transfer Task Codes](CodeSystem-au-erequesting-transfer-task-codes.html) code system)
  - `Task.meta.tag` includes `request-transferred`, so the lineage of the transferred request can be queried across versions
  - `Task.authoredOn` = the time of the transfer, and for the group Task later than that of every earlier group Task of the order (see [Current fulfilment](#current-fulfilment))
  - for a Task Diagnostic Request or Task Communication Request, `Task.partOf` = the new group Task.
- The previous fulfilment Task set is cancelled:
  - The group Task is always set to `Task.status` = `cancelled` with `Task.businessStatus` = `request-transferred`, whatever its status, including `rejected` or `failed`. So the previous group Task is never current after a transfer. This is the only case in which a group Task leaves `rejected` or `failed`: the group Task coordinates the fulfilment, and its cancellation shows that a new fulfilment replaced it.
  - Each Task Diagnostic Request and Task Communication Request with status `requested`, `received` or `accepted` is set to `Task.status` = `cancelled` with `Task.businessStatus` = `request-transferred`.
  - For this use, `request-transferred` replaces `request-claimed` from the [AU eRequesting Task Business Status](ValueSet-au-erequesting-task-businessstatus.html) value set.
  - A Task Diagnostic Request or Task Communication Request with status `rejected` or `failed` keeps its status, because these are terminal states.
  - Every Task in the previous set gets `Task.meta.tag` `request-transferred`, so the same lineage applies to the prior tasks.
- The placer's ServiceRequests do not change.

The previous filler is expected to set `Task.businessStatus` = `cancel-handled` on each cancelled Task once it has acknowledged the cancellation, and to exclude already-handled cancelled tasks from subsequent searches. In the unassigned flow the previous fulfilment has no owner, and no acknowledgement is expected.

The operation returns a `result` Coding describing the outcome and, where applicable, a reference to the group Task. Because the response includes the new group Task, the transferring organisation does not need to discover it by search or subscription.

### Parameters

| Direction | Name | Type | Card. | Description |
|-----------|------|------|-------|-------------|
| in | requisition | Identifier | 1..1 | The group identifier for the request, typically the barcode. |
| in | organization | Reference([AU eRequesting Organization](StructureDefinition-au-erequesting-organization.html)) | 1..1 | The organisation that will assume fulfilment of the request. |
| out | groupTask | Reference([AU eRequesting Task Group](StructureDefinition-au-erequesting-task-group.html)) | 0..1 | For `ok`, the new group Task. For `already-fulfiller`, the existing group Task of the provided organisation. Absent for all other result codes. |
| out | result | Coding | 1..1 | Outcome of the transfer attempt, bound to the [Transfer Result](ValueSet-au-erequesting-transfer-result.html) value set. The codes come from the [AU eRequesting Request Operation Result](CodeSystem-au-erequesting-request-operation-result.html) code system, which `$patient-view`, `$patient-view-all` and `$filler-view` also use. |
{: .table-bordered}

### Result codes

| Code | Display | Description |
|------|---------|-------------|
| ok | OK | Transfer successful. The whole fulfilment was moved to the transferring organisation and a new fulfilment Task set was created. |
| already-fulfiller | Fulfilment is already assigned to the provided organisation | The provided organisation already holds the current fulfilment, whether or not it has started work. Nothing changes. The existing group Task is returned. |
| fulfilment-active-elsewhere | Fulfilment is in-progress with another organisation | Another organisation holds the current fulfilment and at least one Task Diagnostic Request in it has `Task.status` `in-progress` or `on-hold`. Nothing changes. |
| fulfilment-completed | Fulfilment already completed | At least one Task Diagnostic Request in the current fulfilment has `Task.status` `completed`, and none is `in-progress` or `on-hold`. Nothing changes. |
| request-cancelled-placer | Request cancelled by the placer | The placer cancelled the request: every ServiceRequest in the requisition has status `revoked`. No group Task is returned, and the request and its Tasks do not change. Aligns with the AU eRequesting Task business status of the same name. |
| request-data-issue | Request data issue | The placer must correct the request before it can be transferred: a Task Diagnostic Request in the current fulfilment is `rejected` with `Task.businessStatus` `request-data-issue`, or is `cancelled` while its ServiceRequest is not revoked. Nothing changes. |
| requisition-not-found | Requisition not found | No request matching the supplied identifier was found. |
| organisation-not-found | Organisation not found | The referenced Organization could not be resolved. |
{: .table-bordered}

These eight codes each lead the caller to a different action. Six come from the Magentus eOrders `$claim` operation, in national wording. `fulfilment-completed` and `request-data-issue` are new. A server that refuses the client system returns `403 Forbidden` (see [Authorisation](#authorisation)).

#### Result code resolution order

When more than one condition could apply to a single call, the server **SHALL** evaluate the result code in the following order and return the first that matches. This makes the operation deterministic and lets callers branch on a single code rather than reasoning about combinations.

1. **Client authentication** — if the server authenticates client systems, return `401 Unauthorized` or `403 Forbidden` (HTTP, not a transfer-result code) before evaluating anything below.
2. `requisition-not-found` — the supplied `requisition` identifier matches no request on the server.
3. `organisation-not-found` — the referenced `organization` cannot be resolved.
4. `request-cancelled-placer` — every ServiceRequest in the requisition has status `revoked`.
5. `request-data-issue` — a Task Diagnostic Request in the current fulfilment (for a ServiceRequest that is not revoked) is `rejected` with `Task.businessStatus` `request-data-issue`, or is `cancelled`.
6. `already-fulfiller` — the provided organisation (the `organization` parameter) holds the current fulfilment, and either at least one Task Diagnostic Request in it is `in-progress` or `on-hold`, or every Task Diagnostic Request in it (other than those for a revoked ServiceRequest) is `requested`, `received` or `accepted`. The existing assignment is unchanged.
7. `fulfilment-active-elsewhere` — an organisation other than the provided organisation holds the current fulfilment, and at least one Task Diagnostic Request in it is `in-progress` or `on-hold`.
8. `fulfilment-completed` — at least one Task Diagnostic Request in the current fulfilment is `completed`.
9. `ok` — every Task Diagnostic Request in the current fulfilment (other than those for a revoked ServiceRequest) is `requested`, `received`, `accepted`, `rejected` or `failed`. The whole fulfilment is moved.

Step 8 comes after steps 6 and 7, so an active fulfilment is always reported as active. A current fulfilment whose Task Diagnostic Requests are all `rejected` (for a reason other than `request-data-issue`) or `failed` reaches step 9 and is transferred.

#### Filler-decline semantics

When a filler cannot perform a request due to a capability gap:

- before it accepts the request, the filler sets the relevant Task to `rejected`;
- after it has started work, the filler sets the relevant Task to `failed`;
- `Task.businessStatus` is set to `service-not-available` (in the [AU eRequesting Transfer Task Codes](CodeSystem-au-erequesting-transfer-task-codes.html) code system).

A filler does not set a Task to `cancelled`. Only the placer (when it cancels the request) or the server (when a transfer replaces the fulfilment) sets `cancelled`.

`service-not-available` is the trigger that allows the patient to present the request to an alternative filler and invoke `$transfer`. Both `rejected` and `failed` are eligible for transfer, so the whole request moves to the new filler. `request-data-issue` (placer-side data correction needed) is **not** the right signal here — that code stops the patient from re-presenting the same request elsewhere. `service-not-available` applies to both pathology and imaging fillers.

### Authorisation

Possession of the group identifier (the `requisition`) authorises a call to this operation. The group identifier is printed on the request form or token that the patient has. The patient gives it to the filler of their choice, so a caller that presents it acts with the patient's consent. The server **SHALL NOT** require that the caller already has a relationship with the order, or that the caller is the organisation in the `organization` parameter.

The server **MAY** authenticate the client system, and **MAY** refuse a client system that it does not accept for this operation. It then returns `401 Unauthorized` or `403 Forbidden`. This IG does not choose an authentication scheme. SMART App Launch is one example.

### Example response shape

```json
{
  "resourceType": "Parameters",
  "parameter": [
    {
      "name": "groupTask",
      "valueReference": { "reference": "Task/<id-of-new-group-task>" }
    },
    {
      "name": "result",
      "valueCoding": {
        "system": "http://hl7.org.au/fhir/ereq/CodeSystem/au-erequesting-request-operation-result",
        "code": "ok",
        "display": "OK"
      }
    }
  ]
}
```

### Future: partial fulfilment

A later version may allow part of a request to move to a different filler, for example when a filler declines one test for a capability gap, or when a specialised laboratory performs some tests. Partial fulfilment must account for:

- **The request list.** An additional input parameter names the requests to move. A candidate is `requestIdentifier` (Identifier 0..*), matched against `ServiceRequest.identifier:placer`. CommunicationRequest components carry only the group identifier, so they have no per-component identifier.
- **Co-existing fulfilments for one order.** Several fulfilments can be active for one request at the same time. The placer, `$patient-view` and `$patient-view-all` need a rule for which group Task is current, and the placer must be able to follow several fillers.
- **The group identifier.** The group identifier (PGN) identifies the request, and today it is shared by the request's one active fulfilment. With co-existing fulfilments, the role and uniqueness of the group identifier must be decided, together with how each fulfilment is identified.
- **Per-request result codes.** Candidates are `partial-transfer`, `nothing-to-transfer`, `placer-identifier-not-found` and a code for a named request that is not eligible.
- **Filler decline for part of a request.** How a filler declines some tests (with `service-not-available`) and passes only those tests to another filler.
- **Domain differences.** Whether pathology and imaging need different transfer rules. No such difference is known today.
