This operation lets a **patient-facing client**, such as a patient portal or a patient agent, view one diagnostic order and its fulfilment. The caller supplies the group identifier of the order, typically the barcode on the token that the patient has.

To view all orders of a patient by the IHI, a client uses [$patient-view-all](OperationDefinition-au-erequesting-patient-view-all.html), when the server supports it. Both operations return a list of Bundles, one Bundle for each order, so a client reads both responses in the same way. `$patient-view` returns at most one Bundle.

A filler booking system does not use this operation. It uses [$filler-view](OperationDefinition-au-erequesting-filler-view.html), which returns the request side of the order only.

`$patient-view`, `$patient-view-all` and `$filler-view` are working names. The names of the view operations are open.

### Parameters

| Direction | Name | Type | Card. | Description |
|-----------|------|------|-------|-------------|
| in | requisition | Identifier | 1..1 | The group identifier for the order, typically the barcode. |
| out | bundle | Bundle | 0..* | One Bundle of type `collection` for the order, so at most one. Returned only when `result` is `ok`. |
| out | result | Coding | 1..1 | Outcome of the view attempt, bound to the [Patient View Result](ValueSet-au-erequesting-patient-view-result.html) value set. |
{: .table-bordered}

### Result codes

`result` is always returned. Its codes come from the [AU eRequesting Request Operation Result](CodeSystem-au-erequesting-request-operation-result.html) code system, which `$patient-view-all`, `$filler-view` and `$transfer` also use, so a caller branches on one Coding for all four operations.

| Code | Display | Description |
|------|---------|-------------|
| ok | OK | The order was found. One `bundle` is returned. |
| requisition-not-found | Requisition not found | No order matching the supplied identifier was found. No `bundle` is returned. |
{: .table-bordered}

An order that the placer cancelled, or whose fulfilment is complete, still returns `ok`. The caller sees its state from `ServiceRequest.status` and the Tasks in the `bundle`.

#### Result code resolution order

The server **SHALL** evaluate the result in the following order and return the first that matches:

1. **Client authentication** — return `401 Unauthorized` or `403 Forbidden` (HTTP, not a result code) before evaluating anything below, when the client system is a filler system or another system that the server refuses.
2. `requisition-not-found` — the supplied `requisition` identifier matches no order on the server.
3. `ok` — one `bundle` for the order.

### bundle contents

The `bundle` is a read result, not a submission, so it does not conform to the [AU eRequesting Diagnostic Request Bundle](StructureDefinition-au-erequesting-bundle-diagnosticrequest.html) profile: that profile defines the `transaction` Bundle that a placer submits. The `bundle` has `Bundle.type` = `collection`, covers one order only, and holds:

- the ServiceRequests and CommunicationRequests of the order, and the resources they reference (for example the Patient, the requesting PractitionerRole and its Practitioner and Organization);
- the Tasks of the current fulfilment: the group Task, and its Task Diagnostic Requests and Task Communication Requests;
- the fulfilment history of the order: every earlier group Task of the order that has an owner (including group Tasks that a transfer cancelled), and the Organization that each group Task in the `bundle` names in `Task.owner`.

These resources conform to the same AU eRequesting profiles as in the submitted Bundle. Because the server has stored them, each entry has a server `fullUrl` and resource `id`. [$patient-view-all](OperationDefinition-au-erequesting-patient-view-all.html) returns Bundles with the same content.

### Fulfilment history

A client finds the fulfilment history of an order from the group Tasks in its `bundle`:

- The group Task of the current fulfilment is the newest group Task (latest `Task.authoredOn`). See [current fulfilment](OperationDefinition-au-erequesting-transfer.html#current-fulfilment).
- Each other group Task is an earlier fulfilment that a transfer replaced. A transfer always sets it to `Task.status` = `cancelled` and gives it the `Task.meta.tag` `request-transferred`.
- `Task.owner` of each group Task references a filler Organization in the `bundle`. The client takes the name of the filler from `Organization.name`.
- A group Task with no owner (an unassigned order) shows no filler.

### Who calls this operation

The caller chooses the view operation for its role: a filler booking system calls `$filler-view`, and a patient-facing client calls `$patient-view` or `$patient-view-all`. The caller does not state its role in a parameter. The server **SHALL NOT** allow a filler system to call `$patient-view` or `$patient-view-all`, because they show which fillers hold or held the order. A filler system that calls one of them gets `403 Forbidden`.

### Authorisation

Possession of the group identifier (the `requisition`) authorises a call to this operation, as for `$filler-view` and `$transfer`. The group identifier is printed on the token that the patient has, so a caller that presents it acts with the patient's consent.

The server **SHALL** authenticate the client system, so that it can refuse a filler system (see [Who calls this operation](#who-calls-this-operation)). It **MAY** also refuse other client systems that it does not accept. It returns `401 Unauthorized` or `403 Forbidden`. This IG does not choose an authentication scheme. SMART App Launch is one example.

### Example response shape

```json
{
  "resourceType": "Parameters",
  "parameter": [
    { "name": "bundle", "resource": { "resourceType": "Bundle", "type": "collection", "...": "the order" } },
    { "name": "result", "valueCoding": {
      "system": "http://hl7.org.au/fhir/ereq/CodeSystem/au-erequesting-request-operation-result",
      "code": "ok",
      "display": "OK"
    } }
  ]
}
```
