This operation lets a **service-provider (filler) booking system** view the request side of a diagnostic order, based on the group identifier (typically a barcode). The filler uses it to judge whether it can perform the requested services before it claims the order. To take over fulfilment, the filler then uses the [$transfer](OperationDefinition-au-erequesting-transfer.html) operation.

The operation returns the request resources only, with no Tasks. So a filler does not learn which other filler holds the order. A patient-facing client does not use this operation. It uses [$patient-view](OperationDefinition-au-erequesting-patient-view.html) or [$patient-view-all](OperationDefinition-au-erequesting-patient-view-all.html), which also return the Tasks and the fulfilment history.

`$filler-view`, `$patient-view` and `$patient-view-all` are working names. The names of the view operations are open.

The operation is defined on ServiceRequest (`POST [base]/ServiceRequest/$filler-view`), because it returns request resources. To decide the result, the server checks the Tasks of the current fulfilment, but it does not return them.

### Parameters

| Direction | Name | Type | Card. | Description |
|-----------|------|------|-------|-------------|
| in | requisition | Identifier | 1..1 | The group identifier for the order, typically the barcode. |
| out | bundle | Bundle | 0..1 | A Bundle of type `collection` that holds the request resources of the order. It holds no Tasks. Returned only when `result` is `ok`. |
| out | result | Coding | 1..1 | Outcome of the view attempt, bound to the [Filler View Result](ValueSet-au-erequesting-filler-view-result.html) value set. |
{: .table-bordered}

### Result codes

`result` is always returned. Its codes come from the [AU eRequesting Request Operation Result](CodeSystem-au-erequesting-request-operation-result.html) code system, which `$patient-view`, `$patient-view-all` and `$transfer` also use.

| Code | Display | Description |
|------|---------|-------------|
| ok | OK | The order was found, and the caller may view it. `bundle` is returned. |
| requisition-not-found | Requisition not found | No order matching the supplied identifier was found. |
| fulfilment-active-elsewhere | Fulfilment is in-progress with another organisation | An organisation holds the current fulfilment, and at least one Task Diagnostic Request in it has `Task.status` `in-progress` or `on-hold`. `bundle` is absent. |
| fulfilment-completed | Fulfilment already completed | At least one Task Diagnostic Request in the current fulfilment has `Task.status` `completed`. `bundle` is absent. |
{: .table-bordered}

The server does not know which organisation the caller represents (see [Authorisation](#authorisation)). So the two refusals apply to every caller, including the filler that holds the current fulfilment. That filler reads its own Tasks with a normal search. An order with no owner (an unassigned order), or an order whose current fulfilment has not started, returns `ok`. An order that the placer cancelled also returns `ok`. The caller sees its state from `ServiceRequest.status`.

#### Result code resolution order

The server **SHALL** evaluate the result in the following order and return the first that matches:

1. **Client authentication** — if the server authenticates client systems, return `401 Unauthorized` or `403 Forbidden` (HTTP, not a result code) before evaluating anything below.
2. `requisition-not-found` — the supplied `requisition` identifier matches no order on the server.
3. `fulfilment-active-elsewhere` — an organisation holds the current fulfilment, and at least one Task Diagnostic Request in it is `in-progress` or `on-hold`.
4. `fulfilment-completed` — at least one Task Diagnostic Request in the current fulfilment is `completed`.
5. `ok` — otherwise.

Step 3 comes before step 4, so an active fulfilment is always reported as active.

### bundle contents

The `bundle` is a read result, not a submission, so it does not conform to the [AU eRequesting Diagnostic Request Bundle](StructureDefinition-au-erequesting-bundle-diagnosticrequest.html) profile. The `bundle` has `Bundle.type` = `collection` and holds the ServiceRequests and CommunicationRequests of the order, and the resources they reference (for example the Patient, the requesting PractitionerRole and its Practitioner and Organization).

The `bundle` holds no Tasks, and the operation returns no fulfilment history. These resources conform to the same AU eRequesting profiles as in the submitted Bundle. Because the server has stored them, each entry has a server `fullUrl` and resource `id`.

### Who calls this operation

The caller chooses the view operation for its role: a filler booking system calls `$filler-view`, and a patient-facing client calls `$patient-view` or `$patient-view-all`. The caller does not state its role in a parameter. The server **SHALL NOT** allow a filler system to call `$patient-view` or `$patient-view-all`, because they show which fillers hold or held the order. A filler system that calls one of them gets `403 Forbidden`.

### Authorisation

Possession of the group identifier (the `requisition`) authorises a call to this operation. The group identifier is printed on the request form or token that the patient has. The patient gives it to the filler of their choice, so a caller that presents it acts with the patient's consent. The server **SHALL NOT** require that the caller already has a relationship with the order.

The server **MAY** authenticate the client system, and **MAY** refuse a client system that it does not accept for this operation. It then returns `401 Unauthorized` or `403 Forbidden`. This IG does not choose an authentication scheme. SMART App Launch is one example.

### Example response shape

```json
{
  "resourceType": "Parameters",
  "parameter": [
    { "name": "bundle", "resource": { "resourceType": "Bundle", "type": "collection", "...": "..." } },
    { "name": "result", "valueCoding": {
      "system": "http://hl7.org.au/fhir/ereq/CodeSystem/au-erequesting-request-operation-result",
      "code": "ok",
      "display": "OK"
    } }
  ]
}
```
