Instance: au-erequesting-patient-view
InstanceOf: OperationDefinition
Title: "AU eRequesting Patient View"
Description: "Operation that allows a patient-facing client, such as a patient portal or patient agent, to view diagnostic orders and their fulfilment, based on a group identifier (typically a barcode), on a patient, or on both. It returns a list of Bundles, one Bundle for each order. Each Bundle holds the request resources, the Tasks of the current fulfilment, and the earlier group Tasks of the order with their filler organisations. A filler uses the [filler-view](OperationDefinition-au-erequesting-filler-view.html) operation instead. `patient-view` is a working name."
Usage: #definition
* extension[http://hl7.org/fhir/StructureDefinition/structuredefinition-fmm].valueInteger = 0
* url = "http://hl7.org.au/fhir/ereq/OperationDefinition/au-erequesting-patient-view"
* name = "AUeRequestingPatientView"
* title = "AU eRequesting Patient View"
* status = #active
* kind = #operation
* affectsState = false
* date = "2026-05-01"
* publisher = "HL7 Australia"
* description = "View diagnostic orders based on a scanned group identifier (typically a barcode), on a patient, or on both. For patient-facing clients. Returns one Bundle for each order, with the request resources, the current fulfilment Tasks and the fulfilment history of the order."
* code = #patient-view
* resource = #Task
* system = false
* type = true
* instance = false
* parameter[+]
  * name = #requisition
  * use = #in
  * min = 0
  * max = "1"
  * documentation = "The group identifier for the order, typically the barcode. The caller supplies `requisition`, `patient`, or both."
  * type = #Identifier
* parameter[+]
  * name = #patient
  * use = #in
  * min = 0
  * max = "1"
  * documentation = "The patient whose orders are returned. The caller supplies `requisition`, `patient`, or both. When both are supplied, the order is returned only if it is for this patient."
  * type = #Reference
  * targetProfile = "http://hl7.org.au/fhir/ereq/StructureDefinition/au-erequesting-patient"
* parameter[+]
  * name = #active
  * use = #in
  * min = 0
  * max = "1"
  * documentation = "When `true`, orders that are not active are left out. Used with `patient`. When absent or `false`, all orders are returned."
  * type = #boolean
* parameter[+]
  * name = #bundle
  * use = #out
  * min = 0
  * max = "*"
  * documentation = "One Bundle of type `collection` for each order. Each Bundle holds the resources of the order (the ServiceRequests, CommunicationRequests and the resources they reference), the Tasks of the current fulfilment, and the earlier group Tasks of the order with the Organizations that own them. The resources conform to the same profiles as in the AU eRequesting Diagnostic Request Bundle. Returned only when `result` is `ok`."
  * type = #Bundle
* parameter[+]
  * name = #result
  * use = #out
  * min = 1
  * max = "1"
  * documentation = "The outcome of the view attempt: `ok`, or `requisition-not-found` when `requisition` is supplied and no order matches it. Authentication and authorisation failures are returned as HTTP `401` or `403`."
  * type = #Coding
  * binding.strength = #required
  * binding.valueSet = "http://hl7.org.au/fhir/ereq/ValueSet/au-erequesting-patient-view-result"
