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
* ^extension[http://hl7.org/fhir/StructureDefinition/structuredefinition-fmm].valueInteger = 0
* #ok "OK" "Transfer successful. The whole fulfilment was moved to the transferring organisation and a new fulfilment Task set was created."
* #already-fulfiller "Fulfilment is already assigned to the provided organisation" "The provided organisation already holds the current fulfilment and has not started work: every Task Diagnostic Request in it, other than those for a revoked ServiceRequest, has Task.status requested, received or accepted. Nothing changes. The existing group Task is returned."
* #fulfilment-active "Fulfilment is in-progress with the provided organisation" "The provided organisation holds the current fulfilment and at least one Task Diagnostic Request in it has Task.status in-progress or on-hold. Nothing changes. The existing group Task is returned."
* #fulfilment-active-elsewhere "Fulfilment is in-progress with another organisation" "Another organisation holds the current fulfilment and at least one Task Diagnostic Request in it has Task.status in-progress or on-hold. Nothing changes."
* #fulfilment-completed "Fulfilment already completed" "At least one Task Diagnostic Request in the current fulfilment has Task.status completed, and none is in-progress or on-hold. Nothing changes."
* #fulfilment-cancelled "Fulfilment was cancelled" "At least one Task Diagnostic Request in the current fulfilment, for a ServiceRequest that is not revoked, has Task.status cancelled. Nothing changes. Distinct from `request-cancelled-placer`, where the placer cancelled the request itself."
* #request-cancelled-placer "Request cancelled by the placer" "The placer cancelled the request: every ServiceRequest in the requisition has status `revoked`. No new fulfilment Task set is created, no group Task is returned, and the request and its Tasks do not change. Aligns with the AU eRequesting Task business status of the same name."
* #requisition-not-found "Requisition not found" "No request matching the supplied identifier was found."
* #organisation-not-found "Organisation not found" "The referenced Organization could not be resolved."
* #request-data-issue "Request data issue" "The request data has integrity or completeness issues that prevent transfer. Aligns with the AU eRequesting business-status concept of the same name."
* #transfer-not-permitted "Transfer not permitted" "Transfer of this request is disallowed by policy. For example, a request that is locked to a specific organisation, or where a patient instruction prohibits reassignment."
* #transfer-in-progress "Transfer is already in progress" "A concurrent transfer attempt is already underway for this request."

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
* ^extension[http://hl7.org/fhir/StructureDefinition/structuredefinition-fmm].valueInteger = 0
* include codes from system AUeRequestingTransferResultCS
