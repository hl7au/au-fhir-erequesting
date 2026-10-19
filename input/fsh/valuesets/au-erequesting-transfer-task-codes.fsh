CodeSystem: AUeRequestingTransferTaskCodes
Id: au-erequesting-transfer-task-codes
Title: "AU eRequesting Transfer Task Codes"
Description: "Supplemental Task tag and businessStatus codes used to support the AU eRequesting `$transfer` operation, including a code describing why a filler may decline a request."
* ^url = "http://hl7.org.au/fhir/ereq/CodeSystem/au-erequesting-transfer-task-codes"
* ^version = "1.0.0"
* ^status = #active
* ^experimental = false
* ^date = "2026-05-01"
* ^publisher = "HL7 Australia"
* ^caseSensitive = true
* ^content = #complete
* ^extension[http://hl7.org/fhir/StructureDefinition/structuredefinition-fmm].valueInteger = 0
* #request-transferred "Request transferred" "A diagnostic request fulfilment task that was created or superseded by the AU eRequesting `$transfer` operation. Used both as a Task.meta.tag (persistent across resource versions, applied to both the new fulfilment Task set and the previous fulfilment Task set so the lineage of a transferred request can be traced) and as a Task.businessStatus on the new fulfilment Task set while it is in `requested` status."
* #service-not-available "Service not available at this filler" "Used as a Task.businessStatus on a Task whose status is `rejected` (the filler declined before accepting) or `failed` (the filler could not complete work it had started). Signals a capability gap at the current filler — the service requested cannot be performed here, but may be performed by another filler if the patient presents the request elsewhere. Distinct from `request-data-issue` (which signals data the placer must correct)."
