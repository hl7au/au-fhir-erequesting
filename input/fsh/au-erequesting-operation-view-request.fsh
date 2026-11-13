Instance: au-erequesting-view-request
InstanceOf: OperationDefinition
Title: "AU eRequesting View Diagnostic Request"
Description: "Operation that allows a service-provider (filler) booking system to view the request side of a diagnostic order based on a group identifier (typically a barcode), to judge whether it can perform the requested services before it takes over fulfilment with the [transfer](OperationDefinition-au-erequesting-transfer.html) operation. It returns the request resources only, with no Tasks, so a filler does not learn which other filler holds the order. It is refused when another organisation has started or completed work on the order. A patient-facing client uses the [view-order](OperationDefinition-au-erequesting-view-order.html) operation instead. `view-request` is a working name."
Usage: #definition
* extension[http://hl7.org/fhir/StructureDefinition/structuredefinition-fmm].valueInteger = 0
* url = "http://hl7.org.au/fhir/ereq/OperationDefinition/au-erequesting-view-request"
* name = "AUeRequestingViewRequest"
* title = "AU eRequesting View Diagnostic Request"
* status = #active
* kind = #operation
* affectsState = false
* date = "2026-05-01"
* publisher = "HL7 Australia"
* description = "View the request side of a diagnostic order based on a scanned group identifier (typically a barcode). For filler booking systems. Returns the request resources only, with no Tasks."
* code = #view-request
* resource = #Task
* system = false
* type = true
* instance = false
* parameter[+]
  * name = #requisition
  * use = #in
  * min = 1
  * max = "1"
  * documentation = "The group identifier for the order, typically the barcode."
  * type = #Identifier
* parameter[+]
  * name = #bundle
  * use = #out
  * min = 0
  * max = "1"
  * documentation = "A Bundle of type `collection` that holds the request resources of the order: the ServiceRequests, CommunicationRequests and the resources they reference. It holds no Tasks. The resources conform to the same profiles as in the AU eRequesting Diagnostic Request Bundle. Returned only when `result` is `ok`."
  * type = #Bundle
* parameter[+]
  * name = #result
  * use = #out
  * min = 1
  * max = "1"
  * documentation = "The outcome of the view attempt: `ok`; `requisition-not-found` when no order matches the supplied identifier; `fulfilment-active-elsewhere` or `fulfilment-completed` when another organisation holds the current fulfilment and has started or completed work. Authentication and authorisation failures are returned as HTTP `401` or `403`."
  * type = #Coding
  * binding.strength = #required
  * binding.valueSet = "http://hl7.org.au/fhir/ereq/ValueSet/au-erequesting-view-request-result"
