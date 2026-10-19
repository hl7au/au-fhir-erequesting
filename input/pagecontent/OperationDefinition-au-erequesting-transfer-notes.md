This operation transfers fulfilment of a diagnostic request from its current filler (or from no filler at all, in the unassigned token-driven flow) to a new service-provider organisation. The placer's original ServiceRequest is preserved; the operation creates a new fulfilment Task set (a Task Group plus a Task Diagnostic Request per moved ServiceRequest) assigned to the transferring organisation, and cancels the corresponding entries in any previously assigned fulfilment Task set.

Transfer applies symmetrically to pathology and imaging. Internal hand-offs that occur entirely within a single organisation remain optional and out of scope for the IG; what `$transfer` exposes is any cross-organisation hand-off — for example, between a generalist pathology provider and a specialised reference lab, or between imaging fillers when capability gaps require a redirect.

### Transfer eligibility

Eligibility is evaluated **per Task Diagnostic Request (TDR)**, not at the requisition level. A TDR is transferable when its current fulfilment Task is in one of:

- `requested` — no filler has claimed the request yet. This includes the unassigned token-driven flow, where no filler holds the request.
- `rejected` or `failed` — terminal but unmet; the placer needs an alternative filler.
- `received` or `accepted` — claimed but the filler has not yet started work.

A TDR that has entered `in-progress` (or any subsequent state) has consumed real fulfilment work and is locked to its current filler. Any partial transfer that would orphan in-flight work is therefore prevented at the TDR level.

A TDR whose ServiceRequest has status `revoked` cannot be transferred, because the placer cancelled the request. The operation does not change that ServiceRequest or its Tasks.

This per-TDR rule is the same for pathology and imaging. A pathology requisition with a mix of transferable and in-flight TDRs may legitimately produce a partial transfer; what `$transfer` will not do is move a TDR whose underlying fulfilment work has already begun.

### Workflow effect

- For each transferable TDR in scope, a new fulfilment TDR is created for the transferring organisation, partOf a single new fulfilment Task Group:
  - `Task.status` = `requested`
  - `Task.businessStatus` = `request-transferred` (defined in the [AU eRequesting Transfer Task Codes](CodeSystem-au-erequesting-transfer-task-codes.html) code system)
  - `Task.meta.tag` includes `request-transferred` so the lineage of the transferred request can be queried across versions
- The new Task Group conforms to the [AU eRequesting Task Group](StructureDefinition-au-erequesting-task-group.html) profile and the new TDRs to the [AU eRequesting Task Diagnostic Request](StructureDefinition-au-erequesting-task-diagnosticrequest.html) profile.
- The corresponding TDRs in the previously-assigned fulfilment Task set are cancelled:
  - `Task.status` = `cancelled`
  - `Task.businessStatus` = `request-claimed` (the existing AU eRequesting business status used for tasks cancelled due to reassignment by another filler)
  - `Task.meta.tag` includes `request-transferred` so the same lineage applies to the prior task
- The original Task Group is cancelled only when **every** TDR underneath it has been moved or was already terminal. If any TDR is retained by the original filler (because it was in-flight), the original Task Group remains active to coordinate the retained TDRs.
- The previous filler is expected to set `Task.businessStatus` = `cancel-handled` on each cancelled TDR once it has acknowledged the cancellation, and to exclude already-handled cancelled tasks from subsequent searches.

The operation returns a `result` Coding describing the outcome and (when at least one TDR is moved) a reference to the new group Task.

### Parameters

| Direction | Name | Type | Card. | Description |
|-----------|------|------|-------|-------------|
| in | requisition | Identifier | 1..1 | The group identifier for the request, typically the barcode. |
| in | requestIdentifier | Identifier | 0..* | Optional. The placer per-test identifier (`ServiceRequest.identifier:placer`, type PLAC, AU Local Order Identifier) of each ServiceRequest to transfer. Scopes the transfer to those ServiceRequests within the requisition; applies symmetrically to pathology and imaging. If absent, every transferable TDR in the requisition is moved. |
| in | organization | Reference([AU eRequesting Organization](StructureDefinition-au-erequesting-organization.html)) | 1..1 | The organisation that will assume fulfilment of the request. |
| out | groupTask | Reference([AU eRequesting Task Group](StructureDefinition-au-erequesting-task-group.html)) | 0..1 | The new fulfilment group Task. Returned for result codes `ok`, `partial-transfer`, `fulfilment-active`, and `already-fulfiller`. |
| out | result | Coding | 1..1 | Outcome of the transfer attempt, bound to the [Transfer Result](ValueSet-au-erequesting-transfer-result.html) value set. |
{: .table-bordered}

#### Calling pattern: subset by placer identifier

A new filler typically encounters a request via a paper form or QR/barcode. It holds the requisition identifier and the placer per-test identifiers, but not references to the placer's ServiceRequest resources. To scope a partial transfer, the caller supplies one `requestIdentifier` parameter for each ServiceRequest to move:

```json
{
  "name": "requestIdentifier",
  "valueIdentifier": {
    "type": {
      "coding": [{
        "system": "http://terminology.hl7.org/CodeSystem/v2-0203",
        "code": "PLAC"
      }]
    },
    "system": "http://example.org.au/placer-system",
    "value": "PLAC-2026-0815-003"
  }
}
```

The server matches each `requestIdentifier` against `ServiceRequest.identifier:placer` (`system` and `value`) within the requisition. An identifier that does not match is reported as `placer-identifier-not-found`.

### Result codes

| Code | Display | Description |
|------|---------|-------------|
| ok | OK | Transfer successful — every transferable TDR in scope was moved to the transferring organisation. |
| partial-transfer | Partial transfer | Some, but not all, named TDRs were moved. The remaining named TDRs were ineligible (typically already in-progress, or cancelled by the placer) and stay with the original filler. A new fulfilment group Task is returned for the moved TDRs. |
| nothing-to-transfer | Nothing to transfer | No TDRs in scope were eligible for transfer. Either every named TDR was ineligible, or (when no `requestIdentifier` was supplied) every TDR in the requisition was ineligible. No new fulfilment Task set is created. |
| placer-identifier-not-found | Placer identifier not found | A `requestIdentifier` parameter did not match the placer identifier (`ServiceRequest.identifier:placer`) of any ServiceRequest within the requisition. |
| tdr-not-transferable | TDR not transferable | A `requestIdentifier` parameter matched a TDR that is not eligible for transfer because its current Task.status is `in-progress` or beyond. Returned only when **every** named TDR is in this state; mixed cases return `partial-transfer`. |
| fulfilment-active-elsewhere | Fulfilment is in-progress with another organisation | The request is actively being fulfilled by a different organisation and no in-scope TDR is eligible for transfer. |
| fulfilment-active | Fulfilment is in-progress with the provided organisation | The provided organisation is already actively fulfilling the request. Applies when at least one Task in the provided organisation's fulfilment Task set has `Task.status` ∈ {`in-progress`, `on-hold`}. |
| already-fulfiller | Fulfilment is already assigned to the provided organisation | The provided organisation has already been transferred the request but has not yet started fulfilment. Applies when every Task in the provided organisation's fulfilment Task set has `Task.status` ∈ {`requested`, `received`, `accepted`}. |
| fulfilment-cancelled | Fulfilment was cancelled | The fulfilment has been cancelled. |
| fulfilment-completed | Fulfilment already completed | All fulfilment tasks for this request have reached terminal states (typically `completed`); there is nothing actionable to transfer. |
| requisition-not-found | Requisition not found | No request matching the supplied identifier was found. |
| request-cancelled-placer | Request cancelled by the placer | The placer cancelled the request: every ServiceRequest in scope has status `revoked`. No group Task is returned, and the request and its Tasks do not change. Aligns with the AU eRequesting Task business status of the same name. Distinct from `fulfilment-cancelled`, where only the fulfilment was cancelled. |
| organisation-not-found | Organisation not found | The referenced Organization could not be resolved. |
| request-data-issue | Request data issue | The request data has integrity or completeness issues that prevent transfer. |
| transfer-not-permitted | Transfer not permitted | Transfer of this request is disallowed by policy (for example, a request locked to a specific organisation, or where a patient instruction prohibits reassignment). |
| transfer-in-progress | Transfer is already in progress | A concurrent transfer attempt is already underway for this request. |
{: .table-bordered}

### Selection and partial-transfer semantics

`$transfer` is partial-by-default: the operation moves every TDR in scope that is eligible, and leaves any ineligible TDRs with the original filler. The caller chooses scope via the `requestIdentifier` parameter:

- `requestIdentifier` **absent** — scope is every TDR in the requisition. The result is `ok` if every TDR is eligible, `nothing-to-transfer` if none are, otherwise `ok` (with the eligible TDRs moved and the in-flight TDRs retained by the original filler).
- `requestIdentifier` **present** — scope is only the named TDRs.
  - All named TDRs eligible → `ok`.
  - Some eligible, some not → `partial-transfer`. The new fulfilment group Task is returned for the moved TDRs; the others stay with the original filler.
  - All named TDRs ineligible because of state → `tdr-not-transferable`.
  - Any named identifier did not resolve → `placer-identifier-not-found`.

When a TDR remains with the original filler, the original Task Group is kept active to coordinate the retained TDRs. Multiple group Tasks for the same requisition are permitted. Each group Task covers the set of requests that one filler is fulfilling, and the shared placer group number (PGN) identifies the order.

#### Result code resolution order

When more than one condition could apply to a single call, the server **SHALL** evaluate the result code in the following order and return the first that matches. This makes the operation deterministic and lets callers branch on a single code rather than reasoning about combinations.

1. **Authentication / authorisation** — return `401 Unauthorized` or `403 Forbidden` (HTTP, not a transfer-result code) before evaluating anything below.
2. `requisition-not-found` — the supplied `requisition` identifier matches no request on the server.
3. `organisation-not-found` — the referenced `organization` cannot be resolved.
4. `transfer-not-permitted` — policy disallows transfer of this requisition (for example, an organisation lock or a patient instruction).
5. `request-data-issue` — the request data has integrity or completeness issues that prevent transfer at any granularity.
6. `transfer-in-progress` — another concurrent `$transfer` is underway for this requisition.
7. `placer-identifier-not-found` — at least one supplied `requestIdentifier` did not match a placer identifier within the requisition. Evaluated before eligibility because an unmatched identifier is a caller error, not a state condition.
8. `request-cancelled-placer` — every in-scope ServiceRequest has status `revoked`. Evaluated before the fulfilment states because the request itself is cancelled. If only some in-scope ServiceRequests are `revoked`, those are ineligible and evaluation continues.
9. `already-fulfiller` — every TDR in the requisition's current fulfilment is held by the calling organisation in `requested` / `received` / `accepted`. Nothing to transfer; the existing assignment is unchanged.
10. `fulfilment-active` — the calling organisation is already actively fulfilling at least one TDR (`in-progress` / `on-hold`) and no in-scope TDR is eligible for transfer.
11. `fulfilment-active-elsewhere` — another organisation is actively fulfilling the requisition and no in-scope TDR is eligible for transfer.
12. `fulfilment-completed` — every TDR has reached `completed`. Nothing actionable to transfer.
13. `fulfilment-cancelled` — every TDR has reached a terminal state and none is `completed`. Nothing actionable to transfer.
14. `tdr-not-transferable` — `requestIdentifier` was supplied and **every** named TDR matched but is in `in-progress` or beyond. Use only when the caller's whole scope is ineligible by state — mixed scopes fall through to `partial-transfer`.
15. `nothing-to-transfer` — `requestIdentifier` was absent and the whole requisition was checked, but no TDR in it is eligible (and the more specific codes above did not match).
16. `partial-transfer` — at least one in-scope TDR was moved and at least one was retained by the original filler.
17. `ok` — every in-scope TDR was moved.

Codes 9–11 are returned only when no in-scope TDR is eligible. If at least one in-scope TDR is eligible despite an active fulfilment elsewhere or by the caller, the operation moves the eligible TDRs and returns `partial-transfer` (or `ok` if every in-scope TDR was eligible).

#### Filler-decline semantics

When a filler declines a request, or part of one, due to a capability gap:

- the relevant Task transitions to `rejected` (if not yet accepted) or `cancelled` (if previously accepted);
- `Task.businessStatus` is set to `service-not-available` (in the [AU eRequesting Transfer Task Codes](CodeSystem-au-erequesting-transfer-task-codes.html) code system).

This is the trigger that allows the patient to present the request to an alternative filler and invoke `$transfer`. `request-data-issue` (placer-side data correction needed) is **not** the right signal here — that code stops the patient from re-presenting the same request elsewhere. `service-not-available` applies to both pathology and imaging fillers.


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
