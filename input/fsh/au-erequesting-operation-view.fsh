Instance: au-erequesting-view
InstanceOf: OperationDefinition
Title: "AU eRequesting View Diagnostic Request"
Description: "Operation that allows a client to view a diagnostic request and its fulfilment history based on a group identifier (typically a barcode). It is designed for two kinds of caller: patient-facing portals presenting eRequest details to a patient who has been issued a token, and service-provider (filler) booking systems that look at a request before the filler claims it with the [transfer](OperationDefinition-au-erequesting-transfer.html) operation. A filler caller does not see the fulfilments of other organisations."
Usage: #definition
* extension[http://hl7.org/fhir/StructureDefinition/structuredefinition-fmm].valueInteger = 0
* url = "http://hl7.org.au/fhir/ereq/OperationDefinition/au-erequesting-view"
* name = "AUeRequestingView"
* title = "AU eRequesting View Diagnostic Request"
* status = #active
* kind = #operation
* affectsState = false
* date = "2026-05-01"
* publisher = "HL7 Australia"
* description = "View a diagnostic request based on a scanned group identifier (typically a barcode). Returns the request resources and a fulfilment history grouped by filler organisation."
* code = #view
* resource = #Task
* system = false
* type = true
* instance = false
* parameter[+]
  * name = #requisition
  * use = #in
  * min = 1
  * max = "1"
  * documentation = "The group identifier for the request, typically the barcode."
  * type = #Identifier
* parameter[+]
  * name = #bundle
  * use = #out
  * min = 0
  * max = "1"
  * documentation = "A Bundle of type `collection` that holds the resources of the request (the ServiceRequests, CommunicationRequests and the resources they reference) and the Tasks of the current fulfilment. The resources conform to the same profiles as in the AU eRequesting Diagnostic Request Bundle. For a filler caller, Tasks of fulfilments held by other organisations are left out. Returned only when `result` is `ok`."
  * type = #Bundle
* parameter[+]
  * name = #providerHistory
  * use = #out
  * min = 0
  * max = "1"
  * documentation = "Fulfilment history grouped by filler organisation. For a patient-facing caller, every fulfilment of the request. For a filler caller, only the fulfilments held by that filler. Returned only when `result` is `ok`."
  * part[+]
    * name = #organizationTaskGroup
    * use = #out
    * min = 0
    * max = "*"
    * documentation = "One filler organisation and its group Task. A fulfilment with no owner (an unassigned request) is not listed."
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
  * part[+]
    * name = #otherFulfilment
    * use = #out
    * min = 0
    * max = "1"
    * documentation = "For a filler caller only: `true` when the request has fulfilments held by other organisations that are not shown. Their organisation names and Tasks are not returned."
    * type = #boolean
* parameter[+]
  * name = #result
  * use = #out
  * min = 1
  * max = "1"
  * documentation = "The outcome of the view attempt: `ok`, or `requisition-not-found` when no request matches the supplied identifier. Authentication and authorisation failures are returned as HTTP `401` or `403`."
  * type = #Coding
  * binding.strength = #required
  * binding.valueSet = "http://hl7.org.au/fhir/ereq/ValueSet/au-erequesting-view-result"
