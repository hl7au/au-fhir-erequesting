### Profile Specific Implementation Guidance
* A specimen conforming to this profile is collected before the request is sent and is referenced from the pathology request with `ServiceRequest.specimen`. A request for a specimen still to be collected does not use this profile.
* The specimen may be collected by a clinician, or by the patient or a related person such as a parent or carer. See [Patient or carer collected specimens](#patient-or-carer-collected-specimens) for how to record a collector who is not a practitioner.
* See the guidance on the construction of identifiers in each Identifier profile and the section on [Business Identifiers](https://hl7.org.au/fhir/6.0.0/generalguidance.html#business-identifiers) in AU Base.
