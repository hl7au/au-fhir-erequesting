This operation is intended for use by patient-facing portals, where a patient has been issued a token (group identifier / barcode) for a diagnostic request. Service-provider booking systems may use a similar interaction; transfer of fulfilment to a particular service uses the [$transfer](OperationDefinition-au-erequesting-transfer.html) operation.

### Parameters

| Direction | Name | Type | Card. | Description |
|-----------|------|------|-------|-------------|
| in | requisition | Identifier | 1..1 | The group identifier for the request, typically the barcode. |
| out | error | string | 0..1 | Error message if the request could not be viewed. Mutually exclusive with `bundle` and `providerHistory`. |
| out | bundle | Bundle ([AU eRequesting Diagnostic Request Bundle](StructureDefinition-au-erequesting-bundle-diagnosticrequest.html)) | 0..1 | The diagnostic request bundle. Returned on success. |
| out | providerHistory | (part) | 0..1 | Fulfilment history grouped by filler organisation. Returned on success. |
{: .table-bordered}

`bundle` and `providerHistory` are returned together on success. `error` is returned instead when the request cannot be found or accessed — it is mutually exclusive with the success outputs.

### providerHistory structure

| Part | Sub-part | Type | Card. | Description |
|------|----------|------|-------|-------------|
| providerHistory | organizationTaskGroup | (part) | 1..* | One entry per filler organisation. |
| &nbsp;&nbsp;↳ organizationTaskGroup | organizationName | string | 1..1 | Display name of the filler organisation. |
| &nbsp;&nbsp;↳ organizationTaskGroup | groupTask | Task ([AU eRequesting Task Group](StructureDefinition-au-erequesting-task-group.html)) | 1..1 | The group Task assigned to this filler. |
{: .table-bordered}

### Authentication and authorisation

The server **SHALL** enforce authentication and authorisation before processing this operation. Callers that are not authenticated or not authorised to view a particular request **SHALL** receive `401 Unauthorized` or `403 Forbidden` respectively.

### Example response shape

```json
{
  "resourceType": "Parameters",
  "parameter": [
    { "name": "bundle", "resource": { "resourceType": "Bundle", "type": "transaction", "...": "..." } },
    { "name": "providerHistory", "part": [
      { "name": "organizationTaskGroup", "part": [
        { "name": "organizationName", "valueString": "Kioma Pathology" },
        { "name": "groupTask", "resource": { "resourceType": "Task", "...": "..." } }
      ] }
    ] }
  ]
}
```
