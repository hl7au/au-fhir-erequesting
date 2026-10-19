Instance: au-erequesting-transfer
InstanceOf: OperationDefinition
Title: "AU eRequesting Transfer Diagnostic Request"
Description: """Operation that allows a service-provider organisation to transfer fulfilment of a diagnostic request to itself, based on a scanned group identifier (typically a barcode). The placer's original request is preserved; transfer creates a new fulfilment Task set (Task Group + Task Diagnostic Requests) assigned to the transferring organisation, in `requested` status with `businessStatus = request-transferred` and a tag set to the same value. The original fulfilment Task is moved to `cancelled` status with `businessStatus = request-claimed` so that the previous filler can recognise the cancellation.

Transfer eligibility is evaluated per Task Diagnostic Request (TDR), not per requisition. A TDR is transferable when its current fulfilment Task is in one of: `requested`, `rejected`, `failed`, `received`, or `accepted`. `requested` includes the unassigned flow, where no filler holds the request yet. A TDR that has entered `in-progress` (or any subsequent state) is locked to its current filler and cannot be transferred. A TDR whose ServiceRequest has status `revoked` (cancelled by the placer) cannot be transferred. The same rule applies to both pathology and imaging bundles.

If `requestIdentifier` is absent the operation transfers every eligible TDR in the requisition. If `requestIdentifier` is present the operation transfers only the named TDRs that are also eligible. When some-but-not-all named TDRs move, the result is `partial-transfer`; when none move, the result is `nothing-to-transfer`. The original group Task may remain active, holding any TDRs that stayed with the original filler.

The operation returns a result Coding describing the outcome and (on success or partial success) a reference to the new group Task."""
Usage: #definition
* url = "http://hl7.org.au/fhir/ereq/OperationDefinition/au-erequesting-transfer"
* name = "AUeRequestingTransfer"
* title = "AU eRequesting Transfer Diagnostic Request"
* status = #active
* kind = #operation
* date = "2026-05-01"
* publisher = "HL7 Australia"
* description = "Transfer fulfilment of a diagnostic request to a new service-provider organisation. Returns a Coding describing the outcome and (on success) a reference to the new group Task."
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
  * name = #requestIdentifier
  * use = #in
  * min = 0
  * max = "*"
  * documentation = "Optional placer per-test identifier(s) that name the ServiceRequests within the requisition to transfer. Each value is the placer identifier of a ServiceRequest (the slice `ServiceRequest.identifier:placer`, type PLAC, AU Local Order Identifier), with `system` and `value` populated. Servers SHALL match each value against `ServiceRequest.identifier:placer` (`system` and `value`) within the requisition. Callers use identifiers, not references, because they typically hold the printed form or barcode, not the server's resources. Applies symmetrically to pathology and imaging bundles — a patient may legitimately move part of any order between fillers (for example after a filler has accepted some items and declined others with `service-not-available`, or between specialised pathology labs). If absent, every transferable TDR in the requisition is moved. Eligibility is evaluated per TDR (transferable: `rejected`, `failed`, `received`, `accepted`; locked from `in-progress` onward); ineligible named TDRs are reported via `tdr-not-transferable` or, when mixed with eligible ones, `partial-transfer`."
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
  * documentation = "Reference to the new fulfilment group Task assigned to the transferring organisation. Conforms to AU eRequesting Task Group. Returned for result codes `ok`, `partial-transfer`, `fulfilment-active`, and `already-fulfiller`."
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
