Instance: au-erequesting-view
InstanceOf: OperationDefinition
Title: "AU eRequesting View Diagnostic Request"
Description: "Operation that allows a client to view a diagnostic request and its fulfilment history based on a group identifier (typically a barcode). Designed for patient-facing portals presenting eRequest details to a patient who has been issued a token. Service-provider booking flows MAY use a similar interaction but typically also need the [transfer](OperationDefinition-au-erequesting-transfer.html) operation if the patient elects to assign fulfilment to a particular service."
Usage: #definition
* url = "http://hl7.org.au/fhir/ereq/OperationDefinition/au-erequesting-view"
* name = "AUeRequestingView"
* title = "AU eRequesting View Diagnostic Request"
* status = #active
* kind = #operation
* date = "2026-05-01"
* publisher = "HL7 Australia"
* description = "View a diagnostic request based on a scanned group identifier (typically a barcode). Returns the request bundle and a fulfilment history grouped by filler organisation."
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
  * name = #error
  * use = #out
  * min = 0
  * max = "1"
  * documentation = "Returns an error if the request could not be viewed. Mutually exclusive with `bundle` and `providerHistory`."
  * type = #string
* parameter[+]
  * name = #bundle
  * use = #out
  * min = 0
  * max = "1"
  * documentation = "The diagnostic request bundle. Conforms to AU eRequesting Diagnostic Request Bundle (or one of its concrete pathology / imaging children)."
  * type = #Bundle
  * targetProfile = "http://hl7.org.au/fhir/ereq/StructureDefinition/au-erequesting-bundle-diagnosticrequest"
* parameter[+]
  * name = #providerHistory
  * use = #out
  * min = 0
  * max = "1"
  * documentation = "Fulfilment history grouped by filler organisation."
  * part[+]
    * name = #organizationTaskGroup
    * use = #out
    * min = 1
    * max = "*"
    * documentation = "A group of fillers and their group Tasks."
    * part[+]
      * name = #organizationName
      * use = #out
      * min = 1
      * max = "1"
      * documentation = "Name of the filler organisation."
      * type = #string
    * part[+]
      * name = #groupTask
      * use = #out
      * min = 1
      * max = "1"
      * documentation = "Group Task for this filler. Conforms to AU eRequesting Task Group."
      * type = #Task
      * targetProfile = "http://hl7.org.au/fhir/ereq/StructureDefinition/au-erequesting-task-group"
