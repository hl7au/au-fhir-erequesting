This operation transfers fulfilment of a diagnostic request from its current filler (or from no filler at all, in the unassigned token-driven flow) to a new service-provider organisation. The placer's original ServiceRequests are preserved. The operation creates a new fulfilment Task set assigned to the transferring organisation, and cancels the previous fulfilment Task set.

`$transfer` moves the **whole** fulfilment. Only one fulfilment is active for a request at any time: after a transfer, the new group Task is the current fulfilment and the previous group Task is cancelled. Moving part of a request to a different filler (partial fulfilment) is not supported by this operation. See [Future: partial fulfilment](#future-partial-fulfilment).

Transfer applies symmetrically to pathology and imaging. Internal hand-offs that occur entirely within a single organisation remain optional and out of scope for the IG.

### Current fulfilment

The **current fulfilment** of a request is the group Task (conforming to [AU eRequesting Task Group](StructureDefinition-au-erequesting-task-group.html)) for the requisition that has not been cancelled by a transfer, together with the Task Diagnostic Requests and Task Communication Requests that are `partOf` it. A request has several group Tasks over time if it is transferred more than once, but only one of them is current.

### Transfer eligibility

A request is eligible for transfer when every Task Diagnostic Request in its current fulfilment, other than those for a ServiceRequest with status `revoked`, has one of these statuses:

- `requested` — no filler has claimed the request yet. This includes the unassigned token-driven flow, where no filler holds the request.
- `received` or `accepted` — claimed, but the filler has not yet started work.
- `rejected` — the filler declined the request before starting work.
- `failed` — the filler started work but could not complete it.

If any Task Diagnostic Request has entered `in-progress`, `on-hold`, or `completed`, nothing is transferred. Work has started on the request and it stays with its current filler.

A ServiceRequest with status `revoked` was cancelled by the placer. It is left out of the new fulfilment, and the operation does not change that ServiceRequest or its Tasks. If every ServiceRequest in the requisition is `revoked`, the result is `request-cancelled-placer`.

This rule is the same for pathology and imaging.

### Workflow effect

When the result is `ok`, the server **SHALL** make all of the following changes as a single transaction. If any change fails, the server **SHALL** make none of them.

- A new fulfilment Task set is created for the transferring organisation:
  - one group Task conforming to [AU eRequesting Task Group](StructureDefinition-au-erequesting-task-group.html);
  - one Task Diagnostic Request conforming to [AU eRequesting Task Diagnostic Request](StructureDefinition-au-erequesting-task-diagnosticrequest.html) for each ServiceRequest that is not `revoked`;
  - one Task Communication Request conforming to [AU eRequesting Task Communication Request](StructureDefinition-au-erequesting-task-communicationrequest.html) for each Task Communication Request in the previous fulfilment;
  - each Task in the new set has:
    - `Task.status` = `requested`
    - `Task.owner` = the `organization` parameter
    - `Task.businessStatus` = `request-transferred` (defined in the [AU eRequesting Transfer Task Codes](CodeSystem-au-erequesting-transfer-task-codes.html) code system)
    - `Task.meta.tag` includes `request-transferred`, so the lineage of the transferred request can be queried across versions
  - The server populates the other mandatory elements from the previous fulfilment: `Task.groupIdentifier` (the requisition), `Task.for`, `Task.requester` and `Task.focus`. `Task.authoredOn` is the time of the transfer, and each Task Diagnostic Request and Task Communication Request is `partOf` the new group Task.
- The previous fulfilment Task set is cancelled:
  - The group Task, and each Task in it with status `requested`, `received` or `accepted`, is set to `Task.status` = `cancelled` with `Task.businessStatus` = `request-claimed` (the existing AU eRequesting business status for tasks cancelled due to reassignment by another filler).
  - A Task with status `rejected` or `failed` keeps its status, because these are terminal states.
  - Every Task in the previous set gets `Task.meta.tag` `request-transferred`, so the same lineage applies to the prior tasks.
- The placer's ServiceRequests do not change.

The previous filler is expected to set `Task.businessStatus` = `cancel-handled` on each cancelled Task once it has acknowledged the cancellation, and to exclude already-handled cancelled tasks from subsequent searches. In the unassigned flow the previous fulfilment has no owner, and no acknowledgement is expected.

The operation returns a `result` Coding describing the outcome and, where applicable, a reference to the group Task. Because the response includes the new group Task, the transferring organisation does not need to discover it by search or subscription.

### Parameters

| Direction | Name | Type | Card. | Description |
|-----------|------|------|-------|-------------|
| in | requisition | Identifier | 1..1 | The group identifier for the request, typically the barcode. |
| in | organization | Reference([AU eRequesting Organization](StructureDefinition-au-erequesting-organization.html)) | 1..1 | The organisation that will assume fulfilment of the request. |
| out | groupTask | Reference([AU eRequesting Task Group](StructureDefinition-au-erequesting-task-group.html)) | 0..1 | For `ok`, the new group Task. For `already-fulfiller` and `fulfilment-active`, the existing group Task of the provided organisation. Absent for all other result codes. |
| out | result | Coding | 1..1 | Outcome of the transfer attempt, bound to the [Transfer Result](ValueSet-au-erequesting-transfer-result.html) value set. |
{: .table-bordered}

### Result codes

| Code | Display | Description |
|------|---------|-------------|
| ok | OK | Transfer successful. The whole fulfilment was moved to the transferring organisation and a new fulfilment Task set was created. |
| already-fulfiller | Fulfilment is already assigned to the provided organisation | The provided organisation already holds the current fulfilment and has not started work: every Task Diagnostic Request in it, other than those for a revoked ServiceRequest, has `Task.status` `requested`, `received` or `accepted`. Nothing changes. |
| fulfilment-active | Fulfilment is in-progress with the provided organisation | The provided organisation holds the current fulfilment and at least one Task Diagnostic Request in it has `Task.status` `in-progress` or `on-hold`. Nothing changes. |
| fulfilment-active-elsewhere | Fulfilment is in-progress with another organisation | Another organisation holds the current fulfilment and at least one Task Diagnostic Request in it has `Task.status` `in-progress` or `on-hold`. Nothing changes. |
| fulfilment-completed | Fulfilment already completed | At least one Task Diagnostic Request in the current fulfilment has `Task.status` `completed`, and none is `in-progress` or `on-hold`. Nothing changes. |
| fulfilment-cancelled | Fulfilment was cancelled | At least one Task Diagnostic Request in the current fulfilment, for a ServiceRequest that is not revoked, has `Task.status` `cancelled`. Nothing changes. |
| request-cancelled-placer | Request cancelled by the placer | The placer cancelled the request: every ServiceRequest in the requisition has status `revoked`. No group Task is returned, and the request and its Tasks do not change. Aligns with the AU eRequesting Task business status of the same name. Distinct from `fulfilment-cancelled`, where only the fulfilment was cancelled. |
| requisition-not-found | Requisition not found | No request matching the supplied identifier was found. |
| organisation-not-found | Organisation not found | The referenced Organization could not be resolved. |
| request-data-issue | Request data issue | The request data has integrity or completeness issues that prevent transfer. |
| transfer-not-permitted | Transfer not permitted | Transfer of this request is disallowed by policy (for example, a request locked to a specific organisation, or where a patient instruction prohibits reassignment). |
| transfer-in-progress | Transfer is already in progress | A concurrent transfer attempt is already underway for this request. |
{: .table-bordered}

#### Result code resolution order

When more than one condition could apply to a single call, the server **SHALL** evaluate the result code in the following order and return the first that matches. This makes the operation deterministic and lets callers branch on a single code rather than reasoning about combinations.

1. **Authentication / authorisation** — return `401 Unauthorized` or `403 Forbidden` (HTTP, not a transfer-result code) before evaluating anything below.
2. `requisition-not-found` — the supplied `requisition` identifier matches no request on the server.
3. `organisation-not-found` — the referenced `organization` cannot be resolved.
4. `transfer-not-permitted` — policy disallows transfer of this requisition (for example, an organisation lock or a patient instruction).
5. `request-data-issue` — the request data has integrity or completeness issues that prevent transfer.
6. `transfer-in-progress` — another concurrent `$transfer` is underway for this requisition.
7. `request-cancelled-placer` — every ServiceRequest in the requisition has status `revoked`.
8. `already-fulfiller` — the calling organisation holds the current fulfilment, and every Task Diagnostic Request in it (other than those for a revoked ServiceRequest) is `requested`, `received` or `accepted`. Nothing to transfer; the existing assignment is unchanged.
9. `fulfilment-active` — the calling organisation holds the current fulfilment, and at least one Task Diagnostic Request in it is `in-progress` or `on-hold`.
10. `fulfilment-active-elsewhere` — another organisation holds the current fulfilment, and at least one Task Diagnostic Request in it is `in-progress` or `on-hold`.
11. `fulfilment-completed` — at least one Task Diagnostic Request in the current fulfilment is `completed`.
12. `fulfilment-cancelled` — at least one Task Diagnostic Request in the current fulfilment, for a ServiceRequest that is not revoked, is `cancelled`.
13. `ok` — every Task Diagnostic Request in the current fulfilment (other than those for a revoked ServiceRequest) is `requested`, `received`, `accepted`, `rejected` or `failed`. The whole fulfilment is moved.

Steps 11 and 12 come after steps 9 and 10, so an active fulfilment is always reported as active. A current fulfilment whose Task Diagnostic Requests are all `rejected` or `failed` reaches step 13 and is transferred.

#### Filler-decline semantics

When a filler cannot perform a request due to a capability gap:

- before it accepts the request, the filler sets the relevant Task to `rejected`;
- after it has started work, the filler sets the relevant Task to `failed`;
- `Task.businessStatus` is set to `service-not-available` (in the [AU eRequesting Transfer Task Codes](CodeSystem-au-erequesting-transfer-task-codes.html) code system).

A filler does not set a Task to `cancelled`. Only the server sets `cancelled`, when a transfer replaces the fulfilment.

`service-not-available` is the trigger that allows the patient to present the request to an alternative filler and invoke `$transfer`. Both `rejected` and `failed` are eligible for transfer, so the whole request moves to the new filler. `request-data-issue` (placer-side data correction needed) is **not** the right signal here — that code stops the patient from re-presenting the same request elsewhere. `service-not-available` applies to both pathology and imaging fillers.

### Authentication and authorisation

The server **SHALL** enforce authentication and authorisation before processing this operation. Callers that are not authenticated or not authorised to transfer the request **SHALL** receive `401 Unauthorized` or `403 Forbidden` respectively.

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
        "system": "http://hl7.org.au/fhir/ereq/CodeSystem/au-erequesting-transfer-result",
        "code": "ok",
        "display": "OK"
      }
    }
  ]
}
```

### Future: partial fulfilment

A later version may allow part of a request to move to a different filler, for example when a filler declines one test for a capability gap, or when a specialised laboratory performs some tests. That needs decisions that this version does not make:

- **Group identifier.** The group identifier (PGN) identifies the request, and today it is shared by the request's one active fulfilment. If several fulfilments can be active for one request at the same time, the role and uniqueness of the group identifier must be decided, together with how each fulfilment is identified.
- **Fulfilments that are active at the same time.** Which group Task the placer and `$view` treat as current, and how the placer follows several fillers.
- **Subset selection.** A candidate is an input parameter `requestIdentifier` (Identifier 0..*), matched against `ServiceRequest.identifier:placer`. CommunicationRequest components carry only the group identifier, so they have no per-component identifier.
- **Result codes.** Candidates are `partial-transfer`, `nothing-to-transfer`, `placer-identifier-not-found` and a code for a named request that is not eligible.
