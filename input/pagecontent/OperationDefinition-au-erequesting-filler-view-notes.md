This operation lets a **service-provider (filler) booking system** view the request side of a diagnostic order, based on the group identifier (typically a barcode). The filler uses it to judge whether it can perform the requested services before it claims the order. To take over fulfilment, the filler then uses the [$transfer](OperationDefinition-au-erequesting-transfer.html) operation.

The operation returns the request resources only, with no Tasks. So a filler does not learn which other filler holds the order. A patient-facing client does not use this operation. It uses [$patient-view](OperationDefinition-au-erequesting-patient-view.html), which also returns the Tasks and the fulfilment history.

`$filler-view` and `$patient-view` are working names. The names of the two view operations are open.

The operation is defined on ServiceRequest (`POST [base]/ServiceRequest/$filler-view`), because it returns request resources. To decide the result, the server checks the Tasks of the current fulfilment, but it does not return them.

### Parameters

| Direction | Name | Type | Card. | Description |
|-----------|------|------|-------|-------------|
| in | requisition | Identifier | 1..1 | The group identifier for the order, typically the barcode. |
| out | bundle | Bundle | 0..1 | A Bundle of type `collection` that holds the request resources of the order. It holds no Tasks. Returned only when `result` is `ok`. |
| out | result | Coding | 1..1 | Outcome of the view attempt, bound to the [Filler View Result](ValueSet-au-erequesting-filler-view-result.html) value set. |
{: .table-bordered}

### Caller's organisation

The **caller's organisation** is the filler organisation that the caller's authorisation is bound to (for example a client with `system/` scopes registered for that organisation). The operation has no `organization` parameter. The server compares the caller's organisation with `Task.owner` of the group Task of the [current fulfilment](OperationDefinition-au-erequesting-transfer.html#current-fulfilment).

### Result codes

`result` is always returned. Its codes come from the [AU eRequesting Request Operation Result](CodeSystem-au-erequesting-request-operation-result.html) code system, which `$patient-view` and `$transfer` also use.

| Code | Display | Description |
|------|---------|-------------|
| ok | OK | The order was found, and the caller may view it. `bundle` is returned. |
| requisition-not-found | Requisition not found | No order matching the supplied identifier was found. |
| fulfilment-active-elsewhere | Fulfilment is in-progress with another organisation | An organisation that is not the caller's organisation holds the current fulfilment, and at least one Task Diagnostic Request in it has `Task.status` `in-progress` or `on-hold`. `bundle` is absent. |
| fulfilment-completed | Fulfilment already completed | An organisation that is not the caller's organisation holds the current fulfilment, and at least one Task Diagnostic Request in it has `Task.status` `completed`. `bundle` is absent. |
{: .table-bordered}

A filler that holds the current fulfilment can always view the order, whatever the status of its Tasks. An order with no owner (an unassigned order), or an order that another organisation holds but has not started, returns `ok`. An order that the placer cancelled also returns `ok`. The caller sees its state from `ServiceRequest.status`.

#### Result code resolution order

The server **SHALL** evaluate the result in the following order and return the first that matches:

1. **Authentication / authorisation** — return `401 Unauthorized` or `403 Forbidden` (HTTP, not a result code) before evaluating anything below.
2. `requisition-not-found` — the supplied `requisition` identifier matches no order on the server.
3. `ok` — the caller's organisation holds the current fulfilment.
4. `fulfilment-active-elsewhere` — another organisation holds the current fulfilment, and at least one Task Diagnostic Request in it is `in-progress` or `on-hold`.
5. `fulfilment-completed` — another organisation holds the current fulfilment, and at least one Task Diagnostic Request in it is `completed`.
6. `ok` — otherwise.

Step 3 comes before steps 4 and 5, so the filler that holds the fulfilment is never refused. Step 4 comes before step 5, so an active fulfilment is always reported as active.

### bundle contents

The `bundle` is a read result, not a submission, so it does not conform to the [AU eRequesting Diagnostic Request Bundle](StructureDefinition-au-erequesting-bundle-diagnosticrequest.html) profile. The `bundle` has `Bundle.type` = `collection` and holds the ServiceRequests and CommunicationRequests of the order, and the resources they reference (for example the Patient, the requesting PractitionerRole and its Practitioner and Organization).

The `bundle` holds no Tasks, and the operation returns no fulfilment history. These resources conform to the same AU eRequesting profiles as in the submitted Bundle. Because the server has stored them, each entry has a server `fullUrl` and resource `id`.

### Who calls this operation

The server decides from the caller's authorisation which view operation the caller may use. A caller bound to a filler organisation may call `$filler-view`. A caller in patient context uses `$patient-view`. The caller does not state its own role in a parameter.

### Authentication and authorisation

The server **SHALL** enforce authentication and authorisation before processing this operation. Callers that are not authenticated or not authorised to view a particular order **SHALL** receive `401 Unauthorized` or `403 Forbidden` respectively. This IG does not choose an authorisation scheme. SMART App Launch is one example.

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
