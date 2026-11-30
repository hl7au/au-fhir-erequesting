Instance: au-erequesting-patient-view-all
InstanceOf: OperationDefinition
Title: "AU eRequesting Patient View All"
Description: "Operation that allows a patient-facing client, such as a patient portal or patient agent, to view all diagnostic orders of a patient and their fulfilment. The caller supplies the Individual Healthcare Identifier (IHI) of the patient, and the server returns the orders whose patient has that IHI, when the caller is authorised for that IHI. It returns a list of Bundles, one Bundle for each order, in the same shape as the [patient-view](OperationDefinition-au-erequesting-patient-view.html) operation. An `active` filter leaves out orders that are not active. `patient-view-all` is a working name."
Usage: #definition
* extension[http://hl7.org/fhir/StructureDefinition/structuredefinition-fmm].valueInteger = 0
* url = "http://hl7.org.au/fhir/ereq/OperationDefinition/au-erequesting-patient-view-all"
* name = "AUeRequestingPatientViewAll"
* title = "AU eRequesting Patient View All"
* status = #active
* kind = #operation
* affectsState = false
* date = "2026-05-01"
* publisher = "HL7 Australia"
* description = "View all diagnostic orders of a patient, found by the IHI that the caller supplies. For patient-facing clients that are authorised for that IHI. Returns one Bundle for each order, with the request resources, the current fulfilment Tasks and the fulfilment history of the order."
* code = #patient-view-all
* resource = #Task
* system = false
* type = true
* instance = false
* parameter[+]
  * name = #ihi
  * use = #in
  * min = 1
  * max = "1"
  * documentation = "The Individual Healthcare Identifier (IHI) of the patient. `system` SHALL be `http://ns.electronichealth.net.au/id/hi/ihi/1.0` and `value` SHALL be the 16-digit IHI. The server returns the orders whose `ServiceRequest.subject` is a Patient with this IHI in `Patient.identifier`. It matches on the IHI only."
  * type = #Identifier
* parameter[+]
  * name = #active
  * use = #in
  * min = 0
  * max = "1"
  * documentation = "When `true`, orders that are not active are left out. When absent or `false`, all orders are returned."
  * type = #boolean
* parameter[+]
  * name = #bundle
  * use = #out
  * min = 0
  * max = "*"
  * documentation = "One Bundle of type `collection` for each order of the matched patient. Each Bundle has the same content as the Bundle of the patient-view operation. Returned only when `result` is `ok`."
  * type = #Bundle
* parameter[+]
  * name = #result
  * use = #out
  * min = 1
  * max = "1"
  * documentation = "The outcome of the view attempt: `ok` (one Bundle for each order, possibly none), or `patient-not-found` when no Patient with the supplied IHI is found among the patients that the caller is authorised for. Authentication and authorisation failures are returned as HTTP `401` or `403`."
  * type = #Coding
  * binding.strength = #required
  * binding.valueSet = "http://hl7.org.au/fhir/ereq/ValueSet/au-erequesting-patient-view-all-result"
