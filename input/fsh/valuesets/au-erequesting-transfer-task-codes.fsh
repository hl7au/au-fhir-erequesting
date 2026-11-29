CodeSystem: AUeRequestingTransferTaskCodes
Id: au-erequesting-transfer-task-codes
Title: "AU eRequesting Transfer Task Codes"
Description: "Supplemental Task tag and businessStatus codes used to support the AU eRequesting `$transfer` operation, including a code for a request that the placer directs to a filler and a code describing why a filler may decline a request."
* ^url = "http://hl7.org.au/fhir/ereq/CodeSystem/au-erequesting-transfer-task-codes"
* ^version = "1.0.0"
* ^status = #active
* ^experimental = false
* ^date = "2026-05-01"
* ^publisher = "HL7 Australia"
* ^caseSensitive = true
* ^content = #complete
* ^extension[http://hl7.org/fhir/StructureDefinition/structuredefinition-fmm].valueInteger = 0
* #request-transferred "Request transferred" "A diagnostic request fulfilment task in a fulfilment Task set that the AU eRequesting `$transfer` operation created or cancelled. Used as a Task.meta.tag (persistent across resource versions) on both the new fulfilment Task set and the previous fulfilment Task set, so the lineage of a transferred request can be traced. Also used as a Task.businessStatus on a Task in the previous fulfilment Task set that the `$transfer` operation set to `cancelled`. For this use it replaces `request-claimed` from the AU eRequesting Task Business Status code system."
* #transferred-request "Transferred request" "Used as a Task.businessStatus on a Task in the new fulfilment Task set that the AU eRequesting `$transfer` operation created, while the Task has status `requested`."
* #directed-request "Directed request" "Used as a Task.businessStatus by the placer on a Task with status `requested`, when the placer directs the request to a named filler."
* #service-not-available "Service not available at this filler" "Used as a Task.businessStatus on a Task whose status is `rejected` (the filler declined before accepting) or `failed` (the filler could not complete work it had started). Signals a capability gap at the current filler — the service requested cannot be performed here, but may be performed by another filler if the patient presents the request elsewhere. Distinct from `request-data-issue` (which signals data the placer must correct)."
