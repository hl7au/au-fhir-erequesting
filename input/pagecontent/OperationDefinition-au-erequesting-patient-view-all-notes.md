This operation lets a **patient-facing client**, such as a patient portal or a patient agent, view all diagnostic orders of a patient and their fulfilment. The caller supplies the Individual Healthcare Identifier (IHI) of the patient. The caller must be authorised for that IHI.

This operation is optional. A server **MAY** support it. A patient-facing client **MAY** use it when the server supports it. To view one order with its group identifier (barcode), a client uses [$patient-view](OperationDefinition-au-erequesting-patient-view.html), which every server supports. Both operations return a list of Bundles, one Bundle for each order, so a client reads both responses in the same way.

A filler booking system does not use this operation.

`$patient-view-all` is a working name.

### Parameters

| Direction | Name | Type | Card. | Description |
|-----------|------|------|-------|-------------|
| in | ihi | Identifier | 1..1 | The IHI of the patient. `system` **SHALL** be `http://ns.electronichealth.net.au/id/hi/ihi/1.0`. See [Patient matching](#patient-matching). |
| in | active | boolean | 0..1 | When `true`, orders that are not active are left out. When absent or `false`, all orders are returned. |
| out | bundle | Bundle | 0..* | One Bundle of type `collection` for each order of the patient. Returned only when `result` is `ok`. |
| out | result | Coding | 1..1 | Outcome of the view attempt, bound to the [Patient View All Result](ValueSet-au-erequesting-patient-view-all-result.html) value set. |
{: .table-bordered}

An order is **not active** when every ServiceRequest of the order has status `revoked`, `completed` or `entered-in-error`, or when the current fulfilment has at least one Task Diagnostic Request (other than those for a revoked ServiceRequest) and every such Task Diagnostic Request has status `completed`. All other orders are active. The Task statuses are part of the rule because the placer is not required to set `ServiceRequest.status` to `completed`.

### Patient matching

The server matches on the IHI only:

- The orders of the patient are the orders whose ServiceRequests have, as `ServiceRequest.subject`, a Patient with the supplied IHI in `Patient.identifier` (same `system` and `value`).
- One person can have more than one Patient resource on the server, for example because each order Bundle created a new Patient (see [Transaction Bundle Assembly](workflow.html#transaction-bundle-assembly)), or because each filler sent its own copy. All Patient resources with the same IHI belong to the same patient. The server does not compare name, birth date, gender or other identifiers.
- The server **SHALL** match only among the patients that the caller is authorised for. So the result never tells a caller whether some other person is known to the server.

**An order whose Patient has no IHI, or has a different IHI, is not returned.** For such an order, the patient uses [$patient-view](OperationDefinition-au-erequesting-patient-view.html) with the group identifier (barcode).

### Result codes

`result` is always returned. Its codes come from the [AU eRequesting Request Operation Result](CodeSystem-au-erequesting-request-operation-result.html) code system, which `$patient-view`, `$filler-view` and `$transfer` also use.

| Code | Display | Description |
|------|---------|-------------|
| ok | OK | At least one Patient with the supplied IHI was found. One `bundle` is returned for each order of the patient, possibly none. |
| patient-not-found | Patient not found | No Patient with the supplied IHI was found among the patients that the caller is authorised for. No `bundle` is returned. |
{: .table-bordered}

An order that the placer cancelled, or whose fulfilment is complete, is returned, unless `active` = `true` leaves it out.

#### Result code resolution order

The server **SHALL** evaluate the result in the following order and return the first that matches:

1. **Authentication** — return `401 Unauthorized` or `403 Forbidden` (HTTP, not a result code) before evaluating anything below, when the caller is not authenticated, or when the client system is a filler system or another system that the server refuses.
2. `patient-not-found` — no Patient with the supplied IHI among the patients that the caller is authorised for.
3. `ok` — one `bundle` for each order of the patient (from all Patient resources with the IHI), possibly none.

### bundle contents

Each `bundle` covers one order and has the same content as the `bundle` of [$patient-view](OperationDefinition-au-erequesting-patient-view.html#bundle-contents): the request resources, the Tasks of the current fulfilment, and the fulfilment history of the order. A client finds the history as described for [$patient-view](OperationDefinition-au-erequesting-patient-view.html#fulfilment-history).

### Who calls this operation

A patient-facing client calls this operation. The server **SHALL NOT** allow a filler system to call `$patient-view-all`, because it shows which fillers hold or held each order. A filler system that calls it gets `403 Forbidden`.

### Authorisation

An IHI is not secret in the way that a group identifier is. The server **SHALL** authenticate the caller, and **SHALL** return orders only for a patient that the caller is authorised for. Because the server matches only among those patients (see [Patient matching](#patient-matching)), a caller that supplies the IHI of another person gets `patient-not-found`.

The server **SHALL** authenticate the client system, so that it can refuse a filler system. It **MAY** also refuse other client systems that it does not accept. This IG does not choose an authorisation scheme. SMART App Launch is one example.

### Example request and response

```json
{
  "resourceType": "Parameters",
  "parameter": [
    { "name": "ihi", "valueIdentifier": {
      "system": "http://ns.electronichealth.net.au/id/hi/ihi/1.0",
      "value": "..."
    } },
    { "name": "active", "valueBoolean": true }
  ]
}
```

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
