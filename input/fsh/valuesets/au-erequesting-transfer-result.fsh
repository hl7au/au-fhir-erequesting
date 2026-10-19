CodeSystem: AUeRequestingTransferResultCS
Id: au-erequesting-transfer-result
Title: "AU eRequesting Transfer Result"
Description: "Result codes returned by the AU eRequesting `$transfer` operation."
* ^url = "http://hl7.org.au/fhir/ereq/CodeSystem/au-erequesting-transfer-result"
* ^version = "1.0.0"
* ^status = #active
* ^experimental = false
* ^date = "2026-05-01"
* ^publisher = "HL7 Australia"
* ^caseSensitive = true
* ^content = #complete
* ^extension[http://hl7.org/fhir/StructureDefinition/structuredefinition-fmm].valueInteger = 1
* #ok "OK" "Transfer successful — every transferable TDR in scope was moved to the transferring organisation."
* #partial-transfer "Partial transfer" "Some, but not all, named TDRs were moved. The remaining named TDRs were ineligible (typically already in-progress, or cancelled by the placer) and stay with the original filler. A new fulfilment group Task is returned for the moved TDRs."
* #nothing-to-transfer "Nothing to transfer" "No TDRs in scope were eligible for transfer. Either every named TDR was ineligible, or (when no `requestIdentifier` was supplied) every TDR in the requisition was ineligible. No new fulfilment Task set is created."
* #placer-identifier-not-found "Placer identifier not found" "A `requestIdentifier` parameter did not match the placer identifier (`ServiceRequest.identifier:placer`) of any ServiceRequest within the requisition."
* #tdr-not-transferable "TDR not transferable" "A `requestIdentifier` parameter matched a Task Diagnostic Request that is not eligible for transfer because its current Task.status is `in-progress` or beyond. Returned only when every named TDR is in this state; mixed cases return `partial-transfer`."
* #fulfilment-active-elsewhere "Fulfilment is in-progress with another organisation" "The request is actively being fulfilled by a different organisation."
* #fulfilment-active "Fulfilment is in-progress with the provided organisation" "The provided organisation is already actively fulfilling the request. Applies when at least one Task in the provided organisation's fulfilment Task set has Task.status ∈ {in-progress, on-hold}."
* #already-fulfiller "Fulfilment is already assigned to the provided organisation" "The provided organisation has already been transferred the request but has not yet started fulfilment. Applies when every Task in the provided organisation's fulfilment Task set has Task.status ∈ {requested, received, accepted}."
* #fulfilment-cancelled "Fulfilment was cancelled" "The fulfilment has been cancelled."
* #requisition-not-found "Requisition not found" "No request matching the supplied identifier was found."
* #request-cancelled-placer "Request cancelled by the placer" "The placer cancelled the request: every ServiceRequest in scope has status `revoked`. No new fulfilment Task set is created, no group Task is returned, and the request and its Tasks do not change. Aligns with the AU eRequesting Task business status of the same name. Distinct from `fulfilment-cancelled`, where only the fulfilment was cancelled."
* #organisation-not-found "Organisation not found" "The referenced Organization could not be resolved."
* #transfer-in-progress "Transfer is already in progress" "A concurrent transfer attempt is already underway for this request."
* #fulfilment-completed "Fulfilment already completed" "All fulfilment tasks for this request have reached terminal states (typically completed); there is nothing actionable to transfer."
* #request-data-issue "Request data issue" "The request data has integrity or completeness issues that prevent transfer. Aligns with the AU eRequesting business-status concept of the same name."
* #transfer-not-permitted "Transfer not permitted" "Transfer of this request is disallowed by policy. For example, a request that is locked to a specific organisation, or where a patient instruction prohibits reassignment."

ValueSet: AUeRequestingTransferResult
Id: au-erequesting-transfer-result
Title: "AU eRequesting Transfer Result"
Description: "Result codes returned by the AU eRequesting `$transfer` operation."
* ^url = "http://hl7.org.au/fhir/ereq/ValueSet/au-erequesting-transfer-result"
* ^version = "1.0.0"
* ^status = #active
* ^experimental = false
* ^date = "2026-05-01"
* ^publisher = "HL7 Australia"
* ^extension[http://hl7.org/fhir/StructureDefinition/structuredefinition-fmm].valueInteger = 1
* include codes from system AUeRequestingTransferResultCS
