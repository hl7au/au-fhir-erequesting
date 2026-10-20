CodeSystem: AUeRequestingRequestOperationResultCS
Id: au-erequesting-request-operation-result
Title: "AU eRequesting Request Operation Result"
Description: "Result codes returned by the AU eRequesting `$transfer` and `$view` operations. Each operation binds its `result` output parameter to a value set that selects the codes it uses."
* ^url = "http://hl7.org.au/fhir/ereq/CodeSystem/au-erequesting-request-operation-result"
* ^version = "1.0.0"
* ^status = #active
* ^experimental = false
* ^date = "2026-05-01"
* ^publisher = "HL7 Australia"
* ^extension[http://hl7.org/fhir/StructureDefinition/structuredefinition-fmm].valueInteger = 0
* ^caseSensitive = true
* ^content = #complete
* #ok "OK" "The operation succeeded. For `$transfer`, the whole fulfilment was moved to the transferring organisation and a new fulfilment Task set was created. For `$view`, the request resources and its fulfilment history are returned."
* #already-fulfiller "Fulfilment is already assigned to the provided organisation" "The provided organisation already holds the current fulfilment, whether or not it has started work. Applies when it holds the current fulfilment and either at least one Task Diagnostic Request in it has Task.status in-progress or on-hold, or every Task Diagnostic Request in it, other than those for a revoked ServiceRequest, has Task.status requested, received or accepted. Nothing changes. The existing group Task is returned."
* #fulfilment-active-elsewhere "Fulfilment is in-progress with another organisation" "Another organisation holds the current fulfilment and at least one Task Diagnostic Request in it has Task.status in-progress or on-hold. Nothing changes."
* #fulfilment-completed "Fulfilment already completed" "At least one Task Diagnostic Request in the current fulfilment has Task.status completed, and none is in-progress or on-hold. Nothing changes."
* #request-cancelled-placer "Request cancelled by the placer" "The placer cancelled the request: every ServiceRequest in the requisition has status `revoked`. No new fulfilment Task set is created, no group Task is returned, and the request and its Tasks do not change. Aligns with the AU eRequesting Task business status of the same name."
* #request-data-issue "Request data issue" "The request must be corrected by the placer before it can be transferred. Applies when a Task Diagnostic Request in the current fulfilment has Task.status rejected with Task.businessStatus `request-data-issue`, or has Task.status cancelled while its ServiceRequest is not revoked. Nothing changes. Aligns with the AU eRequesting Task business status of the same name."
* #requisition-not-found "Requisition not found" "No request matching the supplied identifier was found."
* #organisation-not-found "Organisation not found" "The referenced Organization could not be resolved."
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
* AUeRequestingRequestOperationResultCS#ok
* AUeRequestingRequestOperationResultCS#already-fulfiller
* AUeRequestingRequestOperationResultCS#fulfilment-active-elsewhere
* AUeRequestingRequestOperationResultCS#fulfilment-completed
* AUeRequestingRequestOperationResultCS#request-cancelled-placer
* AUeRequestingRequestOperationResultCS#request-data-issue
* AUeRequestingRequestOperationResultCS#requisition-not-found
* AUeRequestingRequestOperationResultCS#organisation-not-found
* AUeRequestingRequestOperationResultCS#transfer-in-progress

ValueSet: AUeRequestingViewResult
Id: au-erequesting-view-result
Title: "AU eRequesting View Result"
Description: "Result codes returned by the AU eRequesting `$view` operation."
* ^url = "http://hl7.org.au/fhir/ereq/ValueSet/au-erequesting-view-result"
* ^version = "1.0.0"
* ^status = #active
* ^experimental = false
* ^date = "2026-05-01"
* ^publisher = "HL7 Australia"
* ^extension[http://hl7.org/fhir/StructureDefinition/structuredefinition-fmm].valueInteger = 0
* AUeRequestingRequestOperationResultCS#ok
* AUeRequestingRequestOperationResultCS#requisition-not-found
