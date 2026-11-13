Instance: au-erequesting-view-order
InstanceOf: OperationDefinition
Title: "AU eRequesting View Diagnostic Order"
Description: "Operation that allows a patient-facing client, such as a patient portal or patient agent, to view a diagnostic order and its fulfilment history based on a group identifier (typically a barcode). It returns the request resources, the Tasks of the current fulfilment, and every filler that has held the order. A filler uses the [view-request](OperationDefinition-au-erequesting-view-request.html) operation instead. `view-order` is a working name."
Usage: #definition
* extension[http://hl7.org/fhir/StructureDefinition/structuredefinition-fmm].valueInteger = 0
* url = "http://hl7.org.au/fhir/ereq/OperationDefinition/au-erequesting-view-order"
* name = "AUeRequestingViewOrder"
* title = "AU eRequesting View Diagnostic Order"
* status = #active
* kind = #operation
* affectsState = false
* date = "2026-05-01"
* publisher = "HL7 Australia"
* description = "View a diagnostic order based on a scanned group identifier (typically a barcode). For patient-facing clients. Returns the request resources, the current fulfilment Tasks and a fulfilment history grouped by filler organisation."
* code = #view-order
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
  * documentation = "A Bundle of type `collection` that holds the resources of the order (the ServiceRequests, CommunicationRequests and the resources they reference) and the Tasks of the current fulfilment. The resources conform to the same profiles as in the AU eRequesting Diagnostic Request Bundle. Returned only when `result` is `ok`."
  * type = #Bundle
* parameter[+]
  * name = #providerHistory
  * use = #out
  * min = 0
  * max = "1"
  * documentation = "Fulfilment history of this order, grouped by filler organisation: every filler that holds or has held a fulfilment of the order. Returned only when `result` is `ok`."
  * part[+]
    * name = #organizationTaskGroup
    * use = #out
    * min = 0
    * max = "*"
    * documentation = "One filler organisation and its group Task. A fulfilment with no owner (an unassigned order) is not listed."
    * part[+]
      * name = #organizationName
      * use = #out
      * min = 1
      * max = "1"
      * documentation = "Display name of the filler organisation."
      * type = #string
    * part[+]
      * name = #groupTask
      * use = #out
      * min = 1
      * max = "1"
      * documentation = "Group Task for this filler. Conforms to AU eRequesting Task Group."
      * type = #Task
      * targetProfile = "http://hl7.org.au/fhir/ereq/StructureDefinition/au-erequesting-task-group"
* parameter[+]
  * name = #result
  * use = #out
  * min = 1
  * max = "1"
  * documentation = "The outcome of the view attempt: `ok`, or `requisition-not-found` when no order matches the supplied identifier. Authentication and authorisation failures are returned as HTTP `401` or `403`."
  * type = #Coding
  * binding.strength = #required
  * binding.valueSet = "http://hl7.org.au/fhir/ereq/ValueSet/au-erequesting-view-order-result"
