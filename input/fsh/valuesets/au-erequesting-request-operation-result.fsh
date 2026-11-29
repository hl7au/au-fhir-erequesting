CodeSystem: AUeRequestingRequestOperationResultCS
Id: au-erequesting-request-operation-result
Title: "AU eRequesting Request Operation Result"
Description: "Result codes returned by the AU eRequesting `$transfer`, `$patient-view`, `$patient-view-all` and `$filler-view` operations. Each operation binds its `result` output parameter to a value set that selects the codes it uses. The notes page of each operation says when the operation returns each code."
* ^url = "http://hl7.org.au/fhir/ereq/CodeSystem/au-erequesting-request-operation-result"
* ^version = "1.0.0"
* ^status = #active
* ^experimental = false
* ^date = "2026-05-01"
* ^publisher = "HL7 Australia"
* ^extension[http://hl7.org/fhir/StructureDefinition/structuredefinition-fmm].valueInteger = 0
* ^caseSensitive = true
* ^content = #complete
* #ok "OK" "The operation succeeded. For `$transfer`, the whole fulfilment was moved to the transferring organisation and a new fulfilment Task set was created. For `$filler-view`, the order was found and its request resources are returned. For `$patient-view`, the order was found and one Bundle is returned for it. For `$patient-view-all`, one patient matched the supplied details and one Bundle is returned for each order of the patient, possibly none."
* #already-fulfiller "Fulfilment is already assigned to the provided organisation" "The provided organisation already holds the current fulfilment, whether or not it has started work. Applies when it holds the current fulfilment and either at least one Task Diagnostic Request in it has Task.status in-progress or on-hold, or every Task Diagnostic Request in it, other than those for a revoked ServiceRequest, has Task.status requested, received or accepted. Nothing changes. The existing group Task is returned."
* #fulfilment-active-elsewhere "Fulfilment is in-progress with another organisation" "Another organisation holds the current fulfilment and at least one Task Diagnostic Request in it has Task.status in-progress or on-hold. Nothing changes. For `$transfer`, another organisation is one that is not the provided organisation. `$filler-view` returns this code to every caller, because it does not know which organisation the caller represents."
* #fulfilment-completed "Fulfilment already completed" "At least one Task Diagnostic Request in the current fulfilment has Task.status completed, and none is in-progress or on-hold. Nothing changes. `$transfer` and `$filler-view` return this code whoever holds the fulfilment."
* #request-cancelled-placer "Request cancelled by the placer" "The placer cancelled the request: every ServiceRequest in the requisition has status `revoked`. No new fulfilment Task set is created, no group Task is returned, and the request and its Tasks do not change. Aligns with the AU eRequesting Task business status of the same name."
* #request-data-issue "Request data issue" "The request must be corrected by the placer before it can be transferred. Applies when a Task Diagnostic Request in the current fulfilment has Task.status rejected with Task.businessStatus `request-data-issue`, or has Task.status cancelled while its ServiceRequest is not revoked. Nothing changes. Aligns with the AU eRequesting Task business status of the same name."
* #requisition-not-found "Requisition not found" "No request matching the supplied identifier was found."
* #organisation-not-found "Organisation not found" "The referenced Organization could not be resolved."
* #patient-not-found "Patient not found" "No patient matches the supplied Patient details. For `$patient-view-all`, the server matches only among the patients that the caller is authorised for."
* #patient-not-unique "Patient not unique" "The supplied Patient details match Patient resources that the server cannot reconcile into one person. The caller must supply more details. For `$patient-view-all`, the server matches only among the patients that the caller is authorised for."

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

ValueSet: AUeRequestingPatientViewResult
Id: au-erequesting-patient-view-result
Title: "AU eRequesting Patient View Result"
Description: "Result codes returned by the AU eRequesting `$patient-view` operation."
* ^url = "http://hl7.org.au/fhir/ereq/ValueSet/au-erequesting-patient-view-result"
* ^version = "1.0.0"
* ^status = #active
* ^experimental = false
* ^date = "2026-05-01"
* ^publisher = "HL7 Australia"
* ^extension[http://hl7.org/fhir/StructureDefinition/structuredefinition-fmm].valueInteger = 0
* AUeRequestingRequestOperationResultCS#ok
* AUeRequestingRequestOperationResultCS#requisition-not-found

ValueSet: AUeRequestingFillerViewResult
Id: au-erequesting-filler-view-result
Title: "AU eRequesting Filler View Result"
Description: "Result codes returned by the AU eRequesting `$filler-view` operation."
* ^url = "http://hl7.org.au/fhir/ereq/ValueSet/au-erequesting-filler-view-result"
* ^version = "1.0.0"
* ^status = #active
* ^experimental = false
* ^date = "2026-05-01"
* ^publisher = "HL7 Australia"
* ^extension[http://hl7.org/fhir/StructureDefinition/structuredefinition-fmm].valueInteger = 0
* AUeRequestingRequestOperationResultCS#ok
* AUeRequestingRequestOperationResultCS#requisition-not-found
* AUeRequestingRequestOperationResultCS#fulfilment-active-elsewhere
* AUeRequestingRequestOperationResultCS#fulfilment-completed

ValueSet: AUeRequestingPatientViewAllResult
Id: au-erequesting-patient-view-all-result
Title: "AU eRequesting Patient View All Result"
Description: "Result codes returned by the AU eRequesting `$patient-view-all` operation."
* ^url = "http://hl7.org.au/fhir/ereq/ValueSet/au-erequesting-patient-view-all-result"
* ^version = "1.0.0"
* ^status = #active
* ^experimental = false
* ^date = "2026-05-01"
* ^publisher = "HL7 Australia"
* ^extension[http://hl7.org/fhir/StructureDefinition/structuredefinition-fmm].valueInteger = 0
* AUeRequestingRequestOperationResultCS#ok
* AUeRequestingRequestOperationResultCS#patient-not-found
* AUeRequestingRequestOperationResultCS#patient-not-unique
