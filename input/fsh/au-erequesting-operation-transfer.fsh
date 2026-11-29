Instance: au-erequesting-transfer
InstanceOf: OperationDefinition
Title: "AU eRequesting Transfer Diagnostic Request"
Description: """Operation that allows a service-provider organisation to transfer fulfilment of a diagnostic request to itself, based on a scanned group identifier (typically a barcode). The placer's original request is preserved. Transfer moves the **whole** fulfilment: it creates a new fulfilment Task set from the placer's order (a Task Group plus its Task Diagnostic Requests and Task Communication Requests) assigned to the transferring organisation, in `requested` status with `businessStatus = transferred-request` and the tag `request-transferred`. The prior fulfilment is cancelled with `businessStatus = request-transferred` so that the previous filler can recognise the cancellation. Only one fulfilment is active for a request at any time.

A request is eligible for transfer when every Task Diagnostic Request in its current fulfilment, other than those for a ServiceRequest with status `revoked`, has a status of `requested`, `received`, `accepted`, `rejected`, or `failed`, and none is `rejected` with `businessStatus = request-data-issue`. `requested` includes the unassigned flow, where no filler holds the request yet. If any Task Diagnostic Request has entered `in-progress` or a later state, nothing is transferred. ServiceRequests with status `revoked` (cancelled by the placer) are left out of the new fulfilment. The same rule applies to both pathology and imaging requests.

The operation returns a result Coding describing the outcome and, where applicable, a reference to the group Task."""
Usage: #definition
* extension[http://hl7.org/fhir/StructureDefinition/structuredefinition-fmm].valueInteger = 0
* url = "http://hl7.org.au/fhir/ereq/OperationDefinition/au-erequesting-transfer"
* name = "AUeRequestingTransfer"
* title = "AU eRequesting Transfer Diagnostic Request"
* status = #active
* kind = #operation
* date = "2026-05-01"
* publisher = "HL7 Australia"
* description = "Transfer the whole fulfilment of a diagnostic request to a new service-provider organisation. Returns a Coding describing the outcome and, where applicable, a reference to the group Task."
* code = #transfer
* resource = #Task
* system = false
* type = true
* instance = false
* parameter[+]
  * name = #requisition
  * use = #in
  * min = 1
  * max = "1"
  * documentation = "The group identifier for the request, typically the barcode."
  * type = #Identifier
* parameter[+]
  * name = #organization
  * use = #in
  * min = 1
  * max = "1"
  * documentation = "Reference to the AU eRequesting Organization that will assume fulfilment of the request."
  * type = #Reference
  * targetProfile = "http://hl7.org.au/fhir/ereq/StructureDefinition/au-erequesting-organization"
* parameter[+]
  * name = #groupTask
  * use = #out
  * min = 0
  * max = "1"
  * documentation = "Reference to a fulfilment group Task that conforms to AU eRequesting Task Group. For result code `ok`, the new group Task assigned to the transferring organisation. For result code `already-fulfiller`, the existing group Task of the provided organisation. Absent for all other result codes."
  * type = #Reference
  * targetProfile = "http://hl7.org.au/fhir/ereq/StructureDefinition/au-erequesting-task-group"
* parameter[+]
  * name = #result
  * use = #out
  * min = 1
  * max = "1"
  * documentation = "The outcome of the transfer attempt."
  * type = #Coding
  * binding.strength = #required
  * binding.valueSet = "http://hl7.org.au/fhir/ereq/ValueSet/au-erequesting-transfer-result"
