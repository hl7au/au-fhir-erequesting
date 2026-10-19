This operation lets a client view a diagnostic request and its fulfilment history, based on the group identifier (typically a barcode). It is intended for two kinds of caller:

- **Patient-facing portals**, where a patient has been issued a token (group identifier / barcode) for a diagnostic request.
- **Service-provider (filler) booking systems**, which look at a request before the filler claims it. To take over fulfilment, the filler then uses the [$transfer](OperationDefinition-au-erequesting-transfer.html) operation.

### Parameters

| Direction | Name | Type | Card. | Description |
|-----------|------|------|-------|-------------|
| in | requisition | Identifier | 1..1 | The group identifier for the request, typically the barcode. |
| out | error | string | 0..1 | Error message if the request could not be viewed. Mutually exclusive with `bundle` and `providerHistory`. |
| out | bundle | Bundle | 0..1 | A Bundle of type `collection` that holds the resources of the request and the Tasks of the current fulfilment. Returned on success. |
| out | providerHistory | (part) | 0..1 | Fulfilment history grouped by filler organisation. Returned on success. |
{: .table-bordered}

`bundle` and `providerHistory` are returned together on success. `error` is returned instead when the request cannot be found or accessed — it is mutually exclusive with the success outputs.

### bundle contents

The `bundle` is a read result, not a submission, so it does not conform to the [AU eRequesting Diagnostic Request Bundle](StructureDefinition-au-erequesting-bundle-diagnosticrequest.html) profile: that profile defines the `transaction` Bundle that a placer submits. The `bundle` has `Bundle.type` = `collection` and holds:

- the ServiceRequests and CommunicationRequests of the request, and the resources they reference (for example the Patient, the requesting PractitionerRole and its Practitioner and Organization);
- the Tasks of the current fulfilment: the group Task, and its Task Diagnostic Requests and Task Communication Requests.

These resources conform to the same AU eRequesting profiles as in the submitted Bundle. Because the server has stored them, each entry has a server `fullUrl` and resource `id`.

### providerHistory structure

| Part | Sub-part | Type | Card. | Description |
|------|----------|------|-------|-------------|
| providerHistory | organizationTaskGroup | (part) | 0..* | One entry per filler organisation that holds or has held a fulfilment. A fulfilment with no owner (an unassigned request) is not listed. |
| &nbsp;&nbsp;↳ organizationTaskGroup | organizationName | string | 1..1 | Display name of the filler organisation. |
| &nbsp;&nbsp;↳ organizationTaskGroup | groupTask | Task ([AU eRequesting Task Group](StructureDefinition-au-erequesting-task-group.html)) | 1..1 | The group Task assigned to this filler. |
| providerHistory | otherFulfilment | boolean | 0..1 | For a filler caller only: `true` when the request has fulfilments held by other organisations that are not shown. |
{: .table-bordered}

### What a filler caller sees

The original filler and an alternative filler do not learn each other's identity. When the caller is a filler organisation:

- `providerHistory` lists only the fulfilments held by that filler, and `otherFulfilment` is `true` if the request has fulfilments held by other organisations;
- `bundle` leaves out the Tasks of fulfilments held by other organisations, because `Task.owner` names the organisation.

A patient-facing caller sees every fulfilment of the request. The server decides which kind of caller it is from the caller's authorisation.

### Authentication and authorisation

The server **SHALL** enforce authentication and authorisation before processing this operation. Callers that are not authenticated or not authorised to view a particular request **SHALL** receive `401 Unauthorized` or `403 Forbidden` respectively.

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
    ] }
  ]
}
```
