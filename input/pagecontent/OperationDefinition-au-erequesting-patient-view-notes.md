This operation lets a **patient-facing client**, such as a patient portal or a patient agent, view a diagnostic order and its fulfilment history, based on the group identifier (typically a barcode). The patient has been issued a token (group identifier / barcode) for the order.

A filler booking system does not use this operation. It uses [$filler-view](OperationDefinition-au-erequesting-filler-view.html), which returns the request side of the order only.

`$patient-view` and `$filler-view` are working names. The names of the two view operations are open.

### Parameters

| Direction | Name | Type | Card. | Description |
|-----------|------|------|-------|-------------|
| in | requisition | Identifier | 1..1 | The group identifier for the order, typically the barcode. |
| out | bundle | Bundle | 0..1 | A Bundle of type `collection` that holds the resources of the order and the Tasks of the current fulfilment. Returned only when `result` is `ok`. |
| out | providerHistory | (part) | 0..1 | Fulfilment history of this order, grouped by filler organisation. Returned only when `result` is `ok`. |
| out | result | Coding | 1..1 | Outcome of the view attempt, bound to the [Patient View Result](ValueSet-au-erequesting-patient-view-result.html) value set. |
{: .table-bordered}

`bundle` and `providerHistory` are returned together when `result` is `ok`.

#### Open: patient-keyed query

A patient-keyed form of this operation is open for discussion. In that form, a `patient` input parameter is required, `requisition` is optional, and an "active" filter lets the caller leave out completed orders. The output for a query that matches more than one order is not yet defined.

### Result codes

`result` is always returned. Its codes come from the [AU eRequesting Request Operation Result](CodeSystem-au-erequesting-request-operation-result.html) code system, which `$filler-view` and `$transfer` also use, so a caller branches on one Coding for all three operations.

| Code | Display | Description |
|------|---------|-------------|
| ok | OK | The order was found. `bundle` and `providerHistory` are returned. |
| requisition-not-found | Requisition not found | No order matching the supplied identifier was found. `bundle` and `providerHistory` are absent. |
{: .table-bordered}

An order that the placer cancelled, or whose fulfilment is complete, still returns `ok`. The caller sees its state from `ServiceRequest.status` and the Tasks in the `bundle`.

#### Result code resolution order

The server **SHALL** evaluate the result in the following order and return the first that matches:

1. **Authentication / authorisation** — return `401 Unauthorized` or `403 Forbidden` (HTTP, not a result code) before evaluating anything below.
2. `requisition-not-found` — the supplied `requisition` identifier matches no order on the server.
3. `ok` — the order was found.

### bundle contents

The `bundle` is a read result, not a submission, so it does not conform to the [AU eRequesting Diagnostic Request Bundle](StructureDefinition-au-erequesting-bundle-diagnosticrequest.html) profile: that profile defines the `transaction` Bundle that a placer submits. The `bundle` has `Bundle.type` = `collection` and holds:

- the ServiceRequests and CommunicationRequests of the order, and the resources they reference (for example the Patient, the requesting PractitionerRole and its Practitioner and Organization);
- the Tasks of the current fulfilment: the group Task, and its Task Diagnostic Requests and Task Communication Requests.

These resources conform to the same AU eRequesting profiles as in the submitted Bundle. Because the server has stored them, each entry has a server `fullUrl` and resource `id`.

### providerHistory structure

`providerHistory` covers this order only, not every order for the patient. It lists every filler that holds or has held a fulfilment of the order, including fulfilments that a transfer cancelled.

| Part | Sub-part | Type | Card. | Description |
|------|----------|------|-------|-------------|
| providerHistory | organizationTaskGroup | (part) | 0..* | One entry per filler organisation that holds or has held a fulfilment of the order. A fulfilment with no owner (an unassigned order) is not listed. |
| &nbsp;&nbsp;↳ organizationTaskGroup | organizationName | string | 1..1 | Display name of the filler organisation. |
| &nbsp;&nbsp;↳ organizationTaskGroup | groupTask | Task ([AU eRequesting Task Group](StructureDefinition-au-erequesting-task-group.html)) | 1..1 | The group Task assigned to this filler. |
{: .table-bordered}

### Who calls this operation

The server decides from the caller's authorisation which view operation the caller may use. A caller in patient context (for example with `patient/` scopes) may call `$patient-view`. A caller bound to a filler organisation uses `$filler-view`. The caller does not state its own role in a parameter.

### Authentication and authorisation

The server **SHALL** enforce authentication and authorisation before processing this operation. Callers that are not authenticated or not authorised to view a particular order **SHALL** receive `401 Unauthorized` or `403 Forbidden` respectively. This IG does not choose an authorisation scheme. SMART App Launch is one example.

### Example response shape

```json
{
  "resourceType": "Parameters",
  "parameter": [
    { "name": "bundle", "resource": { "resourceType": "Bundle", "type": "collection", "...": "..." } },
    { "name": "providerHistory", "part": [
      { "name": "organizationTaskGroup", "part": [
        { "name": "organizationName", "valueString": "Kioma Pathology" },
        { "name": "groupTask", "resource": { "resourceType": "Task", "...": "..." } }
      ] }
    ] },
    { "name": "result", "valueCoding": {
      "system": "http://hl7.org.au/fhir/ereq/CodeSystem/au-erequesting-request-operation-result",
      "code": "ok",
      "display": "OK"
    } }
  ]
}
```
