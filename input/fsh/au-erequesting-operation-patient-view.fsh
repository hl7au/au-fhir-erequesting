Instance: au-erequesting-patient-view
InstanceOf: OperationDefinition
Title: "AU eRequesting Patient View"
Description: "Operation that allows a patient-facing client, such as a patient portal or patient agent, to view one diagnostic order and its fulfilment, based on the group identifier (typically a barcode). Possession of the group identifier authorises the call. It returns a list that holds one Bundle for the order, with the request resources, the Tasks of the current fulfilment, and the earlier group Tasks of the order with their filler organisations. To view all orders of a patient, a client uses the [patient-view-all](OperationDefinition-au-erequesting-patient-view-all.html) operation. A filler uses the [filler-view](OperationDefinition-au-erequesting-filler-view.html) operation instead. `patient-view` is a working name."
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
* description = "View one diagnostic order based on a scanned group identifier (typically a barcode). For patient-facing clients. Returns one Bundle for the order, with the request resources, the current fulfilment Tasks and the fulfilment history of the order."
* code = #patient-view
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
  * max = "*"
  * documentation = "One Bundle of type `collection` for the order, so at most one. The output has the same shape as for the patient-view-all operation. The Bundle holds the resources of the order (the ServiceRequests, CommunicationRequests and the resources they reference), the Tasks of the current fulfilment, and the earlier group Tasks of the order with the Organizations that own them. The resources conform to the same profiles as in the AU eRequesting Diagnostic Request Bundle. Returned only when `result` is `ok`."
  * type = #Bundle
* parameter[+]
  * name = #result
  * use = #out
  * min = 1
  * max = "1"
  * documentation = "The outcome of the view attempt: `ok`, or `requisition-not-found` when no order matches the supplied identifier. Authentication and authorisation failures are returned as HTTP `401` or `403`."
  * type = #Coding
  * binding.strength = #required
  * binding.valueSet = "http://hl7.org.au/fhir/ereq/ValueSet/au-erequesting-patient-view-result"
