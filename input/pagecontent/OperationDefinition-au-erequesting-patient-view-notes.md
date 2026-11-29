This operation lets a **patient-facing client**, such as a patient portal or a patient agent, view diagnostic orders and their fulfilment. The caller supplies the group identifier of one order (typically the barcode on the token that the patient has), the patient, or both.

The output has the same shape for every form of the call: a list of Bundles, one Bundle for each order. A call with a group identifier returns one Bundle. A call with only a patient returns zero, one or more Bundles.

A filler booking system does not use this operation. It uses [$filler-view](OperationDefinition-au-erequesting-filler-view.html), which returns the request side of the order only.

`$patient-view` and `$filler-view` are working names. The names of the two view operations are open.

### Parameters

| Direction | Name | Type | Card. | Description |
|-----------|------|------|-------|-------------|
| in | requisition | Identifier | 0..1 | The group identifier for the order, typically the barcode. |
| in | patient | Reference([AU eRequesting Patient](StructureDefinition-au-erequesting-patient.html)) | 0..1 | The patient whose orders are returned. |
| in | active | boolean | 0..1 | When `true`, orders that are not active are left out. Used with `patient`. When absent or `false`, all orders are returned. |
| out | bundle | Bundle | 0..* | One Bundle of type `collection` for each order. Returned only when `result` is `ok`. |
| out | result | Coding | 1..1 | Outcome of the view attempt, bound to the [Patient View Result](ValueSet-au-erequesting-patient-view-result.html) value set. |
{: .table-bordered}

The caller **SHALL** supply `requisition`, `patient`, or both. A call with neither is an invalid request (HTTP `400`).

- **`requisition` only:** the server returns the order with this group identifier.
- **`patient` only:** the server returns every order for this patient. With `active` = `true`, it returns only the active orders.
- **Both:** the server returns the order with this group identifier only if the order is for this patient. Otherwise the result is `requisition-not-found`.

An order is **not active** when every ServiceRequest of the order has status `revoked`, `completed` or `entered-in-error`, or when the current fulfilment has at least one Task Diagnostic Request (other than those for a revoked ServiceRequest) and every such Task Diagnostic Request has status `completed`. All other orders are active. The Task statuses are part of the rule because the placer is not required to set `ServiceRequest.status` to `completed`.

### Result codes

`result` is always returned. Its codes come from the [AU eRequesting Request Operation Result](CodeSystem-au-erequesting-request-operation-result.html) code system, which `$filler-view` and `$transfer` also use, so a caller branches on one Coding for all three operations.

| Code | Display | Description |
|------|---------|-------------|
| ok | OK | The call was valid. One `bundle` is returned for each order found. With `patient` only, no `bundle` is returned when the patient has no orders, or when the server does not know the patient. |
| requisition-not-found | Requisition not found | `requisition` was supplied, and no order matching it was found (or, when `patient` was also supplied, no order for that patient). No `bundle` is returned. |
{: .table-bordered}

An order that the placer cancelled, or whose fulfilment is complete, still returns `ok`, unless `active` = `true` leaves it out. The caller sees its state from `ServiceRequest.status` and the Tasks in the `bundle`.

A server does not tell the caller whether it knows a patient. A call with `patient` only returns `ok` with no `bundle` both when the patient has no orders and when the server does not know the patient.

#### Result code resolution order

The server **SHALL** evaluate the result in the following order and return the first that matches:

1. **Authentication / authorisation** — return `401 Unauthorized` or `403 Forbidden` (HTTP, not a result code) before evaluating anything below: for any call, when the client system is a filler system or another system that the server refuses; for a call with `patient` and no `requisition`, when the caller is not authorised for that patient.
2. `requisition-not-found` — `requisition` was supplied, and it matches no order on the server, or (when `patient` was also supplied) no order for that patient.
3. `ok` — one `bundle` for each order found, possibly none.

### bundle contents

Each `bundle` is a read result, not a submission, so it does not conform to the [AU eRequesting Diagnostic Request Bundle](StructureDefinition-au-erequesting-bundle-diagnosticrequest.html) profile: that profile defines the `transaction` Bundle that a placer submits. Each `bundle` has `Bundle.type` = `collection`, covers one order only, and holds:

- the ServiceRequests and CommunicationRequests of the order, and the resources they reference (for example the Patient, the requesting PractitionerRole and its Practitioner and Organization);
- the Tasks of the current fulfilment: the group Task, and its Task Diagnostic Requests and Task Communication Requests;
- the fulfilment history of the order: every earlier group Task of the order that has an owner (including group Tasks that a transfer cancelled), and the Organization that each group Task in the `bundle` names in `Task.owner`.

These resources conform to the same AU eRequesting profiles as in the submitted Bundle. Because the server has stored them, each entry has a server `fullUrl` and resource `id`.

### Fulfilment history

A client finds the fulfilment history of an order from the group Tasks in its `bundle`:

- The group Task of the current fulfilment is the newest group Task (latest `Task.authoredOn`). See [current fulfilment](OperationDefinition-au-erequesting-transfer.html#current-fulfilment).
- Each other group Task is an earlier fulfilment that a transfer replaced. A transfer always sets it to `Task.status` = `cancelled` and gives it the `Task.meta.tag` `request-transferred`.
- `Task.owner` of each group Task references a filler Organization in the `bundle`. The client takes the name of the filler from `Organization.name`.
- A group Task with no owner (an unassigned order) shows no filler.

### Who calls this operation

The caller chooses the view operation for its role: a filler booking system calls `$filler-view`, and a patient-facing client calls `$patient-view`. The caller does not state its role in a parameter. The server **SHALL NOT** allow a filler system to call `$patient-view`, because `$patient-view` shows which fillers hold or held the order. A filler system that calls it gets `403 Forbidden`.

### Authorisation

For a call with `requisition`, possession of the group identifier authorises the call, as for `$filler-view` and `$transfer`. The group identifier is printed on the token that the patient has, so a caller that presents it acts with the patient's consent.

A patient reference is not secret in this way. For a call with `patient` and no `requisition`, the server **SHALL** authenticate the caller and **SHALL** return orders only when the caller is authorised for that patient. Otherwise it returns `401 Unauthorized` or `403 Forbidden`.

The server **SHALL** authenticate the client system, so that it can refuse a filler system (see [Who calls this operation](#who-calls-this-operation)). It **MAY** also refuse other client systems that it does not accept. It returns `401 Unauthorized` or `403 Forbidden`. This IG does not choose an authentication scheme. SMART App Launch is one example.

### Example response shape

```json
{
  "resourceType": "Parameters",
  "parameter": [
    { "name": "bundle", "resource": { "resourceType": "Bundle", "type": "collection", "...": "order 1" } },
    { "name": "bundle", "resource": { "resourceType": "Bundle", "type": "collection", "...": "order 2" } },
    { "name": "result", "valueCoding": {
      "system": "http://hl7.org.au/fhir/ereq/CodeSystem/au-erequesting-request-operation-result",
      "code": "ok",
      "display": "OK"
    } }
  ]
}
```
