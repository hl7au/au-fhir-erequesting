### Patient or carer collected specimens

In FHIR R4, `Specimen.collection.collector` can only reference a Practitioner or PractitionerRole. Some specimens are collected by the patient (for example a self-collected swab or a urine sample collected at home) or by a related person such as a parent or carer. FHIR R5 allows `Specimen.collection.collector` to reference Patient and RelatedPerson. To represent this in R4, this profile uses the standard [Alternate Reference](https://hl7.org/fhir/extensions/StructureDefinition-alternate-reference.html) extension on `Specimen.collection.collector`, following the FHIR cross-version mapping from R5 to R4.

When the specimen is collected by the patient or a related person:
* the placer **SHALL** populate the `alternateCollector` extension on `Specimen.collection.collector`, referencing an [AU eRequesting Patient](StructureDefinition-au-erequesting-patient.html) or an [AU Core RelatedPerson](https://hl7.org.au/fhir/core/2.0.0/StructureDefinition-au-core-relatedperson.html).
* `Specimen.collection.collector.reference` **SHALL NOT** be present (invariant au-ereq-spec-01). `Specimen.collection.collector.display` **MAY** be present.
* fillers **SHALL** check for the `alternateCollector` extension when `Specimen.collection.collector.reference` is absent.

Example of a specimen collected by the patient:

```json
"collection": {
  "collector": {
    "extension": [
      {
        "url": "http://hl7.org/fhir/StructureDefinition/alternate-reference",
        "valueReference": {
          "reference": "Patient/belger-remedios"
        }
      }
    ],
    "display": "Self-collected by patient"
  },
  "collectedDateTime": "2025-02-21T07:30:00+10:00"
}
```

See [Specimen - Self-collected Urine](Specimen-specimen-self-collected-urine.html) for a complete example.
