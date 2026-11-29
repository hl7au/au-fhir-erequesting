This operation lets a **patient-facing client**, such as a patient portal or a patient agent, view all diagnostic orders of a patient and their fulfilment. The caller must be authorised for that patient.

To view one order with its group identifier (barcode), a client uses [$patient-view](OperationDefinition-au-erequesting-patient-view.html). Both operations return a list of Bundles, one Bundle for each order, so a client reads both responses in the same way.

A filler booking system does not use this operation.

`$patient-view-all` is a working name.

### Parameters

| Direction | Name | Type | Card. | Description |
|-----------|------|------|-------|-------------|
| in | patient | Reference([AU eRequesting Patient](StructureDefinition-au-erequesting-patient.html)) | 1..1 | The patient whose orders are returned. |
| in | active | boolean | 0..1 | When `true`, orders that are not active are left out. When absent or `false`, all orders are returned. |
| out | bundle | Bundle | 0..* | One Bundle of type `collection` for each order. Returned only when `result` is `ok`. |
| out | result | Coding | 1..1 | Outcome of the view attempt, bound to the [Patient View All Result](ValueSet-au-erequesting-patient-view-all-result.html) value set. |
{: .table-bordered}

An order is **not active** when every ServiceRequest of the order has status `revoked`, `completed` or `entered-in-error`, or when the current fulfilment has at least one Task Diagnostic Request (other than those for a revoked ServiceRequest) and every such Task Diagnostic Request has status `completed`. All other orders are active. The Task statuses are part of the rule because the placer is not required to set `ServiceRequest.status` to `completed`.

### Result codes

`result` is always returned. Its codes come from the [AU eRequesting Request Operation Result](CodeSystem-au-erequesting-request-operation-result.html) code system, which `$patient-view`, `$filler-view` and `$transfer` also use.

| Code | Display | Description |
|------|---------|-------------|
| ok | OK | The call was valid. One `bundle` is returned for each order of the patient, possibly none. |
{: .table-bordered}

A server does not tell the caller whether it knows a patient. The operation returns `ok` with no `bundle` both when the patient has no orders and when the server does not know the patient.

An order that the placer cancelled, or whose fulfilment is complete, is returned, unless `active` = `true` leaves it out.

#### Result code resolution order

The server **SHALL** evaluate the result in the following order and return the first that matches:

1. **Authentication / authorisation** — return `401 Unauthorized` or `403 Forbidden` (HTTP, not a result code) before evaluating anything below, when the client system is a filler system or another system that the server refuses, or when the caller is not authorised for the patient.
2. `ok` — one `bundle` for each order of the patient, possibly none.

### bundle contents

Each `bundle` covers one order and has the same content as the `bundle` of [$patient-view](OperationDefinition-au-erequesting-patient-view.html#bundle-contents): the request resources, the Tasks of the current fulfilment, and the fulfilment history of the order. A client finds the history as described for [$patient-view](OperationDefinition-au-erequesting-patient-view.html#fulfilment-history).

### Who calls this operation

A patient-facing client calls this operation. The server **SHALL NOT** allow a filler system to call `$patient-view-all`, because it shows which fillers hold or held each order. A filler system that calls it gets `403 Forbidden`.

### Authorisation

A patient reference is not secret in the way that a group identifier is. The server **SHALL** authenticate the caller and **SHALL** return orders only when the caller is authorised for the patient. Otherwise it returns `401 Unauthorized` or `403 Forbidden`.

The server **SHALL** authenticate the client system, so that it can refuse a filler system. It **MAY** also refuse other client systems that it does not accept. This IG does not choose an authorisation scheme. SMART App Launch is one example.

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
