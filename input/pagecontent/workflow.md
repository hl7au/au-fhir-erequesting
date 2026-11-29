In AU eRequesting, a [workflow](https://hl7.org/fhir/R4/workflow.html) pattern using the ServiceRequest and Task resources is used to separate the diagnostic request details from its fulfilment. The ServiceRequest represents the request initiated by placers, while the associated Task is used by fillers for tracking and communicating the progress of the request through the fulfilment workflow. 

The current state of a ServiceRequest or Task resource within its defined lifecycle is represented by the code assigned to the status element of the resource. The `ServiceRequest.status` reflects the placer’s overall view of the diagnostic request status, whereas the `Task.status` tracks and conveys the filler’s fulfilment status and the progress in fulfilling the diagnostic request.

This page provides guidance on managing workflow states in AU eRequesting. It covers Task state transitions, the use of supporting elements `Task.statusReason`, `Task.businessStatus`, and `ServiceRequest.extension:statusReason` to provide additional workflow context, and the relationship between Task and ServiceRequest status codes.

### AU eRequesting Task Status Workflow

This section describes how the [AU eRequesting Task Diagnostic Request](StructureDefinition-au-erequesting-task-diagnosticrequest.html) profile is used to track the fulfilment of diagnostic requests in the context of community-based care in Australia. This guidance builds on the [Task state machine](https://hl7.org/fhir/R4/task.html#statemachine), where states are encoded using status codes specified in the [AU eRequesting Task Status](ValueSet-au-erequesting-task-status.html) value set. 

#### Task Status Definitions

The [AU eRequesting Task Status](ValueSet-au-erequesting-task-status.html) value set specifies a constrained subset of task status codes used in the Australian eRequesting context.

#### Task State Transitions

The Task state (status) transitions described here reflect the lifecycle of a Task within AU eRequesting workflows for community-based pathology and imaging. These state transitions are intended to guide implementers in supporting consistent and coordinated workflow behaviour. While implementation flexibility can exist to meet business needs and constraints, supporting the suggested states and transitions will help promote interoperability and alignment across systems.

The business rules that define which actors or system roles can modify or trigger changes to `Task.status` are not currently considered within the scope of AU eRequesting Release 1. However, guidance on aligning `ServiceRequest.status` and `Task.status` is provided in [Relationship between ServiceRequest.status and Task.status](#relationship-between-servicerequeststatus-and-taskstatus).
<br/>

<figure style="background:white;">
  <img src="au-erequesting-task-state-transition.svg" alt="AU eRequesting Task State Transitions Diagram" style="max-width:100%;"/>
  <br/>
  <figcaption><em>Figure 1: AU eRequesting task state transitions</em></figcaption>
</figure>
<br/>

The table below supplements Figure 1 by providing implementation guidance for AU eRequesting workflows and listing the allowed state transitions.


<table border="1">
  <thead>
    <tr>
      <th colspan="4" style="text-align:center; padding:6px; font-weight:bold; font-size:1.1em;">
        AU eRequesting Task State Represented by Task.status and Allowed Transitions
      </th>
    </tr>
    <tr>
      <th style="width:15%; padding:6px;">State</th>
      <th style="width:45%; padding:6px;">Implementation Guidance for AU eRequesting Workflows</th>
      <th style="width:15%; padding:6px;">Allowed Transitions To State(s)</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td>requested</td>
      <td>
        <ul>
          <li>Tasks start in a "requested" state, indicating a formal request for a diagnostic service that is ready to be fulfilled by a filler.</li>
        </ul>
      </td>
      <td>received<br> accepted<br> rejected<br> cancelled</td>
    </tr>
    <tr>
      <td>received</td>
      <td>
        <ul>
          <li>Indicates that the task has been acknowledged and claimed by a filler.</li>
          <li>Some workflows may not distinguish between "received" and "accepted". In such cases, implementations may transition directly from "requested" to "accepted".</li>
        </ul>
      </td>
      <td>accepted<br> rejected<br> cancelled</td>
    </tr>
    <tr>
      <td>accepted</td>
      <td>
        <ul>
          <li>Indicates that a filler has agreed to perform the task.</li>
        </ul>
      </td>
      <td>in-progress<br> cancelled</td>
    </tr>
    <tr>
      <td>rejected</td>
      <td>
        <ul>
          <li>Indicates that the filler has declined to perform the task before beginning any work.</li>
          <li>Use the optional <code>Task.statusReason</code> to provide explanatory context for "rejected".</li>
          <li>Exception for a group Task (<a href="StructureDefinition-au-erequesting-task-group.html">AU eRequesting Task Group</a>): when a <a href="OperationDefinition-au-erequesting-transfer.html"><code>$transfer</code></a> replaces the fulfilment, the server sets the previous group Task to "cancelled", also from "rejected". A Task Diagnostic Request or Task Communication Request in "rejected" keeps its status. See <a href="#task-codes-for-transferred-and-declined-requests">Task codes for transferred and declined requests</a>.</li>
        </ul>
      </td>
      <td>N/A (typically a terminal state)<br> cancelled (group Task only, by <code>$transfer</code>)</td>
    </tr>
    <tr>
      <td>cancelled</td>
      <td>
        <ul>
          <li>Indicates termination of the task before completion, usually due to an external decision or changed circumstances, rather than an error condition.</li>
          <li>Example scenarios for transitioning to "cancelled":
            <ul>
              <li>The placer cancels the task.</li>
              <li>The task is cancelled because it has been claimed by an alternative filler.</li>
              <li>The server cancels the previous fulfilment when a <code>$transfer</code> moves the order to another filler. The previous group Task is always cancelled, also when it is "rejected" or "failed".</li>
            </ul>
          </li>
          <li>A task cannot be "cancelled" once it is "in-progress".</li>
          <li>While the intention of a cancelled task is that all work authorised by the task is expected to cease, this may not always be possible. Fulfilment activity may still proceed, and a task output may be generated, even though the task remains in a "cancelled" state.</li>
          <li>Use the optional <code>Task.statusReason</code> to provide explanatory context for "cancelled".</li>
        </ul>
      </td>
      <td>N/A (typically a terminal state)</td>
    </tr>
    <tr>
      <td>in-progress</td>
      <td>
        <ul>
          <li>Once the filler initiates activity on the task, the task transitions to the "in-progress" state, indicating that work is being performed.</li>
          <li>A task cannot be cancelled once it is "in-progress".</li>
        </ul>
      </td>
      <td>on-hold<br> completed<br> failed</td>
    </tr>
    <tr>
      <td>on-hold</td>
      <td>
        <ul>
          <li>Use the optional <code>Task.statusReason</code> to provide explanatory context for "on-hold".</li>
        </ul>
      </td>
      <td>in-progress</td>
    </tr>
    <tr>
      <td>completed</td>
      <td>
        <ul>
          <li>Once the task has been executed, it transitions to "completed".</li>
        </ul>
      </td>
      <td>N/A (typically a terminal state)</td>
    </tr>
    <tr>
      <td>failed</td>
      <td>
        <ul>
          <li>Indicates that task execution was attempted but could not be completed due to an error or issue.</li>
          <li>Example scenarios for transitioning to "failed":
            <ul>
              <li>Patient did not attend.</li>
              <li>Sample was insufficient.</li>
            </ul>
          </li>
          <li>Use the optional <code>Task.statusReason</code> to provide explanatory context for "failed".</li>
          <li>Exception for a group Task (<a href="StructureDefinition-au-erequesting-task-group.html">AU eRequesting Task Group</a>): when a <a href="OperationDefinition-au-erequesting-transfer.html"><code>$transfer</code></a> replaces the fulfilment, the server sets the previous group Task to "cancelled", also from "failed". A Task Diagnostic Request or Task Communication Request in "failed" keeps its status. See <a href="#task-codes-for-transferred-and-declined-requests">Task codes for transferred and declined requests</a>.</li>
        </ul>
      </td>
      <td>N/A (typically a terminal state)<br> cancelled (group Task only, by <code>$transfer</code>)</td>
    </tr>
  </tbody>
</table>
<br/> 


#### Task.status and Relationship with Task.statusReason and Task.businessStatus

- Use `Task.status` to represent the current state of the Task. These states are encoded with values from the [AU eRequesting Task Status](ValueSet-au-erequesting-task-status.html) value set.
- Use the optional `Task.statusReason` to explain why the Task transitioned to states such as "rejected", "cancelled", "on-hold", or "failed", providing context for deviations from the expected workflow.
  - There is no defined value set for `Task.statusReason`. When used, this element is expected to carry meaningful data including a human-readable description in `Task.statusReason.text`.
- Use the optional `Task.businessStatus` to convey business-specific substates that provide additional workflow context within a `Task.status`. 
  - For example, values assigned to `Task.businessStatus` such as "collected", "acquired", or "preliminary" from the [AU eRequesting Task Business Status](ValueSet-au-erequesting-task-businessstatus.html) value set can indicate important workflow milestones while the `Task.status` remains "in-progress". 
  - Since `Task.businessStatus` serves to augment `Task.status` when further categorisation is useful, `Task.businessStatus` may be omitted if no further categorisation is needed.
- When updating the `Task.status`, it is recommended to review and update the `Task.statusReason` and `Task.businessStatus` to maintain alignment. If previously set values are no longer relevant, they are expected to be cleared to avoid propagating outdated or misleading information.

The following table outlines the recommended mapping between [AU eRequesting Task Business Status](ValueSet-au-erequesting-task-businessstatus.html) codes and [AU eRequesting Task Status](ValueSet-au-erequesting-task-status.html) codes, indicating the relationship by which a task business status can convey a business-specific substate providing workflow context to task status. Implementers are encouraged to adopt these mappings to support interoperability, although conformance is not currently enforced. This  mapping may be formalised in a future release of this IG.

<table border="1">
  <thead>
    <tr>
      <th style="width:10%; padding:6px;">Context</th>
      <th style="width:25%; padding:6px;">AU eRequesting Task Business Status codes for Task.businessStatus</th>
      <th style="width:40%; padding:6px;">AU eRequesting Task Business Status code definition</th>
      <th style="width:25%; padding:6px;">Relationship to AU eRequesting Task Status codes for Task.status</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td rowspan="7" style="vertical-align: top;">Shared (pathology and radiology)</td>
      <td>service-booked</td>
      <td>Service has been booked.</td>
      <td>accepted</td>
    </tr>
    <tr>
      <td>request-claimed</td>
      <td>The task has been cancelled as the request has been claimed by another filler.</td>
      <td>cancelled</td>
    </tr>
    <tr>
      <td>request-cancelled-placer</td>
      <td>The task has been cancelled as the request has been cancelled by the placer.</td>
      <td>cancelled</td>
    </tr>
    <tr>
      <td>cancel-handled</td>
      <td>Cancelled task has been handled by the filler.</td>
      <td>cancelled</td>
    </tr>
    <tr>
      <td>request-data-issue</td>
      <td>Rejected fulfilment task due to an issue with the request data.</td>
      <td>rejected</td>
    </tr>
    <tr>
      <td>preliminary-results</td>
      <td>There are preliminary results.</td>
      <td>in-progress</td>
    </tr>
    <tr>
      <td>addendum-report-complete</td>
      <td>Addendum report is complete.</td>
      <td>completed</td>
    </tr>
    <tr>
      <td>Pathology</td>
      <td>specimen-collected</td>
      <td>The specimen has been collected.</td>
      <td>in-progress</td>
    </tr>
    <tr>
      <td>Pathology</td>
      <td>pathology-in-lab</td>
      <td>Specimen is in a pathology lab.</td>
      <td>in-progress</td>
    </tr>
    <tr>
      <td>Radiology</td>
      <td>image-acquired</td>
      <td>Image acquisition complete.</td>
      <td>in-progress</td>
    </tr>
  </tbody>
</table>
<br/> 


#### Task codes for transferred and declined requests

The [`$transfer`](OperationDefinition-au-erequesting-transfer.html) operation moves the whole fulfilment of a request to the transferring organisation. It creates a new fulfilment Task set and cancels the previous one, so only one fulfilment is active for a request at any time. The [AU eRequesting Transfer Task Codes](CodeSystem-au-erequesting-transfer-task-codes.html) code system defines four supplementary codes used by the workflow:

| Code | As Task.meta.tag | As Task.businessStatus | Relationship to Task.status |
|------|------------------|------------------------|-----------------------------|
| `directed-request` | (not used as a tag) | Applied by the placer when it directs the request to a named filler. | requested |
| `transferred-request` | (not used as a tag) | Applied by the server to the new fulfilment Task set. | requested |
| `request-transferred` | Applied to both the new fulfilment Task set and the previous fulfilment Task set, so the transfer lineage of a request can be traced across resource versions. | Applied by the server to the Tasks in the previous fulfilment Task set that it cancels. | cancelled |
| `service-not-available` | (not used as a tag) | Applied by a filler that cannot perform the requested service (capability gap). The service cannot be performed here but may be performed elsewhere. Distinct from `request-data-issue`, which signals data the placer must correct. | rejected (before the filler accepts), failed (after work has started) |
{: .table-bordered}

In the previous fulfilment Task set, the group Task is always cancelled with businessStatus `request-transferred`, also when it is `rejected` or `failed`, so that it is never current after a transfer. Each other Task with status `requested`, `received` or `accepted` is cancelled with the same businessStatus, to convey that it was cancelled because the request was transferred. For this use, `request-transferred` replaces the `request-claimed` code in the table above. Other Tasks with status `rejected` or `failed` keep their status. A filler does not set a Task to `cancelled`.

When the new filler accepts the request, `transferred-request` is no longer relevant and is expected to be cleared, as for any other businessStatus.

The `service-not-available` code is the trigger that allows a patient to present a request to an alternative filler. It applies to pathology and imaging fillers alike.

#### Relationship Between AU eRequesting Task Group Task.status and AU eRequesting Task Diagnostic Request Task.status
The [AU eRequesting Task Group](StructureDefinition-au-erequesting-task-group.html) is used to represent and coordinate the overall group of requests. It allows the AU eRequesting Filler actor to manage the group as a single coordinated request, supporting fulfilment, progress tracking and status updates across the group. See [Diagnostic Request Grouping](general-guidance.html#diagnostic-request-grouping) guidance for more information. 

It is expected that the status of the task group will reflect the most appropriate status among the individual [AU eRequesting Task Diagnostic Request(s)](StructureDefinition-au-erequesting-task-diagnosticrequest.html), however this is not enforced. Changes to other resources, such as `ServiceRequest.status`, cannot be reliably acted on by the filler unless those changes are also reflected in the status of the task group.

### AU eRequesting Diagnostic Request Status

#### Request Status Definitions

The [AU eRequesting RequestStatus](ValueSet-au-erequesting-request-status.html) value set specifies a constrained subset of ServiceRequest status codes used in the Australian eRequesting context.

#### Request States

In AU eRequesting workflows for community-based pathology and imaging, the state (status) of an [AU eRequesting Diagnostic Request](StructureDefinition-au-erequesting-diagnosticrequest.html) is managed by the AU eRequesting Placer actor.

The table below provides request state implementation guidance for AU eRequesting workflows.

<table border="1">
  <thead>
    <tr>
      <th colspan="3" style="text-align:center; padding:6px; font-weight:bold; font-size:1.1em;">
        AU eRequesting Request States Represented by ServiceRequest.status
      </th>
    </tr>
    <tr>
      <th style="width:15%; padding:6px;">State</th>
      <th style="width:55%; padding:6px;">Implementation Guidance for AU eRequesting Workflows</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td>active</td>
      <td>
        <ul>
          <li>Diagnostic requests start in an "active" state.</li>
          <li>Indicates a formal request for a diagnostic service.</li>
        </ul>
      </td>
    </tr>
    <tr>
      <td>on-hold</td>
      <td>
        <ul>
          <li>Use the optional <code>ServiceRequest.extension:statusReason</code> to provide explanatory context.
            <ul>
              <li>Given there is no defined value set for <code>ServiceRequest.extension:statusReason</code>, when used, include meaningful data with a human-readable description in <code>ServiceRequest.extension:statusReason.valueCodeableConcept.text</code>.</li>
            </ul>
          </li>
        </ul>
      </td>
    </tr>
    <tr>
      <td>revoked</td>
      <td>
        <ul>
          <li>Indicates the diagnostic request was withdrawn or cancelled by the placer before it was fulfilled.</li>
          <li>Use the optional <code>ServiceRequest.extension:statusReason</code> to provide explanatory context.
            <ul>
              <li>Given there is no defined value set for <code>ServiceRequest.extension:statusReason</code>, when used, include meaningful data with a human-readable description in <code>ServiceRequest.extension:statusReason.valueCodeableConcept.text</code>.</li>
            </ul>
          </li>
          <li>The placer is expected to transition the corresponding task to "cancelled".</li>
        </ul>
      </td>
    </tr>
    <tr>
      <td>completed</td>
      <td>
        <ul>
          <li>Indicates the diagnostic service has been performed and task output provided.</li>
          <li>When the filler sets <code>Task.status</code> to "completed", the placer may update <code>ServiceRequest.status</code> accordingly.</li>
          <li>Alternatively, the update may occur when the expected output (e.g., results or reports) is received.</li>
        </ul>
      </td>
    </tr>
    <tr>
      <td>entered-in-error</td>
      <td>
        <ul>
          <li>Use is recommended only if no activity based on the request has occurred.</li>
          <li>Example scenarios for transitioning to "entered-in-error":
            <ul>
              <li>Wrong patient selected during order entry.</li>
              <li>Test ordered in error.</li>
            </ul>
          </li>
          <li>Use the optional <code>ServiceRequest.extension:statusReason</code> to provide explanatory context.
            <ul>
              <li>Given there is no defined value set for <code>ServiceRequest.extension:statusReason</code>, when used, include meaningful data with a human-readable description in <code>ServiceRequest.extension:statusReason.valueCodeableConcept.text</code>.</li>
            </ul>
          </li>
          <li>The placer is expected to transition the corresponding task to "cancelled".</li>
        </ul>
      </td>
    </tr>
  </tbody>
</table>
<br/> 


#### Relationship Between ServiceRequest.status and ServiceRequest.extension:statusReason

- Use `ServiceRequest.status` to represent the current state of the [AU eRequesting Diagnostic Request](StructureDefinition-au-erequesting-diagnosticrequest.html). These states are encoded using codes from the [AU eRequesting RequestStatus](ValueSet-au-erequesting-request-status.html) value set.
- `ServiceRequest.extension:statusReason` provides optional explanatory context about why the request is in that particular state. It is not typically required for normal progression through the workflow (e.g. from "active" to "completed"), however it is intended to provide business-relevant context in exception scenarios, such as when a request is placed "on-hold", "revoked", or marked "entered-in-error".
  - There is no defined value set for `ServiceRequest.extension:statusReason`. When used, this element is expected to carry meaningful data including a human-readable description in `ServiceRequest.extension:statusReason.valueCodeableConcept.text`.

#### Relationship Between ServiceRequest.status and Task.status

- While the [AU eRequesting Diagnostic Request](StructureDefinition-au-erequesting-diagnosticrequest.html) and [AU eRequesting Task Diagnostic Request](StructureDefinition-au-erequesting-task-diagnosticrequest.html) are loosely coupled, in practice, changes in `ServiceRequest.status` are expected to be reflected in the corresponding `Task.status` to maintain alignment across resources involved in the workflow. Placers are responsible for managing this alignment, as changes in the diagnostic request status often require corresponding updates in fulfilment management. Failure to maintain this alignment can lead to workflow inconsistencies, such as orphaned tasks or misaligned expectations between placers and fillers.
- Some typical business rules on these status relationships are outlined in the [Request States](#request-states) table above.

### Transaction Bundle Assembly

This section describes how to package a new diagnostic request as a single FHIR transaction Bundle suitable for submission to an [AU eRequesting Server](ActorDefinition-au-erequesting-actor-server.html). It is non-normative narrative guidance accompanying the [AU eRequesting Diagnostic Request Bundle](StructureDefinition-au-erequesting-bundle-diagnosticrequest.html) profile family.

#### Profile family

| Profile | Use when |
|---|---|
| [AU eRequesting Diagnostic Request Bundle](StructureDefinition-au-erequesting-bundle-diagnosticrequest.html) | Abstract — defines the common shape; do not instantiate directly. |
| [AU eRequesting Pathology Request Bundle](StructureDefinition-au-erequesting-bundle-pathologyrequest.html) | Submitting one or more pathology requests as a single transaction. |
| [AU eRequesting Imaging Request Bundle](StructureDefinition-au-erequesting-bundle-imagingrequest.html) | Submitting one or more imaging requests as a single transaction. |

#### Composition

A conformant bundle must contain:

- exactly one `Patient`
- exactly one requesting `Practitioner` and one `PractitionerRole`
- one or two `Organization` entries (the placer organization is mandatory; the filler organization is optional and used for assigned requests)
- one or more `ServiceRequest` entries conforming to the appropriate concrete diagnostic request profile
- exactly one `Task` conforming to the [AU eRequesting Task Group](StructureDefinition-au-erequesting-task-group.html) profile
- one or more `Task` entries conforming to the [AU eRequesting Task Diagnostic Request](StructureDefinition-au-erequesting-task-diagnosticrequest.html) profile — one per `ServiceRequest`

The bundle may also contain `Encounter`, `Coverage`, `DocumentReference`, `CommunicationRequest`, `Observation`, and `Location` resources as required by the request scenario.

#### Transaction semantics

- `Bundle.type` is fixed to `transaction`. The transaction is atomic — if any single entry fails server-side validation the entire transaction is rolled back.
- Every `entry.fullUrl` is a `urn:uuid:` value. The server assigns the canonical resource id when each `POST` succeeds; references between resources inside the bundle use the matching `urn:uuid:` so they resolve within the bundle.
- **Workflow** resources (`ServiceRequest`, `Task`, `Encounter`, `Coverage`, `DocumentReference`, `CommunicationRequest`, `Observation`) use `POST` only — they are created unconditionally as new resources.
- **Actor** resources (`Patient`, `Practitioner`, `PractitionerRole`, `Organization`) use plain `POST` by default — each submission creates a new resource. This is the simplest and most deterministic behaviour and is recommended unless there is a specific reason to reuse a server-side resource.
- Two optional patterns are available when the placer knows the actor's identifier on the target server:
  - `POST` with `entry.request.ifNoneExist` populated — conditional create. The server creates the resource only if no existing identifier match is found. The `ifNoneExist` query is typically an identifier search (e.g., HPI-I, HPI-O, IHI, Medicare Provider Number).
  - `PUT` with the search query embedded in `entry.request.url` (for example, `Organization?identifier=...`) — conditional update by identifier. The server creates if no match, updates if exactly one match.
- **Caution — conditional update has cross-request effects.** A `PUT` (conditional update) to a shared resource such as the requesting `Organization` modifies the stored resource in place. That change is then seen by **every other diagnostic request that references that Organization**, not just the request being submitted. Plain `POST` avoids this because it always creates a fresh resource. Choose conditional update only when updating the shared resource for all of its consumers is the intended outcome.

#### Example bundles

- [bundle-pathology-multitest-1](Bundle-bundle-pathology-multitest-1.html) — four pathology ServiceRequests for an obstetric clinic visit; all entries use plain `POST` (create new).
- [bundle-imaging-1](Bundle-bundle-imaging-1.html) — single chest X-ray imaging request; all entries use plain `POST` (create new).
- [bundle-imaging-put-1](Bundle-bundle-imaging-put-1.html) — the same chest X-ray request, but the `Organization` entries use `PUT` (conditional update by identifier) to demonstrate reuse of an existing shared resource and its cross-request effects.
