<!-- Snapshot of the team's SRS & SDS (Word file of 2 Dec 2026), converted to Markdown so Claude Code can search it by ID
(FR-xx, BR-xx, UC-xx, API-xx, SED-xx, ...). The Word file stays the master copy. Where this text conflicts with
CLAUDE.md or docs/DECISIONS.md, those files win: they hold the decisions agreed after this snapshot. -->

| <img src="media/image1.png" style="width:1.54395in;height:1.27273in" alt="Air University Pakistan - Wikipedia" /> | **Air University, Islamabad** |
|-------------------------------------------------------------------------------------------------------------------|-------------------------------|

Software Requirement Specification & Software Design Specification Document
(SRS & SDS DOCUMENT)

For

**Project Title**

AI-Enabled Personal Security And Threat Detection System
Version 1.0***
By***

**Rumaisa Malik 231995**

**Walijah Tariq 232003**

**Mudasir Ali 232073**

***Supervisor
*Dr.Adnan Aslam**

***Bachelor of Science in Software Engineering (2023-2027)
***

# Revision History

Record every submitted revision. Add rows as required.

| **Name** | **Date** | **Reason for Changes** | **Version** |
|----------|----------|------------------------|-------------|
| | | | |
| | | | |
| | | | |
| | | | |
| | | | |

# Application Evaluation and Review History

Record committee comments, including comments given at scope evaluation in both the document and presentation, and state the action taken against each comment.

| **Comments by Committee** | **Action Taken** |
|---------------------------|------------------|
| | |
| | |
| | |
| | |

# Approval

| **Role** | **Name** | **Signature** | **Date** |
|------------|-----------------|---------------|----------|
| Supervisor | Sir Adnan Aslam | | |
| FYP Head | Dr. Farhad | | |

# Table of Contents

[Revision History [2](#revision-history)](#revision-history)

[Application Evaluation and Review History [2](#application-evaluation-and-review-history)](#application-evaluation-and-review-history)

[Approval [3](#approval)](#approval)

[Chapter 1: Introduction [1](#chapter-1-introduction)](#chapter-1-introduction)

[1.1 Purpose [1](#purpose)](#purpose)

[1.2 Scope [2](#scope)](#scope)

[1.3 Modules [5](#modules)](#modules)

[1.4 Definitions, Acronyms and Abbreviations [11](#definitions-acronyms-and-abbreviations)](#definitions-acronyms-and-abbreviations)

[1.5 Document Overview [12](#document-overview)](#document-overview)

[Chapter 2: Overall Description and Requirements Elicitation [14](#chapter-2-overall-description-and-requirements-elicitation)](#chapter-2-overall-description-and-requirements-elicitation)

[2.1 Product Perspective [14](#product-perspective)](#product-perspective)

[2.2 User Classes and Characteristics [16](#user-classes-and-characteristics)](#user-classes-and-characteristics)

[2.3 Operating Environment [18](#operating-environment)](#operating-environment)

[2.4 Design and Implementation Constraints, Assumptions and Dependencies [21](#design-and-implementation-constraints-assumptions-and-dependencies)](#design-and-implementation-constraints-assumptions-and-dependencies)

[2.5 Requirement Identifying Techniques [26](#requirement-identifying-techniques)](#requirement-identifying-techniques)

[Stakeholders [27](#stakeholders)](#stakeholders)

[Chapter 3: Software Requirements Specification [29](#chapter-3-software-requirements-specification)](#chapter-3-software-requirements-specification)

[3.1 Functional Requirement Catalogue [29](#functional-requirement-catalogue)](#functional-requirement-catalogue)

[3.2 Functional Requirement Specification [37](#functional-requirement-specification)](#functional-requirement-specification)

[**Use case Specification** [100](#use-case-specification)](#use-case-specification)

[3.3 Business Rules [122](#business-rules)](#business-rules)

[3.4 Non-Functional Requirements [127](#non-functional-requirements)](#non-functional-requirements)

[Security: [133](#_Toc243593065)](#_Toc243593065)

[Maintainability [135](#_Toc243593066)](#_Toc243593066)

[Availability [136](#_Toc243593067)](#_Toc243593067)

[Compatibility [137](#_Toc243593068)](#_Toc243593068)

[Privacy [138](#_Toc243593069)](#_Toc243593069)

[3.5 External Interface Requirements [139](#external-interface-requirements)](#external-interface-requirements)

[Chapter 4: System Design [153](#chapter-4-system-design)](#chapter-4-system-design)

[4.1 Design Methodology and Software Process Model [153](#design-methodology-and-software-process-model)](#design-methodology-and-software-process-model)

[4.2 Architectural Design [154](#architectural-design)](#architectural-design)

[4.3 Design Models [163](#design-models)](#design-models)

[4.4 Data Design [170](#data-design)](#data-design)

[4.5 Human Interface Design [183](#human-interface-design)](#human-interface-design)

[4.6 Security, Error Handling and Logging Design [192](#security-error-handling-and-logging-design)](#security-error-handling-and-logging-design)

[4.7 Risk Analysis and Sprint Plan [198](#risk-analysis-and-sprint-plan)](#risk-analysis-and-sprint-plan)

[Chapter 5: Implementation and Deployment [203](#chapter-5-implementation-and-deployment)](#chapter-5-implementation-and-deployment)

[5.1 Algorithms [203](#algorithms)](#algorithms)

[5.2 External APIs/SDKs [203](#external-apissdks)](#external-apissdks)

[5.3 REST API Specification [208](#rest-api-specification)](#rest-api-specification)

[5.4 Implemented User Interface [220](#implemented-user-interface)](#implemented-user-interface)

[5.5 Deployment [225](#deployment)](#deployment)

[Chapter 6: Testing, Evaluation and Conclusion [230](#_Toc243593085)](#_Toc243593085)

[6.1 Unit Testing [230](#unit-testing)](#unit-testing)

[6.2 Functional Testing [232](#functional-testing)](#functional-testing)

[6.3 Business Rules Testing [232](#business-rules-testing)](#business-rules-testing)

[6.4 Integration Testing [232](#integration-testing)](#integration-testing)

[6.5 Non-Functional Testing [232](#non-functional-testing)](#non-functional-testing)

[6.6 Test Summary and Defect Log [233](#test-summary-and-defect-log)](#test-summary-and-defect-log)

[6.7 Requirements Traceability Matrix [233](#requirements-traceability-matrix)](#requirements-traceability-matrix)

[References [234](#_Toc243593093)](#_Toc243593093)

# Chapter 1: Introduction

The AI-Enabled Intelligent Personal Safety & Threat Detection System is an offline-first mobile safety platform designed to provide intelligent, proactive, and reliable assistance during potentially dangerous situations. The purpose of this Software Requirements Specification (SRS) is to formally define the functional and non-functional requirements, system boundaries, operating environment, interfaces, constraints, and expected behavior of the proposed system. The system is intended to address limitations in conventional personal safety applications, particularly their dependence on manual emergency activation, continuous internet connectivity, and limited contextual awareness. The proposed system uses on-device contextual processing to evaluate safety-related conditions and support emergency decision-making even when internet connectivity is unavailable. The system consists of modular components for emergency activation, context-aware risk detection, smart journey monitoring, emergency communication, instant SOS voice communication, evidence capture and security, system reliability and failure handling, and privacy and consent management. These modules work together to provide a coordinated safety workflow rather than operating as independent features. The system follows an offline-first architecture, in which critical safety operations are designed to continue locally on the mobile device while backend services provide additional communication, synchronization, and supporting functionality when connectivity is available. Emergency communication supports multiple channels, including internet-based alerts and SMS fallback, to improve resilience in low-connectivity environments \[1\]. The system also incorporates privacy and security considerations by minimizing unnecessary data transmission and providing user-controlled access to safety-related features and information. This SRS serves as a common reference for the project team, supervisors, and other stakeholders throughout the software development lifecycle. The document establishes a clear foundation for system design, implementation, validation, deployment, and future enhancement of the proposed safety platform Implementation of children tracking system on Android mobile terminals

## Purpose

The purpose of this Software Requirement Specification (SRS) is to define the requirement of the AI-Enabled Intelligent Personal Safety & Threat Detection System, an offline-first Android-based personal safety platform designed to provide proactive risk assessment, emergency activation, journey monitoring resilient emergency communication, instant SOS voice communication, secure incident information handling, and privacy-focused safety controls. This document establishes a common understanding of the system’s expected functionality, behavior, interfaces, constraints, and quality attributes throughout the software development lifecycle. It serves as the primary reference for determining what the system shall provide, what is within the project scope, and how the implemented system shall be evaluated against its specified requirements.
The SRS is intended for the project development team, including mobile application developers, backend interactions, database structure, interfaces and technology decisions. Software testers and quality assurance personnel can use the specified requirements to derive test cases, validation scenarios, and acceptance criteria. UI/UX designers can use the requirements to design interfaces and user workflows that support rapid and accessible interaction during normal and emergency situations. End users and other project stakeholders can use the document to understand the intended capabilities, limitations, and operational behavior of the proposed system. Documentation and maintenance personnel can use the SRS as a reference when preparing user documentation, technical documentation, maintenance material, and future system enhancements. The document will also serve as a baseline for managing future requirement changes while ensuring that modifications remain traceable and are formally evaluated before being incorporated into the system.developers, and AI/system developers, to understand the technical and functional requirements that must be implemented. Project managers and supervisors can use the document to monitor project scope, development progress, dependencies, and compliance with the approved requirements. System architects and designers can use the document to monitor project scope, development progress, dependencies and compliance with the approved requirements. System architects and designers can use it as a foundation for defining the system architecture, module

## Scope

The AI-Enabled Intelligent Personal Safety & Threat Detection System is a mobile personal safety application, supported by backend services and a web-based admin dashboard. It addresses a gap in conventional emergency applications, which rely on the user recognizing a threat and pressing SOS, and often need a continuous internet connection. \[2\]

The system helps a safety user get help from their trusted contacts before, during and after an unsafe situation. It combines manual, hardware and discreet SOS with context-aware risk detection and journey monitoring. Critical safety functions run on the phone, so they keep working without internet. When the system notices an anomaly, it first asks the user whether they are safe, instead of treating every anomaly as an emergency. The project delivers the eight modules in Section 1.3.

The system assists users and their contacts, but no software system can guarantee physical safety or detect every real-world threat.

<table>
<colgroup>
<col style="width: 21%" />
<col style="width: 78%" />
</colgroup>
<thead>
<tr class="header">
<th><strong>Scope Category</strong></th>
<th><strong>Description</strong></th>
</tr>
</thead>
<tbody>
<tr class="odd">
<td>In Scope</td>
<td><strong>Functions:</strong> emergency activation by manual SOS, hardware SOS where the device supports it, and discreet SOS, with safety checks and escalation (M1); context-aware risk detection during monitored journeys (M2); journey monitoring with route deviation, ETA and delay detection (M3); emergency alerts by push, or by SMS without internet, with location sharing and alert status (M4); in-app push-to-talk SOS voice (M5); incident location and typed details, with sharing control (M6); offline operation, queueing, retry and low-battery handling (M7); permissions, sign-in, trusted contacts, preferences and consent (M8); and an admin dashboard for user account management, system and alert monitoring, security logs and default settings. <strong>Users:</strong> safety users and trusted contacts, who both use the mobile application; every trusted contact installs it and signs in. Administrators use the web-based admin dashboard. <strong>Platforms:</strong> Android 10 (API 29) to Android 16 (API 36) as the primary platform, and iOS 15 and later. The admin dashboard runs on current desktop versions of Chrome, Edge, Firefox and Safari. Backend services run on a single Linux virtual machine. The mobile application is in English and Urdu; the admin dashboard is in English only. <strong>Data:</strong> accounts and safety settings, trusted contacts, journey summaries, risk events with their safety-check outcomes, incidents, alert status and voice session outcomes (no audio). Data is stored encrypted on the phone and synced to the server database. The journey location trail stays on the phone. The learned risk profile leaves the phone only as an optional encrypted backup that the user turns on. <strong>Integrations:</strong> Firebase Authentication, Firebase Cloud Messaging, Mapbox, device location services, device SMS over the cellular network, and WebRTC voice through a TURN server. <strong>Deliverables:</strong> the mobile application, the backend services, the web-based admin dashboard, and this SRS &amp; SDS document.</td>
</tr>
<tr class="even">
<td>Out of Scope</td>
<td><table>
<colgroup>
<col style="width: 1%" />
<col style="width: 98%" />
</colgroup>
<thead>
<tr class="header">
<th></th>
<th><strong>Audio-based threat detection:</strong> continuous audio monitoring, scream, distress-sound and wake-word detection, registered-voice verification and audio classification. <strong>Media evidence:</strong> audio and video recording; incident details are typed text and captured photots only. <strong>Cellular call answering:</strong> SOS voice works only inside the application. <strong>Contacts without the application:</strong> alerts, location and voice reach only trusted contacts who have installed the application and accepted the invite. <strong>Route planning:</strong> offline route calculation and walking routes; a driving route is obtained when the journey starts. <strong>Risk detection outside journeys:</strong> risk detection runs only during an active monitored journey. <strong>Training of AI model:</strong> User data never trains a model; risk detection learns each user’s patterns on the phone and uses rule-based scoring. <strong>Data export:</strong> users can view their incidents and settings in the application, but cannot download or export their data. <strong>Self-service account deletion:</strong> accounts are deleted only by an administrator.</th>
</tr>
</thead>
<tbody>
</tbody>
</table></td>
</tr>
<tr class="odd">
<td>Benefits</td>
<td><table>
<colgroup>
<col style="width: 1%" />
<col style="width: 98%" />
</colgroup>
<thead>
<tr class="header">
<th></th>
<th><strong>Safety users:</strong> help can be requested without a visible interaction, through discreet or hardware SOS. Help still comes when the user can’t respond, because an unanswered safety check escalates. Core safety functions keep working without internet, and alerts fall back to SMS. <strong>Fewer false alarms:</strong> a route deviation, delay or risk condition first asks the user whether they are safe, instead of alerting contacts straight away. <strong>Trusted contacts:</strong> they receive alerts and location only during an emergency, so they don’t need to watch the user’s location all the time. They can talk to the user through push-to-talk, and are told when the user is safe. <strong>Privacy:</strong> location and routine data stay on the phone by default. Location is shared only during an emergency, and only with the contacts the user selected. Administrators cannot see personal safety data. <strong>Target domain:</strong> people who commute, travel unfamiliar routes or use ride-hailing get one application that combines SOS, risk detection, journey monitoring and resilient communication.</th>
</tr>
</thead>
<tbody>
</tbody>
</table></td>
</tr>
</tbody>
</table>

## Modules

| **Module ID** | **Module Name** | **Description** | **Primary Actor or User** |
|---------------|-----------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------|
| M1 | Emergency Activation | Provides every way an emergency workflow can be started. An emergency can be triggered in four ways: **(1) Manual SOS** — the user presses the SOS control in the app, reachable in no more than two interactions; **(2) Hardware trigger** — a configured button pattern, such as multiple presses of the power button, available only where the device and operating system allow it; **(3) Discreet activation** — the user starts the emergency workflow without a prominent, visible SOS action, so help can be requested without drawing attention; **(4) Risk-based activation** — the system starts the workflow itself when M2 reports a configured high-risk condition. After an SOS or high-risk condition, a **safety check** asks the user to confirm whether they are safe or need help. If the user does not respond within the configured response period, the module **escalates** to a full emergency and hands over to M4 to alert trusted contacts. A manual SOS reaches the emergency state within 2 seconds. (FR-1 to FR-6) | Safety User; System (risk-based activation and escalation) |
| M2 | Context-Aware Risk Detection | Runs during an active monitored journey and decides whether the user's current situation differs enough from their normal context to need a safety response. It evaluates four indicators: **time of day**; **location familiarity**, judged against places the user has visited before or configured as familiar; **unusual movement**, meaning movement that differs from configured or expected behaviour; and **inactivity** that is relevant to the current situation. These indicators are combined into a single **risk state**. When the risk state reaches the configured threshold, M2 triggers a safety response through M1. The module does not label any place or time as inherently dangerous; it only detects changes from the user's own normal pattern. M2 decides the risk level only; it does not send alerts or start voice sessions, which belong to M4 and M5. (FR-7 to FR-12) | System (automated); Safety User (indirectly, through risk status, safety checks and preferences) |
| M3 | Smart Journey Monitoring | Lets the user **start** a monitored journey by entering a destination and **end** it when they arrive, each in no more than three interactions. During the journey it **tracks location** at least every 30 seconds and compares the user's position with the expected route. A **route deviation** is flagged when the user stays beyond the configured deviation distance, not on a momentary GPS jump. It **calculates the ETA** and keeps it updated, and flags a **significant delay** when progress falls behind by more than the configured threshold. A deviation or delay does not trigger an emergency directly; it starts a **safety check** (M1) so the user can confirm they are fine. Journey data is kept on the device while **offline** and **synced** to the backend once connectivity returns. (FR-13 to FR-21) | Safety User |
| M4 | Emergency Communication | Handles all communication with trusted contacts once an emergency is active. When internet is available, it sends **emergency alerts** through the backend as push notifications. When internet is not available, it **falls back to SMS**. Every alert includes the user's **current emergency location**. Alerts go to **the trusted contacts selected for SOS sharing**, failed alerts are **retried** according to configured rules, and the **status** of each attempt (sent, failed, pending or retrying) is tracked and shown to the user. The alert is prepared within 3 seconds of the emergency starting. (FR-22 to FR-27) | Safety User; Trusted Contacts (recipients) |
| | Instant SOS Voice Communication | Provides a real-time, **in-app voice channel** between the safety user and trusted contacts during an emergency. Only contacts the user has **authorized for SOS voice** can take part, and authorized contacts **join the session automatically**. Voice works as **push-to-talk**: the user holds a button to speak. A signaling service sets up the session and the audio travels over **WebRTC**, so an internet connection is required. The module **monitors the connection**, detects drops or failures, and **falls back** to the other emergency communication channels in M4 if the session cannot be established or maintained. It does not force-answer ordinary phone calls. (FR-28 to FR-35) | Safety User; Authorized Trusted Contacts |
| M6 | Evidence Capture and Security | Keeps a record of each emergency incident that can be stored, synced, reviewed and selectively shared. It **captures the location information** associated with the incident and lets the user **add incident details manually**, such as a description of what happened. Records are **stored on the device first**, so nothing is lost when offline, and are **synced** to the backend when connectivity is available. The user **controls who incident information is shared with** and can **retrieve and review** past incidents at any time. Audio and video recording, evidence timestamping, and the media-specific encryption tied to them are excluded. (FR-36 to FR-41) | Safety User |
| M7 | System Reliability and Failure Handling | A cross-cutting module that keeps the system working when the network, battery or individual components fail. It **detects connectivity changes**, keeps **critical safety functions running offline**, and **queues** operations that need the internet, such as alerts and syncs. Queued and failed operations are **retried** and **resumed automatically** when connectivity returns, without creating duplicate records. It **detects low battery** and applies the configured power-saving behaviour, **gracefully degrades** non-essential features to protect critical ones, and maintains the **operational status** of safety and communication components so the user can see what is working. A failure in a non-essential function never ends an active emergency or loses emergency data. (FR-42 to FR-49) | System (automated) |

## Definitions, Acronyms and Abbreviations

| **Term or Acronym** | **Definition** |
|--------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| ETA (Expected Time of Arrival) | The time the system expects the user to reach the destination of a monitored journey. It is calculated from the planned route and updated during the journey. |
| FCM (Firebase Cloud Messaging) | Google’s push notification service. It delivers emergency alerts to trusted contacts’ applications when the user’s phone has internet. |
| Monitored Journey | A trip to a destination the user chooses. During it, the system tracks the user’s location, checks for route deviation and delay, and runs risk detection. |
| Offline-First | A design approach in which critical safety functions run on the phone without internet. Data is synced to the backend when connectivity returns. |
| Push-to-Talk | A voice mode in which a participant holds a button to speak and releases it to listen. |
| Safety Check | A prompt asking the user to confirm they are safe or need help after a risk condition or journey anomaly. If the user doesn’t answer before the timer ends, the emergency starts. |
| Safety User | The primary user, who uses the application for their own protection. |
| SOS | An emergency request for help. The user starts it by pressing and holding the SOS button for 2 seconds, with the hardware button pattern, or through discreet activation. |
| Trusted Contact | A person a safety user has invited. Once they install the application and accept the invite, they receive alerts, location and SOS voice during an emergency. |
| WebRTC (Web Real-Time Communication) | An open standard for real-time audio between devices. The application uses it for in-app SOS voice. |

## Document Overview

The rest of this document is organized as follows. Chapter 2, Overall Description and Requirements Elicitation, describes the product's context as a new, standalone system made up of a mobile application, backend services, a server database and a web-based admin dashboard. It identifies the user classes and secondary actors, the operating environment, constraints, assumptions and dependencies, and the techniques used to identify requirements: use case analysis, event–response analysis, storyboarding and Figma prototyping. Chapter 3, Software Requirements Specification, specifies the functional requirements for modules M1 to M8, with a catalogue and a detailed specification of each requirement, and the use cases UC-01 to UC-14. It also covers the business rules, the non-functional requirements (reliability, usability, performance, security, maintainability, availability, compatibility and privacy) and the external interface requirements.

Chapter 4, System Design, explains the object-oriented design approach and the Scrum-based incremental process model. It then presents the client-server, offline-first and modular architecture, the design models, the data design, the human interface design, and the security, error-handling and logging design, and it ends with the risk analysis and sprint plan. Chapter 5, Implementation and Deployment, describes the algorithms behind the core functions in pseudocode, the external APIs and SDKs used, the REST API specification, the implemented user interface, and the deployment of the backend services. Chapter 6, Testing, Evaluation and Conclusion, reports unit, functional, business rule, integration and non-functional testing, with a test summary and defect log. It includes the requirements traceability matrix and closes with the conclusion, limitations and future enhancements. The References section lists the sources cited in the document in IEEE style, and the appendices contain the use case list, glossary, TBD list and sample test data.

**Chapter Summary**

This chapter introduced the system as a mobile personal safety application supported by backend services and a web-based admin dashboard. It stated the purpose and readers of this document and set the boundaries of the project, separating the committed functionality from excluded features such as audio-based threat detection. It presented the eight modules, M1 to M8, that make up the system, defined the key terms and abbreviations, and outlined the remaining chapters. The next chapter describes the product’s context, its users, its operating environment and the techniques used to identify its requirements.

# Chapter 2: Overall Description and Requirements Elicitation

This chapter presents the product context, anticipated users, operating environment, constraints, assumptions, dependencies, and techniques used to identify and validate requirements.

## 2.1 Product Perspective

The AI-Enabled Intelligent Personal Safety & Threat Detection System is a **new, standalone product**. It is not a replacement, extension or new version of an existing system. It is being developed as a Final Year Project in the BS Software Engineering program at Air University, Islamabad.

The product originates from a limitation of conventional emergency applications: they depend heavily on the user recognizing a threat and manually activating an SOS, and many depend on continuous internet connectivity. This system reduces that dependence. It combines manual emergency activation with context-aware risk detection and journey monitoring, and it performs critical safety operations locally on the user's mobile device.

The product consists of four parts:

1.  **Mobile application** for Android and iOS, used by safety users and their trusted contacts. It handles emergency activation, risk detection, journey monitoring, local storage of safety data and in-app voice communication.

2.  **Backend services**, which handle data synchronization, online emergency communication and the signaling needed to set up voice sessions.

3.  **Server database**, which stores synchronized user, contact, journey and incident data.

4.  **Admin dashboard**, a separate web application that administrators use for administrative operations. It is not part of the user-facing mobile application.

The system operates alongside the following external systems and services:

| **External entity** | **Relationship with the system** |
|--------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Safety User | Primary user. Activates SOS, starts and ends journeys, responds to safety checks, manages trusted contacts, privacy settings and incident details. |
| Trusted Contact | Receives emergency alerts, location information and SOS voice sessions through the application, which every trusted contact must install. When the safety user's phone has no internet, alerts arrive by SMS. |
| Administrator | Manages the platform through the separate web-based admin dashboard: user accounts, system health, alert delivery totals, sync status, security logs and system-wide default settings. Has no access to users' locations, journeys, incident details, trusted contacts or voice content. |
| Firebase Authentication | Authenticates users before they access protected account information and settings. |
| Firebase Cloud Messaging (FCM) | Delivers internet-based emergency push alerts to trusted contacts' devices. |
| Mapbox | Provides map display and route information used for journey monitoring and expected arrival time. |
| Device location services | Supply the user's location for journey tracking, risk detection and emergency location sharing. |

## 2.2 User Classes and Characteristics

Identify every anticipated user class and describe relevant skills, access level, frequency of use, responsibilities and interactions.

| **User Class or Actor** | **Description** | **Expected Skills** | **Main Responsibilities or Interactions** |
|---------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Safety User | Primary actor. A person who may face safety risks while commuting, travelling alone or using ride-hailing services. **Access:** own account and data only. **Use:** setup occasionally; journey monitoring per journey; emergency features when needed. | Basic smartphone use. | Registers and logs in; manages trusted contacts, preferences and consent; starts and ends journeys; activates SOS; responds to safety checks; uses SOS voice; manages incident information. |
| Trusted Contact | Primary actor. A person chosen by a safety user to receive emergency information; must have the application installed and a signed-in account. **Access:** only what the safety user authorizes. **Use:** only during an emergency. | Basic smartphone use: receiving app notifications and SMS, and joining a voice session. | Receives alerts by push or SMS; views shared emergency location; receives permitted incident information; joins authorized SOS voice sessions. |
| Administrator | Primary actor. Manages the platform through a separate web-based admin dashboard, not through the user-facing app. **Access:** basic account details with masked phone numbers, aggregated statistics, and system, sync and security logs; no access to locations, journeys, incident details, trusted contacts or voice content. **Use:** as required for administration and monitoring. | Familiarity with web-based dashboards and basic system administration. | Logs in securely; views, suspends, reactivates and deletes user accounts; monitors system health, alert delivery totals and sync status; reviews security logs; manages system-wide default settings. All admin actions are recorded in an activity log. |
| Firebase Authentication | Secondary actor. External authentication service. | Not applicable | Verifies user and administrator credentials and issues login tokens. |
| Firebase Cloud Messaging (FCM) | Secondary actor. External push notification service. | Not applicable | Delivers emergency push alerts to trusted contacts' devices. |
| Mapbox | Secondary actor. External map and routing service. | Not applicable | Provides maps, routes and arrival-time data for journey monitoring. |
| Device Location Services (GPS) | Secondary actor. Location hardware and services on the user's phone. | Not applicable | Provide the user's location for journey tracking, risk detection and emergency location sharing. |
| Device Hardware Button | Secondary actor. Physical button on the user's phone. | Not applicable | Triggers emergency activation through a configured press pattern. |
| Device SMS and Cellular Network | Secondary actor. The phone's SMS capability and mobile network. | Not applicable | Send and deliver emergency SMS alerts when internet is unavailable. |

Example user classes from a cafeteria ordering system are provided in Appendix A.

## 2.3 Operating Environment

Describe the hardware platform, operating systems and versions, client devices, browsers, servers, databases, networks, geographic locations and hosting organizations relevant to operation.

| **Environment Item** | **Specification or Version** | **Purpose** |
|---------------------------|------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------|
| Client hardware | Android and iOS smartphones with GPS, microphone and cellular (SIM) capability | Run the mobile application |
| Android operating system | Android 10 (API 29) or later; the app targets API 36 (Android 16) \[3\] | Primary mobile platform |
| iOS operating system | iOS 15 or later \[4\] | Secondary mobile platform |
| Mobile application | Flutter (Dart) \[5\] | One codebase for the Android and iOS apps |
| On-device database | SQLite via drift, encrypted with SQLCipher \[6\] | Stores safety data locally for offline operation |
| Admin dashboard | Web application built with React, Vite and TypeScript | Administrative operations |
| Web browsers | Current versions of Chrome, Edge, Firefox and Safari on desktop | Access the admin dashboard |
| Server | Single Linux virtual machine running Docker | Hosts all backend services |
| Backend runtime | Node.js 24 LTS with Express 5, written in TypeScript | REST APIs, data synchronization and emergency communication coordination |
| Real-time signaling | Socket.IO 4 \[7\] | Sets up SOS voice sessions |
| Voice communication | WebRTC (flutter_webrtc) with a coturn TURN server \[8\] | Real-time voice between safety users and trusted contacts |
| Server database | PostgreSQL 18 | Stores synchronized user, contact, journey and incident data |
| Authentication service | Firebase Authentication | Sign-in for users and administrators |
| Push notification service | Firebase Cloud Messaging (FCM) \[9\] | Delivers emergency push alerts |
| Maps and routing service | Mapbox \[10\] | Maps, routes and expected arrival time |
| Internet network | Wi-Fi or mobile data; HTTPS for APIs and secure WebSockets for signaling | Online communication, synchronization and voice |
| Cellular network | Active SIM card with cellular signal | Emergency SMS fallback without internet |
| Geographic location | Primary users in Pakistan | Target region for operation |
| Hosting organizations | Cloud provider for the Linux VM (to be selected based on latency from Pakistan); Google (Firebase); Mapbox | Run the hosted services the system depends on |

**Operating environment requirements**

- **OE-1:** The mobile application shall operate on Android 10 (API 29) and later.

- **OE-2:** The mobile application shall operate on iOS 15 and later.

- **OE-3:** The admin dashboard shall operate correctly on current versions of Chrome, Edge, Firefox and Safari on desktop.

- **OE-4:** The backend services shall run in Docker containers on a single Linux virtual machine.

- **OE-5:** Client–server communication shall use HTTPS, and real-time signaling shall use secure WebSockets.

- **OE-6:** Critical safety functions shall continue to operate on the device without internet connectivity.

- **OE-7:** Emergency SMS fallback shall depend only on cellular network coverage, not on internet connectivity.

- **OE-8:** The backend hosting region shall be selected based on network latency from Pakistan.

## 2.4 Design and Implementation Constraints, Assumptions and Dependencies

Describe factors that restrict design or implementation options, with a rationale for each. These may include mandated languages, frameworks, libraries, databases, devices, standards, payment providers, data formats, policies, legal requirements, budget or schedule limits.

- **CON-1:** The mobile application shall be developed with Flutter (Dart) for Android and iOS.

- **CON-2:** On-device data shall be stored in SQLite via drift, encrypted with SQLCipher.

- **CON-3:** The backend shall be developed with Node.js 24 LTS and Express 5 in TypeScript.

- **CON-4:** Server data shall be stored in PostgreSQL 18.

- **CON-5:** User and administrator authentication shall use Firebase Authentication, with the admin role assigned through Firebase custom claims.

- **CON-6:** Push notifications shall be delivered through Firebase Cloud Messaging.

- **CON-7:** SOS voice communication shall use in-app WebRTC (flutter_webrtc) with Socket.IO 4 signaling and a coturn TURN server, and shall not force-answer ordinary cellular calls.

- **CON-8:** Maps and routing shall use Mapbox.

- **CON-9:** The admin dashboard shall be a separate web application built with React, Vite and TypeScript.

- **CON-10:** Backend services shall run in Docker containers on a single Linux virtual machine.

- **CON-11:** Critical safety functions shall operate locally on the device without internet connectivity.

- **CON-12:** The system shall request runtime permissions and shall not bypass platform permission controls.

- **CON-13:** Background location tracking on Android shall run in a foreground service of type location, started while the app is visible or after background location permission has been granted, because apps targeting Android 12 and later cannot start foreground services from the background except in specific exempt cases.

- **CON-14:** The Android application shall target API level 36.

- **CON-15:** Administrators shall not access users' locations, journeys, incident details, trusted contacts or voice content.

- **CON-16:** Context-aware risk detection shall combine on-device learning of each user's normal patterns with rule-based risk scoring, which shall also cover new users while their pattern is still being learned.

- **CON-17:** During the FYP, the Android application shall be distributed by direct installation on test devices, not through Google Play.

- **CON-18:** The project shall be completed by a team of three within FYP2 and FYP3 (7th and 8th semesters).

State assumptions that are believed to be true but are not guaranteed, and identify external systems, datasets, services, hardware, approvals or teams on which the project depends.

| **ID** | **Type** | **Statement** | **Rationale or Source** | **Impact if Invalid** |
|--------|-----------------------|------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------|
| ASM-1 | Assumption | Users have basic familiarity with smartphones. | Original project document. | More onboarding and in-app guidance would be needed. |
| ASM-2 | Assumption | Users do not revoke required permissions in the phone's settings after onboarding. | All required permissions are granted during onboarding (BR-16). | The application is blocked until the permission is restored; an active emergency or journey continues until it ends (FR-55). |
| ASM-3 | Assumption | Device location data is accurate enough to detect route deviations. | Journey monitoring depends on device location. | False or missed deviation alerts and safety checks. |
| ASM-4 | Assumption | The device operating system allows background location tracking during an active journey once permissions are granted. | Journey and risk monitoring run while the app is in the background. | Monitoring may stop when the app is not in the foreground. |
| ASM-5 | Assumption | Each safety user configures at least one trusted contact with a valid phone number. | Emergency alerts need recipients. | Emergency alerts cannot be delivered. |
| ASM-6 | Assumption | Cellular coverage is available when internet is not, so SMS fallback can be used. | SMS fallback depends on the cellular network. | Alerts are queued until a network becomes available. |
| ASM-7 | Assumption | Each user's location and movement patterns are regular enough for the app to learn what is normal for them. | Learning-based detection flags deviations from each user's own pattern. | More false alarms or missed risks; rule-based scoring remains as a fallback. |
| ASM-8 | Assumption | During a new user's initial learning period, rule-based scoring provides adequate risk detection. | Learned patterns need time to form. | New users get less accurate risk detection at first. |
| DEP-1 | Dependency (service) | Firebase Authentication and Firebase Cloud Messaging (Google). | Sign-in and emergency push alerts. | Users cannot sign in, and push alerts fail; SMS fallback remains available. |
| DEP-2 | Dependency (service) | Mapbox maps and routing service. | Map display, routes and expected arrival time. | Map display and route-based journey features are unavailable. |
| DEP-3 | Dependency (hosting) | Cloud provider hosting the Linux virtual machine (to be selected). | Runs all backend services. | Sync, push alerts and voice fail; on-device safety functions and SMS continue. |
| DEP-4 | Dependency (hardware) | Device hardware and operating system services: GPS, microphone, SMS, notifications and hardware buttons. | Required by location, voice, SMS, alert and hardware trigger features. | The corresponding features are unavailable. |
| DEP-5 | Dependency (network) | Mobile network operators. | Deliver emergency SMS alerts. | SMS alerts are not delivered. |
| DEP-6 | Dependency (service) | Codemagic cloud build service. | Builds the iOS application. | iOS builds are blocked; Android development is unaffected. |
| DEP-7 | Dependency (data) | Test journey data: recorded or simulated GPS routes with planned deviations, delays and stops. | No external training dataset is needed, but test data is still required to tune thresholds and evaluate risk detection. | Thresholds can't be tuned, and risk detection performance can't be reported. |

## 2.5 Requirement Identifying Techniques

| **Technique** | **Stakeholders or Source** | **Purpose** | **Evidence or Output** |
|-------------------------|---------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------|
| Use case analysis | Safety users, trusted contacts, administrators | Captures how each actor interacts with the system in an interactive mobile application | Use case model and use case diagram |
| Event–response analysis | System behavior identified from the requirements | Captures background behavior that happens without direct user action, such as location updates, route deviation, delay, inactivity, connectivity changes, low battery and safety check timeouts | Event–response table |
| Storyboarding | Development team, based on the main user workflows | Visualizes interface-intensive emergency workflows, from setup through SOS activation to resolution | Storyboard of the main application scenes |
| Prototyping (Figma) | Development team, based on the UI design and storyboard | Shows screen layouts and navigation before development, so interface requirements can be checked early | Figma prototype of the application screens |

### Stakeholders

- **Safety users:** primary users of the mobile application

- **Trusted contacts:** recipients of emergency alerts, location and voice sessions

- **Administrators:** users of the web-based admin dashboard

- **Development team:** three members responsible for requirements, design, development and testing

- **Project supervisor:** reviews and guides the project

- **University evaluation stakeholders:** assess the project as a Final Year Project

**Chapter Summary**

This chapter described the system as a new, standalone product consisting of a mobile application, backend services, a server database and a web-based admin dashboard. It identified safety users, trusted contacts and administrators as the user classes, along with the secondary actors: Firebase Authentication, Firebase Cloud Messaging, Mapbox, device location services, device SMS and the device hardware button. It specified the operating environment, including Android 10 to Android 16, iOS 15 and later, current desktop browsers and a single Linux virtual machine. It also recorded the constraints, assumptions and dependencies that shape the design. Finally, it explained the elicitation techniques used: use case analysis, event–response analysis, storyboarding and Figma prototyping. The next chapter specifies the functional and non-functional requirements identified through these techniques.

# Chapter 3: Software Requirements Specification

This chapter specifies functional requirements, use cases, business rules, quality requirements and external interfaces. Requirements must be uniquely identified, clear, feasible, testable and traceable.

## 3.1 Functional Requirement Catalogue

Priorities are assigned as follows:

- **High:** needed to get help to the user, to keep working offline, or to meet security and privacy requirements. The system can't be released without these.

- **Medium:** improves detection, communication or recovery, but the core emergency path works without it.

- **Low:** a convenience feature.

| **FR ID** | **Feature or Module** | **Requirement Title** | **Priority** | **Dependencies** |
|-----------|----------------------------------------------|-----------------------------------------------|--------------|---------------------------------|
| FR-1 | M1 – Emergency Activation | Manual SOS | High | FR-51, FR-52 |
| FR-2 | M1 – Emergency Activation | Hardware Activation Pattern | Medium | FR-1, FR-51, DEP-4 |
| FR-3 | M1 – Emergency Activation | Discreet Emergency Activation | Medium | FR-1 |
| FR-4 | M1 – Emergency Activation | Emergency Activation from High-Risk Condition | High | FR-11, FR-12 |
| FR-5 | M1 – Emergency Activation | Safety Check | High | FR-1, FR-4 |
| FR-6 | M1 – Emergency Activation | Escalation for Unacknowledged Safety Check | High | FR-5, FR-51 |
| FR-7 | M2 – Context-Aware Risk Detection | Time-Based Risk Evaluation | High | FR-13 |
| FR-8 | M2 – Context-Aware Risk Detection | Location Familiarity Evaluation | High | FR-13, FR-50, DEP-4 |
| FR-9 | M2 – Context-Aware Risk Detection | Unusual Movement Pattern Detection | High | FR-13, FR-50, DEP-4 |
| FR-10 | M2 – Context-Aware Risk Detection | Risk-Related Inactivity Detection | High | FR-13, FR-50, DEP-4 |
| FR-11 | M2 – Context-Aware Risk Detection | Contextual Risk State | High | FR-7, FR-8, FR-9, FR-10, FR-13 |
| FR-12 | M2 – Context-Aware Risk Detection | Safety Response from Risk State | High | FR-11, FR-4, FR-13 |
| FR-13 | M3 – Smart Journey Monitoring | Start Monitored Journey | High | FR-50, DEP-2 |
| FR-14 | M3 – Smart Journey Monitoring | End Monitored Journey | High | FR-13 |
| FR-15 | M3 – Smart Journey Monitoring | Track Journey Location | High | FR-13, FR-50, DEP-4 |
| FR-16 | M3 – Smart Journey Monitoring | Detect Route Deviation | High | FR-15, DEP-2 |
| FR-17 | M3 – Smart Journey Monitoring | Calculate Expected Arrival Time | High | FR-15, DEP-2 |
| FR-18 | M3 – Smart Journey Monitoring | Detect Significant Journey Delay | High | FR-17 |
| FR-19 | M3 – Smart Journey Monitoring | Initiate Safety Check for Journey Anomaly | High | FR-5, FR-16, FR-18 |
| FR-20 | M3 – Smart Journey Monitoring | Maintain Journey Data Offline | High | FR-13, FR-42 |
| FR-21 | M3 – Smart Journey Monitoring | Synchronize Journey Data | Medium | FR-20, FR-48 |
| FR-22 | M4 – Emergency Communication | Internet-Based Emergency Alert | High | FR-42, FR-52, DEP-1 |
| FR-23 | M4 – Emergency Communication | SMS Emergency Alert | High | FR-42, FR-50, FR-52, DEP-5 |
| FR-24 | M4 – Emergency Communication | Emergency Location Sharing | High | FR-22, FR-23, FR-52, DEP-4 |
| FR-25 | M4 – Emergency Communication | Retry Failed Emergency Alert | High | FR-27, FR-45 |
| FR-26 | M4 – Emergency Communication | Multiple Trusted Contacts | Medium | FR-52 |
| FR-27 | M4 – Emergency Communication | Emergency Alert Status | High | FR-22, FR-23 |
| FR-28 | M5 – Instant SOS Voice Communication | Initiate SOS Voice Communication | Medium | FR-1, FR-30 |
| FR-29 | M5 – Instant SOS Voice Communication | Establish Push-to-Talk Voice Session | Medium | FR-28, FR-50 |
| FR-30 | M5 – Instant SOS Voice Communication | Authorize Trusted Contact for SOS Voice | Medium | FR-52 |
| FR-31 | M5 – Instant SOS Voice Communication | Automatic Session Joining | Low | FR-29, FR-30 |
| FR-32 | M5 – Instant SOS Voice Communication | Real-Time Voice Transmission | Medium | FR-29 |
| FR-33 | M5 – Instant SOS Voice Communication | Monitor SOS Voice Session | Medium | FR-29 |
| FR-34 | M5 – Instant SOS Voice Communication | Handle Voice Connection Failure | Medium | FR-33 |
| FR-35 | M5 – Instant SOS Voice Communication | Communication Fallback | Medium | FR-34, FR-22, FR-23 |
| FR-36 | M6 – Evidence Capture and Security | Capture Emergency Location Information | High | FR-1, FR-50, DEP-4 |
| FR-37 | M6 – Evidence Capture and Security | Store Emergency Incident Information Locally | High | FR-36 |
| FR-38 | M6 – Evidence Capture and Security | Record User-Provided Incident Details | Medium | FR-37 |
| FR-39 | M6 – Evidence Capture and Security | Synchronize Incident Information | Medium | FR-37, FR-44, FR-48 |
| FR-40 | M6 – Evidence Capture and Security | Manage Incident Information Sharing | Medium | FR-37, FR-39, FR-52, FR-57 |
| FR-41 | M6 – Evidence Capture and Security | Retrieve Stored Incident Information | Medium | FR-37, FR-39, FR-53 |
| FR-42 | M7 – System Reliability and Failure Handling | Network Connectivity Detection | High | — |
| FR-43 | M7 – System Reliability and Failure Handling | Offline Critical Functions | High | FR-42 |
| FR-44 | M7 – System Reliability and Failure Handling | Queue Connectivity-Dependent Operations | High | FR-42 |
| FR-45 | M7 – System Reliability and Failure Handling | Retry Failed Operations | High | FR-44 |
| FR-46 | M7 – System Reliability and Failure Handling | Low-Battery Detection | Medium | FR-51 |
| FR-47 | M7 – System Reliability and Failure Handling | Graceful Degradation | Medium | FR-46 |
| FR-48 | M7 – System Reliability and Failure Handling | Connectivity Recovery | High | FR-42, FR-44 |
| FR-49 | M7 – System Reliability and Failure Handling | Operational Status | Medium | FR-42, FR-46 |
| FR-50 | M8 – Privacy and Consent Management | Required Permissions | High | — |
| FR-51 | M8 – Privacy and Consent Management | Safety Feature Preferences | High | FR-53 |
| FR-52 | M8 – Privacy and Consent Management | Trusted Contact Management | High | FR-50, FR-53 |
| FR-53 | M8 – Privacy and Consent Management | User Authentication | High | DEP-1 |
| FR-54 | M8 – Privacy and Consent Management | Incident Information Sharing | Medium | FR-40, FR-52, FR-53, FR-57 |
| FR-55 | M8 – Privacy and Consent Management | Permission Denial | High | FR-50 |
| FR-56 | M8 – Privacy and Consent Management | Data Transmission Minimization | High | — |
| FR-57 | M8 – Privacy and Consent Management | Consent Settings | High | FR-52, FR-53 |
| FR-58 | M8 – Privacy and Consent Management | Learned Profile Backup and Restore | Medium | FR-8, FR-9, FR-10, FR-53, FR-57 |

## 3.2 Functional Requirement Specification

| **Attribute** | **Required Information** |
|---------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-1 |
| Title | Manual SOS |
| Requirement | The safety user shall be able to manually activate an SOS emergency workflow from the application, and to end an active emergency by selecting “I’m safe” and confirming. **Valid input:** when SOS is activated from the primary emergency interface, the system shall enter the emergency state and perform the configured emergency response actions. When the user selects “I’m safe” and confirms, the system shall end the emergency state, record the end time on the incident, and tell the trusted contacts selected for SOS sharing that the user is safe, through the application, or by SMS when the phone has no internet. **Invalid input:** if no trusted contact is selected for SOS sharing, the system shall still enter the emergency state and shall tell the user what is missing and how to fix it. Selecting “I’m safe” without confirming shall not end the emergency. **Error condition:** if a required communication channel is unavailable, the system shall use the applicable fallback and queue eligible operations. |
| Source | Use case analysis (UC-02 Activate Manual SOS); Safety User |
| Rationale | Gives the user a direct, reliable way to request help. |
| Business Rule | BR-5, BR-6, BR-7, BR-14 |
| Dependencies | FR-51, FR-52 |
| Priority | High |
| Acceptance Criteria | SOS can be activated with no more than two interactions from the primary emergency interface (USE-1). The system enters the emergency state within 2 seconds in at least 95% of controlled tests (PER-1). At least 99 of 100 valid activations succeed (REL-1). The emergency state and available actions are displayed within 3 seconds (USE-2). Selecting “I’m safe” and confirming ends the emergency, records the end time, and the selected contacts are told the user is safe. Cancelling the confirmation leaves the emergency active. |

| **Attribute** | **Required Information** |
|---------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-2 |
| Title | Hardware Activation Pattern |
| Requirement | Where the device and operating system permit it, the system shall start the emergency activation workflow when the safety user performs the configured hardware activation pattern, such as a power-button multi-press pattern. **Valid input:** when the configured pattern is detected, the system shall start the same emergency workflow as FR-1. **Invalid input:** a button sequence that does not match the configured pattern shall not start an emergency. **Error condition:** if the device cannot capture the hardware event, the system shall not report an activation, and the user can use another activation method. |
| Source | Use case analysis (UC-03 Trigger Hardware SOS); Safety User |
| Rationale | Lets the user request help without opening the app or looking at the screen. |
| Business Rule | None |
| Dependencies | FR-1, FR-51, DEP-4 |
| Priority | Medium |
| Acceptance Criteria | On a supported device, performing the configured pattern starts the emergency workflow. A non-matching button sequence starts nothing. On a device that cannot capture the event, no activation is reported. |

| **Attribute** | **Required Information** |
|---------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-3 |
| Title | Discreet Emergency Activation |
| Requirement | The safety user shall be able to start the emergency workflow without a prominent visible emergency interaction. **Valid input:** when the discreet activation action is performed, the system shall start the emergency workflow while keeping visible indication to a minimum. **Invalid input:** an incomplete or unrecognized discreet action shall not start an emergency. **Error condition:** if a required communication channel is unavailable, the system shall use the applicable fallback and queue eligible operations, as in FR-1. |
| Source | Safety User needs identified in the problem statement |
| Rationale | A user may be unable to interact visibly with the phone during a threatening situation. |
| Business Rule | None |
| Dependencies | FR-1 |
| Priority | Medium |
| Acceptance Criteria | Performing the discreet action starts the emergency workflow without opening a prominent emergency screen. An incomplete or unrecognized action starts nothing. |

| **Attribute** | **Required Information** |
|---------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-4 |
| Title | Emergency Activation from High-Risk Condition |
| Requirement | When context-aware risk detection identifies a configured high-risk condition that requires automated action, the system shall initiate the emergency or safety-response workflow. **Valid input:** when the risk state reaches the configured threshold, the system shall start the safety check (FR-5) or the emergency workflow, according to configuration. **Invalid input:** a risk state below the threshold shall not start a workflow, and monitoring shall continue. **Error condition:** if a permission needed by a risk indicator has been revoked after onboarding, that indicator shall be unavailable and the user shall be informed (FR-55). |
| Source | Use case analysis (UC-04 Detect Contextual Risk); event–response analysis |
| Rationale | Reduces dependence on the user recognizing a threat and pressing SOS manually. |
| Business Rule | BR-1, BR-12 |
| Dependencies | FR-11, FR-12 |
| Priority | High |
| Acceptance Criteria | In a test scenario where the risk state crosses the configured threshold, the safety workflow starts. In a scenario that stays below the threshold, no workflow starts. |

| **Attribute** | **Required Information** |
|---------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-5 |
| Title | Safety Check |
| Requirement | After an SOS activation or a configured high-risk condition that requires user confirmation, the system shall display a safety check that lets the user confirm they are safe or request assistance. **Valid input:** if the user confirms they are safe, the system shall record the response and continue monitoring; if the user requests assistance, the system shall enter the emergency workflow and start emergency communication. **Invalid input:** if no response is received within the configured period, the system shall handle it as described in FR-6. |
| Source | Use case analysis (UC-07 Respond to Safety Check); Safety User |
| Rationale | Ensures an anomaly is not automatically treated as an emergency before the user can confirm their condition. |
| Business Rule | BR-1 |
| Dependencies | FR-1, FR-4 |
| Priority | High |
| Acceptance Criteria | The safety check appears after each trigger that requires confirmation. A "safe" response is recorded and monitoring continues. An "assistance" response starts emergency communication. |

| **Attribute** | **Required Information** |
|---------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-6 |
| Title | Escalation for Unacknowledged Safety Check |
| Requirement | When the user does not respond to a safety check within the configured response period, the system shall escalate the emergency workflow and start the configured emergency communication actions. **Valid input:** when the response period expires with no response, the system shall escalate. **Invalid input:** a response received before the period expires shall cancel escalation. **Error condition:** if emergency communication is unavailable at escalation, the system shall use SMS fallback (FR-23) and queue eligible operations (FR-44). |
| Source | Use case analysis (UC-07 Respond to Safety Check, no-response flow); Safety User |
| Rationale | Gets help to a user who may be unable to respond. |
| Business Rule | BR-1, BR-2, BR-5 |
| Dependencies | FR-5, FR-51 |
| Priority | High |
| Acceptance Criteria | With no response, escalation starts when the configured period ends. A response before the period ends prevents escalation. The emergency alert is generated within 3 seconds of escalation, excluding network transmission time (PER-4). |

| **Attribute** | **Required Information** |
|---------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-7 |
| Title | Time-Based Risk Evaluation |
| Requirement | During an active monitored journey, the system shall use the current time of day as one input to the risk-detection process. **Valid input:** the system shall compare the current time with the user's learned or configured routine and pass the result to the contextual risk state (FR-11). **Invalid input:** Not applicable. **Error condition:** Not applicable. |
| Source | Use case analysis (UC-04 Detect Contextual Risk); event–response analysis |
| Rationale | Time of day helps judge whether the current situation matches the user's usual routine. |
| Business Rule | BR-12 |
| Dependencies | FR-13 |
| Priority | High |
| Acceptance Criteria | With test journey data, the same activity at a time outside the user's usual routine produces a different time-based indicator than at a usual time. |

| **Attribute** | **Required Information** |
|---------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-8 |
| Title | Location Familiarity Evaluation |
| Requirement | During an active monitored journey, the system shall evaluate whether the user's current location is familiar, based on learned historical or configured location patterns. **Valid input:** when a location update is received, the system shall classify it as familiar or unfamiliar. Until enough history is learned, it shall use configured patterns and rule-based scoring. **Invalid input:** Not applicable. **Error condition:** if location is unavailable, the familiarity indicator shall be marked unavailable until location returns. If the location permission has been revoked, the user shall be informed (FR-55). |
| Source | Use case analysis (UC-04 Detect Contextual Risk); event–response analysis |
| Rationale | Being in an unfamiliar place is a change from the user's normal context. |
| Business Rule | BR-12 |
| Dependencies | FR-13, FR-50, DEP-4 |
| Priority | High |
| Acceptance Criteria | With test journey data, a location inside a learned or configured familiar place is classified as familiar, and a location outside all familiar places is classified as unfamiliar. |

| **Attribute** | **Required Information** |
|---------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-9 |
| Title | Unusual Movement Pattern Detection |
| Requirement | During an active monitored journey, the system shall analyze available movement and location information to identify movement that differs from the user's configured or expected behavior. **Valid input:** movement that differs from the learned or expected pattern shall be flagged as a movement anomaly. **Invalid input:** movement that matches the user's normal pattern shall not be flagged. **Error condition:** if location is unavailable, the movement indicator shall be marked unavailable. If the location permission has been revoked, the user shall be informed (FR-55). |
| Source | Use case analysis (UC-04 Detect Contextual Risk); event–response analysis |
| Rationale | Unusual movement may indicate an abnormal situation. |
| Business Rule | BR-12 |
| Dependencies | FR-13, FR-50, DEP-4 |
| Priority | High |
| Acceptance Criteria | With test journey data, a planned unusual movement is flagged as an anomaly, and normal movement is not flagged. |

| **Attribute** | **Required Information** |
|---------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-10 |
| Title | Risk-Related Inactivity Detection |
| Requirement | During an active monitored journey, the system shall identify inactivity that may be relevant to the user's current safety context. **Valid input:** when the user's movement stops for longer than expected in the current context, the system shall flag an inactivity indicator. **Invalid input:** a stop that the learned or configured context marks as normal shall not be flagged. **Error condition:** if location is unavailable, the inactivity indicator shall be marked unavailable. If the location permission has been revoked, the user shall be informed (FR-55). |
| Source | Use case analysis (UC-04 Detect Contextual Risk); event–response analysis |
| Rationale | Unexpected inactivity may mean the user is unable to act. |
| Business Rule | BR-12 |
| Dependencies | FR-13, FR-50, DEP-4 |
| Priority | High |
| Acceptance Criteria | With test journey data, an unexpected stop is flagged as inactivity, and a stop marked as normal for that context is not flagged. |

| **Attribute** | **Required Information** |
|---------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-11 |
| Title | Contextual Risk State |
| Requirement | During an active monitored journey, the system shall maintain a contextual risk state based on the applicable risk indicators: time of day, location familiarity, movement and inactivity. **Valid input:** when any indicator changes, the system shall update the risk state by combining learned-pattern results with rule-based scoring. **Invalid input:** if an indicator is unavailable, the risk state shall be calculated from the remaining available indicators. **Error condition:** if no indicators are available, the risk state shall be marked unavailable. |
| Source | Use case analysis (UC-04 Detect Contextual Risk); event–response analysis |
| Rationale | Combining several indicators avoids reacting to a single signal on its own. |
| Business Rule | BR-12 |
| Dependencies | FR-7, FR-8, FR-9, FR-10, FR-13 |
| Priority | High |
| Acceptance Criteria | With test journey data, the risk state updates whenever an indicator changes. With one indicator unavailable, the risk state is still calculated from the others. With no indicators available, the risk state is shown as unavailable. |

| **Attribute** | **Required Information** |
|---------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-12 |
| Title | Safety Response from Risk State |
| Requirement | During an active monitored journey, when the contextual risk state reaches the threshold that requires action, the system shall initiate the configured safety response through emergency activation (FR-4). **Valid input:** when the threshold is reached, the system shall start the safety response, beginning with a safety check. **Invalid input:** a risk state below the threshold shall not start a safety response. **Error condition:** Not applicable. |
| Source | Use case analysis (UC-04 Detect Contextual Risk); event–response analysis |
| Rationale | Turns the risk assessment into action. Risk detection decides the risk state, and emergency activation carries out the response. |
| Business Rule | BR-1 |
| Dependencies | FR-11, FR-4, FR-13 |
| Priority | High |
| Acceptance Criteria | With test journey data, crossing the threshold starts a safety check. Staying below the threshold starts nothing. |

| **Attribute** | **Required Information** |
|---------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-13 |
| Title | Start Monitored Journey |
| Requirement | The safety user shall be able to start a monitored journey by entering or selecting a destination and any other information required to define the journey. **Valid input:** when a valid destination is provided and the user starts monitoring, the system shall obtain the route, store the active journey state, including the planned route, on the device and begin location monitoring. From then on, journey monitoring shall not require internet connectivity. **Invalid input:** if no destination is provided, or the destination cannot be found, the system shall not start the journey and shall tell the user what to correct. **Error condition:** if the route cannot be obtained at journey start, for example because there is no internet connection, the system shall not start the journey and shall tell the user to connect and try again. |
| Source | Use case analysis (UC-05 Start Monitored Journey); Safety User |
| Rationale | Lets the user ask the system to watch over a specific trip. |
| Business Rule | None |
| Dependencies | FR-50, DEP-2 |
| Priority | High |
| Acceptance Criteria | A journey can be started with no more than three interactions from the journey interface (USE-4). After starting, the planned route is stored on the device and location monitoring begins. With no internet at start, the journey does not start and a recovery instruction is shown. A missing or unknown destination does not start a journey. |

| **Attribute** | **Required Information** |
|---------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-14 |
| Title | End Monitored Journey |
| Requirement | The safety user shall be able to end an active monitored journey. **Valid input:** when the user ends the journey, the system shall stop journey location tracking and record the end of the journey. **Invalid input:** when no journey is active, the end option shall not be available. **Error condition:** if the journey is ended while offline, the end of the journey shall be stored on the device and synchronized later (FR-20, FR-21). |
| Source | Use case analysis (UC-05 Start Monitored Journey); Safety User |
| Rationale | Gives the user control over when monitoring stops. |
| Business Rule | None |
| Dependencies | FR-13 |
| Priority | High |
| Acceptance Criteria | A journey can be ended with no more than three interactions from the journey interface (USE-4). After ending, journey location tracking stops. |

| **Attribute** | **Required Information** |
|---------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-15 |
| Title | Track Journey Location |
| Requirement | While a monitored journey is active, the system shall track the user's available location through a foreground location service, without requiring internet connectivity. **Valid input:** when location services provide a valid location, the system shall record it on the device and update journey progress. **Invalid input:** a reading that location services do not report as valid shall not be used. **Error condition:** if location is unavailable, tracking shall resume when location returns. If the location permission has been revoked, the user shall be informed (FR-55). |
| Source | Use case analysis (UC-06 Monitor Journey); event–response analysis |
| Rationale | All journey checks depend on knowing where the user is. |
| Business Rule | None |
| Dependencies | FR-13, FR-50, DEP-4 |
| Priority | High |
| Acceptance Criteria | During an active journey, location is updated at intervals of no more than 30 seconds when a valid location is available (PER-2), including while the app is in the background and without internet. An ongoing notification is shown while the journey is active. |

| **Attribute** | **Required Information** |
|---------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-16 |
| Title | Detect Route Deviation |
| Requirement | During an active journey, the system shall compare the user's current location with the planned route and identify a route deviation when the location remains beyond the configured deviation threshold. **Valid input:** when the location stays beyond the threshold, the system shall identify a route deviation. **Invalid input:** a location within the threshold, or a single reading beyond it, shall not be identified as a deviation. **Error condition:** if location is unavailable, deviation shall not be evaluated until location returns. |
| Source | Use case analysis (UC-06 Monitor Journey); event–response analysis |
| Rationale | A significant departure from the planned route may indicate an unsafe situation. |
| Business Rule | BR-1, BR-2, BR-3 |
| Dependencies | FR-15, DEP-2 |
| Priority | High |
| Acceptance Criteria | Each new location is evaluated within 2 seconds of being received (PER-3). With test journey data, a planned deviation is identified, and a single out-of-route reading is not. Deviation detection keeps working when internet is disconnected after the journey starts. |

| **Attribute** | **Required Information** |
|---------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-17 |
| Title | Calculate Expected Arrival Time |
| Requirement | The system shall calculate and maintain the expected arrival time of an active journey, using the current location, destination and available route information. **Valid input:** when the location updates, the system shall recalculate the expected arrival time. **Invalid input:** Not applicable. **Error condition:** if updated route information is unavailable, the system shall continue using the route information stored at journey start. |
| Source | Use case analysis (UC-06 Monitor Journey); event–response analysis |
| Rationale | The expected arrival time is needed to detect significant delays. |
| Business Rule | None |
| Dependencies | FR-15, DEP-2 |
| Priority | High |
| Acceptance Criteria | With test journey data, the expected arrival time is shown after the journey starts and updates as the location changes. |

| **Attribute** | **Required Information** |
|---------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-18 |
| Title | Detect Significant Journey Delay |
| Requirement | The system shall compare journey progress with the expected arrival time and identify a significant delay when the configured delay threshold is exceeded. **Valid input:** when progress falls behind by more than the threshold, the system shall identify a significant delay. **Invalid input:** a delay within the threshold shall not be identified. **Error condition:** if the expected arrival time is unavailable, delay detection shall be marked unavailable. |
| Source | Use case analysis (UC-06 Monitor Journey); event–response analysis |
| Rationale | An unusual delay may indicate the user has been stopped or diverted. |
| Business Rule | BR-1, BR-2, BR-4 |
| Dependencies | FR-17 |
| Priority | High |
| Acceptance Criteria | With test journey data, a planned delay beyond the threshold is identified, and a delay within the threshold is not. |

| **Attribute** | **Required Information** |
|---------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-6 |
| Title | Escalation for Unacknowledged Safety Check |
| Requirement | When the user does not respond to a safety check within the configured response period, the system shall escalate the emergency workflow and start the configured emergency communication actions. **Valid input:** when the response period expires with no response, the system shall escalate. **Invalid input:** a response received before the period expires shall cancel escalation. **Error condition:** if emergency communication is unavailable at escalation, the system shall use SMS fallback (FR-23) and queue eligible operations (FR-44). |
| Source | Use case analysis (UC-07 Respond to Safety Check, no-response flow); Safety User |
| Rationale | Gets help to a user who may be unable to respond. |
| Business Rule | BR-1, BR-2, BR-5 |
| Dependencies | FR-5, FR-51 |
| Priority | High |
| Acceptance Criteria | With no response, escalation starts when the configured period ends. A response before the period ends prevents escalation. The emergency alert is generated within 3 seconds of escalation, excluding network transmission time (PER-4). |

| **Attribute** | **Required Information** |
|---------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-19 |
| Title | Initiate Safety Check for Journey Anomaly |
| Requirement | When a significant route deviation or journey delay is detected, the system shall start a safety check that lets the user confirm they are safe or request assistance. **Valid input:** a detected deviation or delay shall start a safety check (FR-5). **Invalid input:** Not applicable. **Error condition:** if the user does not respond, the system shall escalate as described in FR-6. |
| Source | Use case analysis (UC-06 Monitor Journey); event–response analysis |
| Rationale | Confirms the user's condition before treating a journey anomaly as an emergency. |
| Business Rule | BR-1 |
| Dependencies | FR-5, FR-16, FR-18 |
| Priority | High |
| Acceptance Criteria | With test journey data, a planned deviation starts a safety check, and a planned delay starts a safety check. |

| **Attribute** | **Required Information** |
|---------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-20 |
| Title | Maintain Journey Data Offline |
| Requirement | The system shall keep the active journey state and journey data on the device while there is no internet connection. **Valid input:** when connectivity is lost during a journey, monitoring shall continue and journey data shall be stored on the device. **Invalid input:** Not applicable. **Error condition:** if the app restarts during a journey, the stored journey data shall be preserved. |
| Source | Use case analysis (UC-12 Synchronize Offline Data); event–response analysis |
| Rationale | Journeys often pass through areas with weak or no connectivity. |
| Business Rule | None |
| Dependencies | FR-13, FR-42 |
| Priority | High |
| Acceptance Criteria | Journey monitoring continues in 100% of controlled tests without internet (REL-3). Stored journey data is preserved in 100% of tested app restarts (REL-2). |

| **Attribute** | **Required Information** |
|---------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-21 |
| Title | Synchronize Journey Data |
| Requirement | After connectivity is restored, the system shall synchronize eligible journey data stored on the device with the backend. **Valid input:** when connectivity returns, eligible journey data shall be sent to the backend. **Invalid input:** Not applicable. **Error condition:** if sending fails, the data shall stay queued for retry. |
| Source | Use case analysis (UC-12 Synchronize Offline Data); event–response analysis |
| Rationale | Keeps the server copy of journey data complete after offline periods. |
| Business Rule | BR-13 |
| Dependencies | FR-20, FR-48 |
| Priority | Medium |
| Acceptance Criteria | Each queued operation is processed within 5 seconds after reconnection, excluding network and server delays (PER-6). Sync succeeds in at least 99 of 100 recovery tests without duplicate records (REL-5). |

| **Attribute** | **Required Information** |
|---------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-22 |
| Title | Internet-Based Emergency Alert |
| Requirement | When an emergency workflow is active and internet connectivity is available, the system shall send an emergency alert to the trusted contacts selected for SOS sharing. **Valid input:** with internet available, the system shall send a push alert to each selected contact. **Invalid input:** if no trusted contact is selected for SOS sharing, the system shall tell the user what is missing and how to fix it. **Error condition:** if internet is unavailable or sending fails, the system shall use SMS fallback (FR-23), record the failed attempt (FR-27) and retry it (FR-25). |
| Source | Use case analysis (UC-08 Send Emergency Alert); Safety User, Trusted Contact |
| Rationale | Internet alerts are the fastest way to notify trusted contacts. |
| Business Rule | BR-5, BR-6, BR-17 |
| Dependencies | FR-42, FR-52, DEP-1 |
| Priority | High |
| Acceptance Criteria | The alert is generated within 3 seconds after the emergency state starts, excluding network transmission time (PER-4). With internet available, every selected contact receives the alert, and contacts not selected receive nothing. |

| **Attribute** | **Required Information** |
|---------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-23 |
| Title | SMS Emergency Alert |
| Requirement | The system shall send an emergency SMS to the trusted contacts selected for SOS sharing when internet is unavailable and the SMS fallback conditions are met: an active emergency workflow, cellular service, SMS permission and device support. **Valid input:** when these conditions are met, the system shall send an SMS that includes the user's current location to each selected contact. **Invalid input:** if a contact's phone number is invalid, that SMS shall be marked failed and the user informed. **Error condition:** if there is no cellular service, the alert shall be queued for retry. |
| Source | Use case analysis (UC-08 Send Emergency Alert, internet-unavailable flow); Safety User, Trusted Contact |
| Rationale | Lets alerts reach trusted contacts when the user's phone has no internet. |
| Business Rule | BR-5, BR-6 |
| Dependencies | FR-42, FR-50, FR-52, DEP-5 |
| Priority | High |
| Acceptance Criteria | With internet disabled and cellular service available, every selected contact receives an SMS with the user's location. With no cellular service, the alert is kept for retry in 100% of network-failure tests (REL-4). |

| **Attribute** | **Required Information** |
|---------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-24 |
| Title | Emergency Location Sharing |
| Requirement | During an emergency workflow, the system shall share the user's current location with the trusted contacts selected for SOS sharing. **Valid input:** the location shall be shared over the internet when it is available, and included in the SMS alert when it is not. **Invalid input:** contacts not selected for SOS sharing shall not receive the location. **Error condition:** if the current location is unavailable, the system shall share the most recent known location and show when it was recorded. |
| Source | Use case analysis (UC-09 Share Emergency Location); Safety User, Trusted Contact |
| Rationale | Trusted contacts need to know where the user is to help them. |
| Business Rule | BR-5, BR-7 |
| Dependencies | FR-22, FR-23, FR-52, DEP-4 |
| Priority | High |
| Acceptance Criteria | In tests, every selected contact receives the user's location and contacts not selected do not. When the current location is unavailable, the last known location is sent with the time it was recorded. |

| **Attribute** | **Required Information** |
|---------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-25 |
| Title | Retry Failed Emergency Alert |
| Requirement | The system shall retry eligible failed emergency alert transmissions according to the configured retry behavior. **Valid input:** a failed alert attempt shall be retried. **Invalid input:** an alert that has already been delivered shall not be sent again. **Error condition:** if all retries fail, the alert shall be marked failed and the user shall receive a recovery instruction (USE-6). |
| Source | Use case analysis (UC-08 Send Emergency Alert); event–response analysis |
| Rationale | A single failed attempt must not stop help from being requested. |
| Business Rule | BR-5, BR-13 |
| Dependencies | FR-27, FR-45 |
| Priority | High |
| Acceptance Criteria | Each failed alert is kept for retry in 100% of network-failure tests (REL-4). After connectivity returns, retried alerts are delivered without duplicates in at least 99 of 100 recovery tests (REL-5). |

| **Attribute** | **Required Information** |
|---------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-26 |
| Title | Multiple Trusted Contacts |
| Requirement | The system shall send emergency information to every trusted contact selected for SOS sharing. **Valid input:** when an alert is sent, each selected contact shall receive it. **Invalid input:** if no trusted contact is selected, the system shall tell the user what is missing, as in FR-1. **Error condition:** a failure for one contact shall not stop alerts to the other contacts. |
| Source | Use case analysis (UC-08 Send Emergency Alert); Safety User |
| Rationale | Notifying several people increases the chance that someone responds quickly. |
| Business Rule | BR-6 |
| Dependencies | FR-52 |
| Priority | Medium |
| Acceptance Criteria | With three selected contacts, all three receive the alert. When delivery to one contact fails, the other two still receive it. |

| **Attribute** | **Required Information** |
|---------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-27 |
| Title | Emergency Alert Status |
| Requirement | The system shall record the status of every emergency alert attempt: successful, failed, pending or retrying. **Valid input:** each attempt's status shall be recorded and shown to the user for each contact. **Invalid input:** Not applicable. **Error condition:** an attempt whose result is not yet known shall be shown as pending. |
| Source | Use case analysis (UC-08 Send Emergency Alert); Safety User |
| Rationale | The user needs to know whether help has been notified. Retries depend on knowing which attempts failed. |
| Business Rule | None |
| Dependencies | FR-22, FR-23 |
| Priority | High |
| Acceptance Criteria | The status of each contact's alert is shown and updates as attempts change. Every safety-critical alert action gives a clear confirmation or error (USE-3). |

| **Attribute** | **Required Information** |
|---------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-28 |
| Title | Initiate SOS Voice Communication |
| Requirement | During an active emergency workflow, the safety user shall be able to start an SOS voice session with the trusted contacts authorized for SOS voice. **Valid input:** when the user starts SOS voice, the system shall identify the authorized contacts and begin setting up the session through the signaling service. **Invalid input:** when no emergency is active, the SOS voice option shall not be available. If no contact is authorized for SOS voice, the user shall be told how to authorize one. **Error condition:** if there is no internet connection, the system shall tell the user that voice is unavailable and continue emergency communication through the other channels (FR-35). |
| Source | Use case analysis (UC-10 Start SOS Voice Session); Safety User |
| Rationale | Lets the user speak directly with trusted contacts during an emergency. |
| Business Rule | BR-9, BR-17 |
| Dependencies | FR-1, FR-30 |
| Priority | Medium |
| Acceptance Criteria | With internet available during an emergency, starting SOS voice begins a session with the authorized contacts. When no emergency is active, the option is not shown. Without internet, the user is told voice is unavailable and alerts continue. |

| **Attribute** | **Required Information** |
|---------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-29 |
| Title | Establish Push-to-Talk Voice Session |
| Requirement | The system shall establish an in-app push-to-talk voice session between the safety user and the authorized trusted contacts who join it. **Valid input:** while a participant presses the talk control, their voice shall be transmitted to the others; when they release it, transmission shall stop. **Invalid input:** a participant who is not authorized for SOS voice shall not be able to join. **Error condition:** if the session cannot be set up, the failure shall be handled as described in FR-34. |
| Source | Use case analysis (UC-10 Start SOS Voice Session); Safety User, Trusted Contact |
| Rationale | Push-to-talk gives clear, controlled communication during a stressful situation. |
| Business Rule | BR-9 |
| Dependencies | FR-28, FR-50 |
| Priority | Medium |
| Acceptance Criteria | In tests, pressing the talk control transmits voice to the joined participants, and releasing it stops transmission. An unauthorized account cannot join the session. |

| **Attribute** | **Required Information** |
|---------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-30 |
| Title | Authorize Trusted Contact for SOS Voice |
| Requirement | The safety user shall be able to authorize individual trusted contacts for SOS voice communication. **Valid input:** when the user authorizes or removes a trusted contact for SOS voice in their trusted contact settings, the system shall save the change. **Invalid input:** a person who is not one of the user's trusted contacts cannot be authorized. **Error condition:** if the change is made while offline, it shall be saved on the device and synchronized when connectivity returns. |
| Source | Use case analysis (UC-10 Start SOS Voice Session; UC-13 Manage Trusted Contacts); Safety User |
| Rationale | Limits who can join the user's emergency voice sessions. |
| Business Rule | BR-9, BR-17 |
| Dependencies | FR-52 |
| Priority | Medium |
| Acceptance Criteria | An authorized contact can join the next SOS voice session. After authorization is removed, that contact cannot join the next session. |

| **Attribute** | **Required Information** |
|---------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-31 |
| Title | Automatic Session Joining |
| Requirement | The application of every trusted contact authorized for SOS voice shall join an SOS voice session automatically when it starts, without manual action. This is an in-app session; it shall not force ordinary cellular calls to be answered. **Valid input:** when an SOS voice session starts, each authorized contact's application shall join it. **Invalid input:** the application of a contact who is not authorized for SOS voice shall not join. **Error condition:** if the contact's device cannot be reached, that contact shall be shown as not joined. |
| Source | Use case analysis (UC-10 Start SOS Voice Session); Trusted Contact |
| Rationale | Connects help faster by removing a manual step for the contact. |
| Business Rule | BR-9 |
| Dependencies | FR-29, FR-30 |
| Priority | Low |
| Acceptance Criteria | An authorized contact's application joins the session without manual action. An unauthorized contact's application does not join. No cellular call is placed or answered. |

| **Attribute** | **Required Information** |
|---------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-32 |
| Title | Real-Time Voice Transmission |
| Requirement | During an active SOS voice session, the system shall transmit voice between participants in real time. When a direct connection between devices is not possible, the voice shall be relayed through the TURN server. **Valid input:** speech from the participant who is talking shall be heard by the other participants. **Invalid input:** Not applicable. **Error condition:** if voice transmission is interrupted, the session shall be handled as described in FR-33 and FR-34. |
| Source | Use case analysis (UC-10 Start SOS Voice Session); Safety User, Trusted Contact |
| Rationale | Real-time voice lets the user and contacts react to the situation as it happens. |
| Business Rule | None |
| Dependencies | FR-29 |
| Priority | Medium |
| Acceptance Criteria | In tests over mobile data, speech from one participant is heard by the others. On a network that blocks direct connections, the session still connects through the TURN relay. |

| **Attribute** | **Required Information** |
|---------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-33 |
| Title | Monitor SOS Voice Session |
| Requirement | The system shall monitor the connection state of an active SOS voice session and show it to participants. **Valid input:** the system shall show whether the session is connecting, connected or disconnected, and update this as the state changes. **Invalid input:** Not applicable. **Error condition:** a lost connection shall be handled as described in FR-34. |
| Source | Use case analysis (UC-10 Start SOS Voice Session); event–response analysis |
| Rationale | Participants need to know whether they can be heard. |
| Business Rule | None |
| Dependencies | FR-29 |
| Priority | Medium |
| Acceptance Criteria | In tests, the displayed connection state changes when the network is disconnected and restored during a session. |

| **Attribute** | **Required Information** |
|---------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-34 |
| Title | Handle Voice Connection Failure |
| Requirement | The system shall detect and handle the loss or failure of an SOS voice connection. **Valid input:** when the voice connection fails or cannot be established, the system shall report the failure to the user and start the communication fallback (FR-35). **Invalid input:** Not applicable. **Error condition:** Not applicable. |
| Source | Use case analysis (UC-10 Start SOS Voice Session, connection-failure flow); event–response analysis |
| Rationale | A failed voice session must not leave the user without a way to get help. |
| Business Rule | None |
| Dependencies | FR-33 |
| Priority | Medium |
| Acceptance Criteria | When the network is cut during a session in tests, the failure is detected and reported to the user, and the communication fallback starts. |

| **Attribute** | **Required Information** |
|---------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-35 |
| Title | Communication Fallback |
| Requirement | When an SOS voice session cannot be established or maintained, the system shall make sure emergency communication continues through an available alternative channel. **Valid input:** after a voice failure, emergency alerts and location sharing shall continue over the internet or by SMS, according to BR-5. **Invalid input:** Not applicable. **Error condition:** if no channel is available, alerts shall be queued for retry (FR-44). |
| Source | Use case analysis (UC-10 Start SOS Voice Session, connection-failure flow); Safety User |
| Rationale | Help must still be requested even when voice is unavailable. |
| Business Rule | BR-5 |
| Dependencies | FR-34, FR-22, FR-23 |
| Priority | Medium |
| Acceptance Criteria | When voice fails in tests, selected contacts still receive the alert and location through an available channel. With no channel available, alerts are kept for retry. |

| **Attribute** | **Required Information** |
|---------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-36 |
| Title | Capture Emergency Location Information |
| Requirement | When an emergency is activated, the system shall create an incident record. It shall capture the user's location when the emergency starts and the location updates received while the emergency stays active. **Valid input:** a location from the device's location services shall be added to the incident record. **Invalid input:** Not applicable. **Error condition:** if location services cannot provide a location, the system shall record that the location was unavailable, keep trying while the emergency is active, and continue the emergency. |
| Source | Use case analysis (UC-11 Store Incident Information); Safety User |
| Rationale | Records where the emergency happened and how the user moved during it. |
| Business Rule | BR-16 |
| Dependencies | FR-1, FR-50, DEP-4 |
| Priority | High |
| Acceptance Criteria | In tests, activating an emergency creates an incident record with the starting location and the location updates received during the emergency. When location services cannot provide a location, the record shows the location as unavailable and the emergency continues. |

| **Attribute** | **Required Information** |
|---------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-37 |
| Title | Store Emergency Incident Information Locally |
| Requirement | The system shall store each incident's information, including its location information (FR-36) and details (FR-38), in the encrypted local database on the device. **Valid input:** incident information shall be saved on the device without needing internet. **Invalid input:** Not applicable. **Error condition:** if the information cannot be saved, for example because device storage is full, the system shall tell the user and the emergency shall continue. |
| Source | Use case analysis (UC-11 Store Incident Information); Safety User |
| Rationale | Incident information must be kept when there is no internet and must survive app restarts. |
| Business Rule | BR-11, BR-14 |
| Dependencies | FR-36 |
| Priority | High |
| Acceptance Criteria | With internet off, incident information is saved on the device. It is still there after the app restarts in 100% of tested restart scenarios (REL-2). The local database file cannot be read without the application's encryption key. |

| **Attribute** | **Required Information** |
|---------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-38 |
| Title | Record User-Provided Incident Details |
| Requirement | The safety user shall be able to type text details for an incident, either during the emergency or after it ends. **Valid input:** text the user enters and saves shall be added to that incident and stored on the device (FR-37), with or without internet. **Invalid input:** an empty entry shall not be saved, and the user shall be asked to enter some text. Only typed text is accepted; photos, audio and video cannot be added. **Error condition:** if saving fails, the user shall be told, and the entered text shall stay on screen so it is not lost. |
| Source | Use case analysis (UC-11 Store Incident Information); Safety User |
| Rationale | Lets the user record what happened in their own words. |
| Business Rule | BR-10, BR-11 |
| Dependencies | FR-37 |
| Priority | Medium |
| Acceptance Criteria | With internet off, the user can add text details to an incident both during an active emergency and after it ends, and the details appear in the incident record. An empty entry is not saved and a message is shown (USE-3). There is no option to add photos, audio or video. |

| **Attribute** | **Required Information** |
|---------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-39 |
| Title | Synchronize Incident Information |
| Requirement | The system shall automatically sync each incident's information, including location information and details, with the backend whenever internet is available. Syncing shall not delay or interrupt an active emergency. **Valid input:** when internet is available, new or changed incident information shall be sent to the backend, and the incident shall be marked as synced. **Invalid input:** Not applicable. **Error condition:** if there is no internet or the transfer fails, the information shall stay on the device and be queued (FR-44). It shall be sent automatically when connectivity returns (FR-48), without creating duplicate records. |
| Source | Use case analysis (UC-11 Store Incident Information, step 5; UC-12 Synchronize Offline Data); event–response analysis |
| Rationale | Keeps a copy of the incident record if the phone is lost, damaged or taken, and lets shared incident information reach trusted contacts. |
| Business Rule | BR-13, BR-14 |
| Dependencies | FR-37, FR-44, FR-48 |
| Priority | Medium |
| Acceptance Criteria | With internet on, a new incident is stored on the backend and shown as synced. An incident created with internet off syncs automatically after connectivity returns, in at least 99 out of 100 recovery tests, without duplicate records (REL-5). Each queued operation is processed within 5 seconds, excluding server and network delays (PER-6). |

| **Attribute** | **Required Information** |
|---------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-40 |
| Title | Manage Incident Information Sharing |
| Requirement | For each incident, the safety user shall be able to choose which of their trusted contacts can see that incident's information. Nothing shall be shared until the user makes this choice. **Valid input:** when the user selects trusted contacts for an incident and confirms, those contacts shall be able to see the incident's location information and details in their application. When the user removes a contact, that contact shall no longer be able to see it. **Invalid input:** a person who is not one of the user's trusted contacts cannot be selected. **Error condition:** if there is no internet, the sharing change shall be saved on the device and applied when connectivity returns. |
| Source | Use case analysis (UC-11 Store Incident Information); Safety User, Trusted Contact |
| Rationale | Lets the user control who sees sensitive incident information. |
| Business Rule | BR-8, BR-11, BR-17 |
| Dependencies | FR-37, FR-39, FR-52, FR-57 |
| Priority | Medium |
| Acceptance Criteria | A selected contact can see the incident in their application; a contact who was not selected cannot. After a contact is removed, they can no longer see it. Unauthorized access attempts are rejected in 100% of controlled authorization tests (SEC-7). Trusted contacts can view shared information but cannot change it. |

| **Attribute** | **Required Information** |
|---------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-41 |
| Title | Retrieve Stored Incident Information |
| Requirement | The safety user shall be able to view a list of their incidents and open any incident to see its location information and details. When the user signs in on a new phone, the system shall restore their synced incidents from the backend and store them on that phone. **Valid input:** the list and incident details shall load from the device, so they are available without internet. On a new phone, synced incidents shall appear after sign-in once internet is available. **Invalid input:** a user cannot open another user's incidents, except incidents shared with them under FR-40. **Error condition:** if incident information cannot be loaded, the user shall be told. If the new phone has no internet at sign-in, synced incidents shall be restored when connectivity returns. |
| Source | Use case analysis (UC-11 Store Incident Information); Safety User |
| Rationale | Lets the user review what was recorded about each incident, including after moving to a new phone. |
| Business Rule | BR-10, BR-11 |
| Dependencies | FR-37, FR-39, FR-53 |
| Priority | Medium |
| Acceptance Criteria | With internet off, the user can open the incident list and view an incident's location information and details. After signing in on a second test device, all of the user's synced incidents appear there. Incident information is shown only after sign-in (SEC-1). Requests from another account for the user's incidents are rejected in 100% of controlled authorization tests (SEC-7). |

| **Attribute** | **Required Information** |
|---------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-42 |
| Title | Network Connectivity Detection |
| Requirement | The system shall detect when internet connectivity is lost or restored, and whether cellular service is available for SMS. **Valid input:** when connectivity changes, the system shall update its connection state for the functions that depend on it. **Invalid input:** Not applicable. **Error condition:** if the phone shows a network connection but the backend cannot be reached, the system shall treat internet as unavailable for backend operations. |
| Source | Use case analysis (UC-12 Synchronize Offline Data); event–response analysis |
| Rationale | The system needs to know which channels are available to choose between internet, SMS and queueing. |
| Business Rule | BR-5 |
| Dependencies | None |
| Priority | High |
| Acceptance Criteria | In tests, internet loss and recovery are detected and the connection state is updated. Loss of cellular service is detected. When Wi-Fi is connected but has no internet access, backend operations are treated as offline and queued. |

| **Attribute** | **Required Information** |
|---------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-43 |
| Title | Offline Critical Functions |
| Requirement | When internet is unavailable, the system shall keep running the safety functions that do not need internet: emergency activation, safety checks and escalation, risk detection during an active journey, monitoring of a journey whose route was obtained at the start (including route deviation detection), SMS emergency alerts, and local storage of journey and incident information. **Valid input:** with internet off, these functions shall work the same as with internet. **Invalid input:** Not applicable. **Error condition:** functions that need internet (internet alerts, remote location sharing, SOS voice, sync, and getting a route to start a journey) shall tell the user they are unavailable, and their operations shall be queued where applicable (FR-44). |
| Source | Event–response analysis; Safety User |
| Rationale | Emergencies can happen where there is no internet, and the backend must not be required for the basic operation of an active journey. |
| Business Rule | BR-5 |
| Dependencies | FR-42 |
| Priority | High |
| Acceptance Criteria | With internet off but location and cellular service available, the listed functions work in 100% of controlled test cases (REL-3). Internet-only functions show that they are unavailable. |

| **Attribute** | **Required Information** |
|---------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-44 |
| Title | Queue Connectivity-Dependent Operations |
| Requirement | The system shall queue operations that cannot be completed because internet is unavailable, and keep the queue in the encrypted local database. Queued operations include emergency alerts that could not be sent by internet or SMS, journey data sync, incident sync, incident sharing changes, and changes to settings and trusted contacts. **Valid input:** each queued operation shall be kept until it is completed. **Invalid input:** an operation already in the queue shall not be added again. **Error condition:** if the queue cannot be saved, for example because device storage is full, the user shall be told. |
| Source | Use case analysis (UC-12 Synchronize Offline Data); event–response analysis |
| Rationale | No operation should be lost while the phone is offline. |
| Business Rule | BR-5, BR-13 |
| Dependencies | FR-42 |
| Priority | High |
| Acceptance Criteria | With internet off, each operation that needs internet is queued and kept for later in 100% of controlled network-failure tests (REL-4). The queue is still there after the app restarts (REL-2). The same operation is never queued twice. |

| **Attribute** | **Required Information** |
|---------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-45 |
| Title | Retry Failed Operations |
| Requirement | The system shall automatically retry failed operations, waiting longer after each failed attempt, and keep each operation until it succeeds. Emergency alerts are retried as specified in FR-25. **Valid input:** when a retry succeeds, the operation shall be removed from the queue and its status updated. **Invalid input:** Not applicable. **Error condition:** while an operation keeps failing, it shall stay queued and show as pending; retries shall not create duplicate records. |
| Source | Use case analysis (UC-12 Synchronize Offline Data, failure flow); event–response analysis |
| Rationale | Temporary network or server problems should not cause data or alerts to be lost. |
| Business Rule | BR-13 |
| Dependencies | FR-44 |
| Priority | High |
| Acceptance Criteria | When the backend is made unavailable in tests, a failed operation is retried with growing waits and completes once the backend is back, without duplicate records (REL-5). The operation stays queued until it succeeds (REL-4). |

| **Attribute** | **Required Information** |
|---------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-46 |
| Title | Low-Battery Detection |
| Requirement | The system shall detect when the battery falls to the low-battery level and start the power saving described in FR-47. The low-battery level shall default to 15%, and the user shall be able to change it in safety settings. **Valid input:** when the battery reaches the set level, power saving shall start; when the phone is charging or the battery rises above the set level, normal operation shall resume. **Invalid input:** Not applicable. **Error condition:** if the battery level cannot be read, the system shall continue normal operation. |
| Source | Event–response analysis; Safety User |
| Rationale | Saves battery for the safety functions the user may need. |
| Business Rule | BR-15 |
| Dependencies | FR-51 |
| Priority | Medium |
| Acceptance Criteria | In tests, power saving starts when the battery reaches the default 15%. After the user changes the level, power saving starts at the new level. Connecting the charger returns the app to normal operation. |

| **Attribute** | **Required Information** |
|---------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-47 |
| Title | Graceful Degradation |
| Requirement | When the battery is low (FR-46), the system shall pause on-device pattern learning in risk detection while rule-based risk scoring keeps running. It shall also refresh the on-screen map less often, without changing location tracking. SOS activation, emergency alerts, SMS, emergency location sharing, safety checks, active journey monitoring and synchronization shall not be reduced. **Valid input:** low battery shall reduce only the functions listed above. **Invalid input:** Not applicable. **Error condition:** if a reduced function fails, the emergency state and any active journey shall continue. |
| Source | Event–response analysis; Safety User |
| Rationale | Keeps critical safety functions running for as long as possible. |
| Business Rule | BR-14, BR-15 |
| Dependencies | FR-46 |
| Priority | Medium |
| Acceptance Criteria | In low-battery tests, pattern learning pauses and the map refreshes less often. SOS, alerts, SMS, emergency location sharing, safety checks and journey monitoring work normally, with journey location updated at least every 30 seconds (PER-2). A failure of a non-essential function does not end the emergency in 100% of failure-isolation tests (REL-6). |

| **Attribute** | **Required Information** |
|---------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-48 |
| Title | Connectivity Recovery |
| Requirement | When internet connectivity returns, the system shall automatically process queued operations. Emergency-related operations shall go first, followed by the rest in the order they were queued. **Valid input:** each completed operation shall be removed from the queue and its local status updated. **Invalid input:** Not applicable. **Error condition:** an operation that fails during recovery shall stay queued and be retried (FR-45), without creating duplicate records. |
| Source | Use case analysis (UC-12 Synchronize Offline Data); event–response analysis |
| Rationale | Brings the backend and trusted contacts up to date without the user having to do anything. |
| Business Rule | BR-13 |
| Dependencies | FR-42, FR-44 |
| Priority | High |
| Acceptance Criteria | After connectivity returns, queued operations are processed in at least 99 out of 100 controlled recovery tests without duplicate records (REL-5), each within 5 seconds, excluding server and network delays (PER-6). Emergency-related operations are processed before the others. |

| **Attribute** | **Required Information** |
|---------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-49 |
| Title | Operational Status |
| Requirement | The system shall keep track of, and show the user, the status of the components safety depends on: internet connection, cellular service for SMS, location services, battery level and power saving, and the number of operations waiting to sync. **Valid input:** the displayed status shall update when a component's state changes. **Invalid input:** Not applicable. **Error condition:** if a component's status cannot be determined, it shall be shown as unknown. |
| Source | Event–response analysis; Safety User |
| Rationale | Tells the user which safety functions are available right now. |
| Business Rule | None |
| Dependencies | FR-42, FR-46 |
| Priority | Medium |
| Acceptance Criteria | In tests, turning off internet, cellular service or location services, or reaching the low-battery level, changes the displayed status. The number of waiting operations matches the queue. |

| **Attribute** | **Required Information** |
|---------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-50 |
| Title | Required Permissions |
| Requirement | During onboarding, the system shall require the user to grant the location, background location ("Allow all the time"), contacts, SMS, notifications and microphone permissions. It shall also require the user to turn off battery optimization and "Pause app activity if unused" for the application. The user cannot use the app until all of these are done. Each request shall explain why it is needed, and the user must confirm to proceed. **Valid input:** when all permissions are granted and both settings are off, onboarding shall complete and the user shall continue into the app. **Invalid input:** if any permission is denied or either setting is left on, the user shall not be able to proceed (FR-55). **Error condition:** where Android requires the change to be made in the phone's settings (for example, "Allow all the time" on Android 11 and later), the system shall open the relevant settings screen and check again when the user returns. |
| Source | Event–response analysis; Safety User, Trusted Contact |
| Rationale | Background location, SMS fallback, alerts and voice only work reliably if these permissions and settings are in place before an emergency. |
| Business Rule | BR-16 |
| Dependencies | None |
| Priority | High |
| Acceptance Criteria | On test devices running Android 10 and Android 16, a new user cannot enter the app until all listed permissions are granted and both settings are off. After onboarding, each permission shows as granted in the phone's settings. Android permission controls are never bypassed (SEC-5). |

| **Attribute** | **Required Information** |
|---------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-51 |
| Title | Safety Feature Preferences |
| Requirement | The safety user shall be able to view and change their safety preferences: safety check timeout, route deviation threshold, journey delay threshold and low-battery level. Each preference shall start at its default value. **Valid input:** a changed value shall be saved and used by the related function from then on. **Invalid input:** an empty value shall not be saved. **Error condition:** a change made offline shall be saved on the device and synced when connectivity returns. |
| Source | Event–response analysis; Safety User |
| Rationale | Lets users fit the safety behavior to their own routine. |
| Business Rule | BR-2, BR-10, BR-11 |
| Dependencies | FR-53 |
| Priority | High |
| Acceptance Criteria | A changed preference is saved and used by the related function; for example, a shorter safety check timeout escalates sooner in tests. Preferences are shown only after sign-in (SEC-1). Another account cannot change them (SEC-2, SEC-7). |

| **Attribute** | **Required Information** |
|---------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-52 |
| Title | Trusted Contact Management |
| Requirement | The safety user shall be able to add, edit and remove trusted contacts. To add one, the user picks a person from the phone's contacts, and the system sends them an invite by SMS. The contact installs the application, signs in and accepts the invzzzite, and becomes active only after accepting. **Valid input:** an accepted invite shall make the person an active trusted contact. Changes to a contact's settings, such as SOS sharing selection and voice authorization, shall be saved. A removed contact shall stop receiving anything from the user. **Invalid input:** the user's own number, a contact who has already been added, and an entry without a phone number shall be rejected. **Error condition:** if the invite cannot be sent, the user shall be told and be able to resend it. A contact who has not yet accepted shall be shown as pending and receive no alerts. Changes made offline shall be saved and synced when connectivity returns. |
| Source | Use case analysis (UC-13 Manage Trusted Contacts); Safety User, Trusted Contact |
| Rationale | Only people who have agreed to help, and who have the application, receive the user's emergency information. |
| Business Rule | BR-6, BR-7, BR-11, BR-17, BR-18 |
| Dependencies | FR-50, FR-53 |
| Priority | High |
| Acceptance Criteria | Adding, editing or removing a contact takes no more than five interactions from the trusted contact screen (USE-5). An invited contact receives alerts only after accepting. A removed contact receives no further alerts, location or incident information. Another account cannot change the user's trusted contacts (SEC-2, SEC-7). |

| **Attribute** | **Required Information** |
|---------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-53 |
| Title | User Authentication |
| Requirement | The system shall require users to sign in with email and password through Firebase Authentication before they can access account-specific information and settings. New accounts shall confirm their email through a verification link, and users shall be able to reset a forgotten password by email. The phone number shall be entered in the profile. A signed-in user shall stay signed in, so that offline functions keep working without internet. **Valid input:** the correct email and password for a verified account shall sign the user in. **Invalid input:** a wrong email or password shall be rejected with a message that does not reveal which one was wrong. An account whose email is not verified shall be asked to verify it first. **Error condition:** if there is no internet when the user tries to sign in, the user shall be told to connect and try again. |
| Source | Use case analysis (UC-01 Authenticate User); Safety User, Trusted Contact |
| Rationale | Protects each user's safety settings, contacts and incident information. |
| Business Rule | BR-10 |
| Dependencies | DEP-1 |
| Priority | High |
| Acceptance Criteria | Account-specific screens and data are available only after sign-in (SEC-1). Wrong credentials are rejected, and an unverified account cannot sign in until its email is verified. A signed-in user can activate SOS with internet off. Unauthorized requests are rejected in 100% of controlled authorization tests (SEC-7). |

| **Attribute** | **Required Information** |
|---------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-54 |
| Title | Incident Information Sharing |
| Requirement | The system shall give the safety user one place in privacy settings to see every incident they have shared and which trusted contacts can see each one, and to stop sharing any of them. **Valid input:** when the user stops sharing an incident with a contact, that contact shall no longer be able to see it, as in FR-40. **Invalid input:** Not applicable. **Error condition:** a change made offline shall be saved on the device and applied when connectivity returns. |
| Source | Use case analysis (UC-14 Manage Privacy/Consent); Safety User |
| Rationale | Lets the user review and withdraw all incident sharing in one place. |
| Business Rule | BR-8, BR-11 |
| Dependencies | FR-40, FR-52, FR-53, FR-57 |
| Priority | Medium |
| Acceptance Criteria | The overview lists every shared incident with the contacts who can see it, matching the sharing done under FR-40. After the user stops sharing, the contact can no longer see the incident (SEC-3). |

| **Attribute** | **Required Information** |
|---------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-55 |
| Title | Permission Denial |
| Requirement | The system shall not bypass Android permission controls. If the user denies a required permission or leaves a required setting on during onboarding, the system shall explain which functions depend on it and shall not let the user proceed until it is granted. The system shall check the required permissions and settings each time the app opens or returns to the foreground. If one has been turned off, the app shall be blocked until it is restored. An active emergency or journey shall continue with the functions that still work, and the block shall apply once it ends. **Valid input:** when the permission or setting is restored, the app shall unblock. **Invalid input:** Not applicable. **Error condition:** if Android no longer shows the permission prompt, the system shall direct the user to the app's page in the phone's settings. |
| Source | Use case analysis (UC-14 Manage Privacy/Consent); event–response analysis; Safety User, Trusted Contact |
| Rationale | Keeps the app from running in a state where safety functions fail without the user knowing. |
| Business Rule | BR-16 |
| Dependencies | FR-50 |
| Priority | High |
| Acceptance Criteria | In tests, denying any required permission during onboarding stops the user from proceeding and shows the affected functions. Turning off a permission in the phone's settings blocks the app the next time it opens, until the permission is restored. Turning one off during an active emergency or journey does not end it, and the block appears once it ends. Every blocked state gives an actionable recovery instruction (USE-6). |

| **Attribute** | **Required Information** |
|---------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-56 |
| Title | Data Transmission Minimization |
| Requirement | The system shall send only the information each function needs. Location shall be sent to trusted contacts only during an emergency, and only to contacts selected for SOS sharing. Incident information shall be sent to trusted contacts only as the user shares it (FR-40). Data sent to the backend shall be limited to what account, sync, alert and voice functions need. **Valid input:** Not applicable. **Invalid input:** Not applicable. **Error condition:** Not applicable. |
| Source | Event–response analysis; Safety User |
| Rationale | Sending less personal information reduces privacy risk. |
| Business Rule | BR-6, BR-7, BR-8 |
| Dependencies | None |
| Priority | High |
| Acceptance Criteria | In tests that inspect network traffic, no location is sent to trusted contacts outside an emergency, and contacts not selected for SOS sharing receive no location. Incident information reaches only the contacts it was shared with (SEC-3). |

| **Attribute** | **Required Information** |
|---------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-57 |
| Title | Consent Settings |
| Requirement | The system shall keep the user’s consent and privacy choices and apply them in every module that shares data. These choices are the onboarding confirmation, the trusted contacts selected for SOS sharing, SOS voice authorization, incident sharing, and whether learned-profile backup is turned on (FR-58). They shall be stored on the device and synced to the backend. **Valid input:** a changed choice shall be saved and applied from then on. **Invalid input:** Not applicable. **Error condition:** a change made offline shall be saved on the device and synced when connectivity returns. |
| Source | Use case analysis (UC-14 Manage Privacy/Consent); Safety User |
| Rationale | Data sharing must always follow what the user has agreed to. |
| Business Rule | BR-6, BR-7, BR-8, BR-9, BR-16, BR-19 |
| Dependencies | FR-52, FR-53 |
| Priority | High |
| Acceptance Criteria | In tests, changing a sharing choice changes what the related function sends; for example, a contact removed from SOS sharing receives no location in the next emergency, and turning backup off removes the server copy of the profile. Location and incident information are never sent beyond the user’s choices (SEC-3). |

| **Attribute** | **Required Information** |
|---------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Identifier | FR-58 |
| Title | Learned Profile Backup and Restore |
| Requirement | The safety user shall be able to turn on an optional encrypted backup of their learned profile in privacy settings, and set a backup passphrase when doing so. The profile shall be encrypted on the phone with a key derived from that passphrase. The backend shall store only the encrypted profile, and shall never receive the passphrase or the key. After signing in on a new phone, the user shall be offered to restore the backup by entering the passphrase, so the profile is not relearned. **Valid input:** with backup on, the system shall upload the encrypted profile, and shall update the backup when the profile changes and internet is available. The correct passphrase on a new phone shall restore the profile. Turning backup off shall delete the server copy. **Invalid input:** a wrong passphrase shall not restore the profile; the user shall be told and can try again. **Error condition:** if the passphrase is lost, the profile can’t be restored. Risk detection starts learning again on the new phone, and rule-based scoring covers the learning period (BR-12). With no internet, the backup update shall be queued (FR-44). |
| Source | Use case analysis (UC-14 Manage Privacy/Consent; UC-01 Authenticate User); Safety User |
| Rationale | Lets a user keep their learned context when changing phones, without the server being able to read their places and routines. |
| Business Rule | BR-12, BR-19 |
| Dependencies | FR-8, FR-9, FR-10, FR-53, FR-57 |
| Priority | Medium |
| Acceptance Criteria | With backup off, no learned-profile data leaves the phone (traffic inspection). With backup on, the server holds only encrypted data, and neither the passphrase nor the key appears in network traffic or server storage. On a second test device, the correct passphrase restores the profile and a wrong one does not. Turning backup off removes the server copy. Without a backup, the new phone starts learning and rule-based scoring works (BR-12). |

### **Use case Specification**

Use cases describe actor-system interaction. Include a use-case diagram where helpful and repeat the detailed specification in Appendix B or within this section for each substantial use case.

| **Field** | **Guidance** |
|-------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Use Case ID | UC-01 |
| Use Case Name | Authenticate User |
| Actors | **Primary:** Safety User, Trusted Contact. **Secondary:** Firebase Authentication. |
| Description | Lets a user register or sign in with email and password so they can access their own account-specific information and settings. The user ends up signed in, or stays signed out. |
| Trigger | The user opens the application while signed out, or chooses to register. |
| Preconditions | The application is installed. Internet connectivity is available. |
| Postconditions | **Success:** the user is signed in and stays signed in, so offline functions keep working. A first-time user continues to mandatory onboarding. **Failure:** the user stays signed out and cannot access protected functions. |
| Normal Flow | 1\. The user opens the sign-in screen. 2. The user enters their email and password. 3. The system sends the credentials to Firebase Authentication. 4. Firebase Authentication confirms the credentials and that the email is verified. 5. The system establishes the signed-in state and keeps the user signed in. 6. The user can access protected functions. |
| Alternative Flows | **1a. New user registers:** the user chooses to register and enters an email and password. The system creates the account through Firebase Authentication and sends a verification link. The user confirms the email through the link and enters their phone number in the profile. The flow continues at step 2. **2a. Forgotten password:** the user requests a password reset. The system sends a reset email through Firebase Authentication, and the user sets a new password. The flow returns to step 2. **5a. First sign-in:** the system starts mandatory onboarding (FR-50). The user grants all required permissions and turns off battery optimization and “Pause app activity if unused”. Onboarding completes, and the flow continues at step 6. |
| Exceptions | **E1. Wrong email or password:** sign-in is rejected with a message that does not reveal which one was wrong, and the user can retry. **E2. Email not verified:** the user is asked to verify the email first. **E3. No internet:** the user is told to connect and try again. **E4. Permission denied during onboarding:** the user cannot proceed until it is granted (FR-55). |
| Business Rules | BR-10, BR-16, BR-17 |
| Assumptions | ASM-1: users have basic familiarity with smartphones. |

| **Field** | **Guidance** |
|-------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Use Case ID | UC-02 |
| Use Case Name | Activate Manual SOS |
| Actors | **Primary:** Safety User. |
| Description | Lets the user request help directly by activating SOS. The emergency workflow becomes active, and the trusted contacts selected for SOS sharing are alerted. The emergency stays active until the user ends it by selecting “I’m safe”. |
| Trigger | The user activates the SOS control in the application. |
| Preconditions | **Success:** the emergency state is active, an incident record exists (FR-36), and alerts are sent or queued (UC-08). When the user ends the emergency, the incident’s end time is recorded and the selected contacts are told the user is safe. **Failure:** the emergency state stays active, and unavailable channels are handled by fallback and queueing. |
| Postconditions | **Success:** the emergency state is active, an incident record exists (FR-36), and alerts are sent or queued (UC-08). When the user ends the emergency, the incident’s end time is recorded and the selected contacts are told the user is safe**. Failure:** the emergency state stays active, and unavailable channels are handled by fallback and queueing**.**. |
| Normal Flow | 1\. The user opens the primary emergency interface. 2. The user activates SOS, using no more than two interactions (USE-1). 3. The system validates the activation. 4. The system enters the emergency state within 2 seconds (PER-1) and creates an incident record (FR-36). 5. The system starts the configured emergency workflow. 6. A safety check is performed where required (UC-07). 7. Emergency communication begins (UC-08, UC-09). |
| Alternative Flows | **2a. Discreet activation:** the user performs the discreet activation action instead (FR-3). The system starts the emergency workflow while keeping visible indication to a minimum, and the flow continues at step 3. **7a**. **Communication channel unavailable:** the system identifies the unavailable channel, uses the applicable fallback (BR-5) and queues eligible operations (FR-44). **7b. User ends the emergency:** the user selects “I’m safe” and confirms. The system ends the emergency state and records the end time on the incident. It tells the trusted contacts selected for SOS sharing that the user is safe, through the application, or by SMS when the phone has no internet (BR-5). If the user cancels the confirmation, the emergency stays active. |
| Exceptions | **E1. No trusted contact selected for SOS sharing:** the system still enters the emergency state and tells the user what is missing and how to fix it. **E2. A non-essential function fails:** the emergency continues without loss of emergency information (BR-14). |
| Business Rules | BR-5, BR-6, BR-7, BR-14 |
| Assumptions | ASM-5: each safety user configures at least one trusted contact. ASM-6: cellular coverage is available when internet is not. |

| **Field** | **Guidance** |
|-------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Use Case ID | UC-03 |
| Use Case Name | Trigger Hardware SOS |
| Actors | **Primary:** Safety User. **Secondary:** Device Hardware Button. |
| Description | Lets the user start the emergency workflow with a configured button pattern, without opening the application or looking at the screen. It starts the same emergency workflow as UC-02. |
| Trigger | The user performs the configured hardware activation pattern, such as multiple presses of the power button. |
| Preconditions | The device and operating system allow the hardware event to be captured. A hardware-trigger configuration is available. The user is signed in, and onboarding is complete. |
| Postconditions | **Success:** the emergency workflow is active, as in UC-02. **Failure:** no activation is reported, and the user can use another activation method. |
| Normal Flow | 1\. The user performs the configured hardware pattern. 2. The operating system reports the hardware event to the application. 3. The application matches the event against the configured pattern. 4. The emergency workflow begins, continuing as in UC-02 from step 4. |
| Alternative Flows | None. |
| Exceptions | **E1. Unsupported device:** the hardware event cannot be captured. The system does not report an activation, and the user can use another activation method. **E2. Pattern does not match:** no emergency is started. |
| Business Rules | None directly. Once the workflow starts, the rules of UC-02 apply. |
| Assumptions | None beyond those of UC-02. |

| **Field** | **Guidance** |
|-------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Use Case ID | UC-04 |
| Use Case Name | Detect Contextual Risk |
| Actors | **Primary:** System (automated). **Secondary:** Device Location Services (GPS). The Safety User takes part indirectly through the resulting safety check. |
| Description | During an active monitored journey, the system checks whether the user’s situation differs from their normal pattern, and starts a safety response when the risk state reaches the threshold. The risk state is updated, and a safety check starts when needed. |
| Trigger | A new location update or a change in a risk indicator during an active monitored journey. |
| Preconditions | A monitored journey is active (UC-05). Onboarding is complete, with location permissions granted. |
| Postconditions | The contextual risk state is updated. If the threshold was reached, a safety check has started (UC-07). If no indicators are available, the risk state is marked unavailable. |
| Normal Flow | 1\. The system obtains contextual information: time, location and movement. 2. The system evaluates the time of day against the user’s learned or configured routine (FR-7). 3. The system evaluates location familiarity (FR-8). 4. The system evaluates movement (FR-9). 5. The system evaluates relevant inactivity (FR-10). 6. The system combines the available indicators, using learned-pattern results and rule-based scoring (FR-11). 7. The system updates the contextual risk state. 8. If the threshold is reached, the system starts a safety check through emergency activation (FR-12, FR-4; UC-07). |
| Alternative Flows | **6a. Pattern not yet learned:** for a new user, the system uses configured patterns and rule-based scoring (BR-12). **6b. Low battery:** on-device pattern learning pauses while rule-based scoring keeps running (FR-47). **8a. Risk below threshold:** no safety response starts, and monitoring continues. |
| Exceptions | **E1. Location unavailable:** the affected indicators are marked unavailable, and the risk state is calculated from the remaining indicators. **E2. No indicators available:** the risk state is marked unavailable. **E3. Location permission turned off during the journey:** the user is informed and the journey continues with what still works. The app is blocked once the journey ends (FR-55). |
| Business Rules | BR-1, BR-12 |
| Assumptions | ASM-3: location data is accurate enough. ASM-4: the OS allows background location during a journey. ASM-7: user patterns are regular enough to learn. ASM-8: rule-based scoring is adequate during the learning period. |

| **Field** | **Guidance** |
|-------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Use Case ID | UC-06 |
| Use Case Name | Monitor Journey |
| Actors | **Primary:** System (automated). **Secondary:** Device Location Services (GPS). The Safety User takes part indirectly through the resulting safety check. |
| Description | While a journey is active, the system tracks the user’s location, updates progress and expected arrival time, and detects route deviations and significant delays. It starts a safety check when an anomaly occurs, and it works without internet. |
| Trigger | A new location update during an active journey. |
| Preconditions | A journey is active, with its planned route stored on the device (UC-05). |
| Postconditions | Journey progress and expected arrival time are updated and stored on the device. If an anomaly was detected, a safety check has started (UC-07). |
| Normal Flow | 1\. The journey remains active. 2. The system obtains the location at intervals of no more than 30 seconds (PER-2). 3. The system records the location on the device and compares it with the planned route. 4. The system updates journey progress. 5. The system updates the expected arrival time (FR-17). 6. The system checks for route deviation within 2 seconds of receiving the location (PER-3, FR-16). 7. The system checks for a significant delay (FR-18). 8. If a deviation or delay is detected, the system starts a safety check (FR-19; UC-07). |
| Alternative Flows | **3a. Internet lost:** monitoring continues offline. Journey data is stored on the device and synced later (FR-20; UC-12). **5a. Updated route information unavailable:** the expected arrival time is calculated from the route stored at journey start. **6a. Single reading beyond the threshold:** it is not treated as a deviation, and monitoring continues (BR-3). **8a. No anomaly:** monitoring continues. |
| Exceptions | **E1. Location unavailable:** deviation is not evaluated, and tracking resumes when location returns. **E2. Expected arrival time unavailable:** delay detection is marked unavailable. **E3. App restarts during the journey:** stored journey data is preserved (FR-20). **E4. Location permission turned off:** the user is informed, and the journey continues with what still works. The app is blocked once the journey ends (FR-55). |
| Business Rules | BR-1, BR-2, BR-3, BR-4 |
| Assumptions | ASM-3: location data is accurate enough to detect route deviations. ASM-4: the operating system allows background location during an active journey. |

| **Field** | **Guidance** |
|-------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Use Case ID | UC-07 |
| Use Case Name | Respond to Safety Check |
| Actors | **Primary:** Safety User. |
| Description | Lets the user confirm they are safe or ask for help after an SOS, a high-risk condition or a journey anomaly. This means not every anomaly is treated as an emergency, and a user who cannot respond still gets help. |
| Trigger | The system starts a safety check from UC-02, UC-04 or UC-06. |
| Preconditions | An SOS activation, high-risk condition or journey anomaly that requires confirmation has occurred. |
| Postconditions | **Safe response:** the response is recorded, and monitoring continues. **Assistance or no response:** the emergency workflow is active, and emergency communication has started. |
| Normal Flow | 1\. The system displays the safety check. 2. The user confirms they are safe. 3. The system records the response. 4. Monitoring continues. |
| Alternative Flows | **2a. User requests assistance:** the system enters the emergency workflow, and emergency communication starts (UC-08). **2b. No response:** the configured response period expires. The system escalates and starts emergency communication, and the alert is generated within 3 seconds (PER-4; FR-6). A response received before the period expires cancels escalation. |
| Exceptions | **E1. Emergency communication unavailable at escalation:** the system uses SMS fallback (FR-23) and queues eligible operations (FR-44). |
| Business Rules | BR-1, BR-2, BR-5 |
| Assumptions | None specific to this use case. |

| **Field** | **Guidance** |
|-------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Use Case ID | UC-08 |
| Use Case Name | Send Emergency Alert |
| Actors | **Primary:** System (automated). **Secondary:** Firebase Cloud Messaging (FCM), Device SMS and Cellular Network, Trusted Contact (recipient). |
| Description | Sends emergency alerts to the trusted contacts selected for SOS sharing. Alerts go by push notification through the application when internet is available, and by SMS when it is not. The status of every attempt is recorded. |
| Trigger | The emergency state becomes active, through UC-02, UC-03 or escalation in UC-07. |
| Preconditions | The emergency state is active. At least one active trusted contact (one who has accepted the invite) is selected for SOS sharing. |
| Postconditions | **Success:** each selected contact has received the alert, and the status of every attempt is recorded and shown to the user. **Failure:** alerts that failed or could not be sent are kept for retry and shown as failed or pending. |
| Normal Flow | 1\. The emergency state is active. 2. The system identifies the active trusted contacts selected for SOS sharing. 3. The system checks which communication channels are available (FR-42). 4. The system prepares the alert within 3 seconds (PER-4). 5. With internet available, the system sends a push alert through FCM to each selected contact’s application. 6. The system records the status of each attempt and shows it to the user (FR-27). |
| Alternative Flows | **5a. Internet unavailable:** the system sends an emergency SMS with the user’s current location to each selected contact, provided cellular service, SMS permission and device support are available (FR-23, BR-5). **5b. Neither channel available:** the alert is queued for retry (FR-44, FR-25). |
| Exceptions | **E1. Sending fails:** the attempt is recorded as failed and retried (FR-25), without creating duplicates (BR-13). **E2. Invalid phone number:** that SMS is marked failed, and the user is informed. **E3. Delivery to one contact fails:** alerts to the other contacts continue (FR-26). **E4. All retries fail:** the alert is marked failed, and the user receives a recovery instruction (USE-6). **E5. No contact selected for SOS sharing:** the user is told what is missing and how to fix it. |
| Business Rules | BR-5, BR-6, BR-13, BR-17, BR-18 |
| Assumptions | ASM-5: each safety user configures at least one trusted contact. ASM-6: cellular coverage is available when internet is not. |

| **Field** | **Guidance** |
|-------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Use Case ID | UC-09 |
| Use Case Name | Share Emergency Location |
| Actors | **Primary:** System (automated). **Secondary:** Device Location Services (GPS), Trusted Contact (recipient). |
| Description | During an emergency, shares the user’s current location with the trusted contacts selected for SOS sharing, so they know where the user is. No one else receives it. |
| Trigger | The emergency state becomes active, and new locations arrive while it stays active. |
| Preconditions | The emergency state is active. |
| Postconditions | The selected contacts have the user’s location, and the sharing status is recorded. |
| Normal Flow | 1\. The emergency state is active. 2. The current location is available. 3. The system checks which trusted contacts are selected for SOS sharing. 4. The system sends the location over the internet to each selected contact’s application. 5. The system records the status. |
| Alternative Flows | **4a. Internet unavailable:** the location is included in the SMS alert instead (UC-08, flow 5a). |
| Exceptions | **E1. Current location unavailable:** the system shares the most recent known location and shows when it was recorded (FR-24). **E2. No channel available:** the location update is queued for retry (FR-44). |
| Business Rules | BR-5, BR-7 |
| Assumptions | ASM-3: device location data is accurate enough. ASM-6: cellular coverage is available when internet is not. |

| **Field** | **Guidance** |
|-------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Use Case ID | UC-10 |
| Use Case Name | Start SOS Voice Session |
| Actors | **Primary:** Safety User. **Secondary:** Trusted Contact (authorized for SOS voice). |
| Description | Lets the safety user speak with authorized trusted contacts in real time during an emergency, through an in-app push-to-talk session. The session needs internet; if voice fails, emergency communication continues through the other channels. |
| Trigger | The safety user starts SOS voice during an active emergency. |
| Preconditions | The emergency state is active, and internet is available. At least one trusted contact is authorized for SOS voice. The microphone permission was granted during onboarding. |
| Postconditions | **Success:** a voice session is active with the authorized contacts who joined, and its connection state is shown. **Failure:** the user is told voice is unavailable, and emergency communication continues through the other channels (FR-35). |
| Normal Flow | 1\. The emergency state is active. 2. The user starts SOS voice. 3. The system identifies the contacts authorized for SOS voice. 4. A signaling session begins. 5. WebRTC negotiation takes place, and the voice is relayed through the TURN server when a direct connection is not possible. 6. Each authorized contact’s application joins automatically (FR-31). 7. The voice session becomes active as push-to-talk: while a participant presses the talk control, their voice is transmitted to the others (FR-29, FR-32). 8. The system monitors the connection and shows whether it is connecting, connected or disconnected (FR-33). |
| Alternative Flows | **6a. A contact’s device cannot be reached:** that contact is shown as not joined, and the session continues with the others. |
| Exceptions | **E1. No internet:** the user is told voice is unavailable, and emergency communication continues through the other channels (FR-35). **E2. No contact authorized for SOS voice:** the user is told how to authorize one. **E3. Connection fails:** the system detects the failure, reports it to the user and starts the communication fallback (FR-34, FR-35). **E4. An unauthorized account tries to join:** it is rejected. |
| Business Rules | BR-5, BR-9, BR-17 |
| Assumptions | None specific to this use case. |

| **Field** | **Guidance** |
|-------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Use Case ID | UC-11 |
| Use Case Name | Store Incident Information |
| Actors | **Primary:** Safety User; System. **Secondary:** Device Location Services (GPS), Trusted Contact (recipient of shared incidents). |
| Description | Keeps a record of each emergency incident: its location information and the user’s typed details. The record is stored on the device first and synced to the backend. The user can review incidents and choose which trusted contacts can see each one. |
| Trigger | An emergency is activated, which creates the incident record. Later, the user adds details to an incident, reviews it or shares it. |
| Preconditions | An emergency incident exists. The user is signed in. |
| Postconditions | The incident information is stored in the encrypted local database and synced when internet is available. It is shared only with the trusted contacts the user selected. |
| Normal Flow | 1\. An emergency incident exists. 2. The system captures the location when the emergency starts and while it stays active (FR-36). 3. The user can add typed text details, during the emergency or after it ends; photos, audio and video are not accepted (FR-38). 4. The system stores the information in the encrypted local database (FR-37). 5. When internet is available, the system syncs the incident information to the backend automatically (FR-39; UC-12). |
| Alternative Flows | **5a. User shares an incident:** the user selects which trusted contacts can see the incident and confirms. Those contacts can see its location information and details in their application, and a contact who is removed can no longer see it (FR-40). **5b. User reviews incidents:** the user opens the incident list and any incident’s details, which load from the device without internet (FR-41). **5c. User signs in on a new phone:** the system restores the user’s synced incidents from the backend (FR-41). |
| Exceptions | **E1. Location unavailable:** the record shows the location as unavailable, the system keeps trying, and the emergency continues (FR-36). **E2. Saving fails, for example because storage is full:** the user is told, typed text stays on screen, and the emergency continues (FR-37, FR-38). **E3. Empty details entry:** it is not saved, and the user is asked to enter some text. **E4. No internet for sync or sharing:** the change is queued and applied when connectivity returns, without creating duplicates (FR-39, FR-40). **E5. A person who is not a trusted contact:** they cannot be selected for sharing. |
| Business Rules | BR-8, BR-10, BR-11, BR-13, BR-14, BR-17 |
| Assumptions | ASM-3: device location data is accurate enough. |

| **Field** | **Guidance** |
|-------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Use Case ID | UC-12 |
| Use Case Name | Synchronize Offline Data |
| Actors | **Primary:** System (automated). |
| Description | Sends the data and operations queued while offline to the backend once connectivity returns. Emergency-related operations go first, and no duplicate records are created. |
| Trigger | Internet connectivity is restored (FR-42). |
| Preconditions | Operations are queued in the encrypted local database because internet was unavailable (FR-44). |
| Postconditions | **Success:** queued operations are processed and removed from the queue, and the local sync status is updated. **Failure:** operations that failed stay queued for retry. |
| Normal Flow | 1\. Data and operations are stored on the device because internet is unavailable. 2. The system detects that connectivity has been restored (FR-42). 3. The system identifies the queued operations: emergency-related operations first, then the rest in the order they were queued (FR-48). 4. The system sends them to the backend, each processed within 5 seconds, excluding server and network delays (PER-6). 5. The backend processes them without creating duplicate records. 6. The system updates the local sync status and removes completed operations from the queue. |
| Alternative Flows | None. |
| Exceptions | **E1. Transmission fails:** the operation stays queued and is retried, with longer waits after each attempt, until it succeeds (FR-45). **E2. The phone shows a connection, but the backend cannot be reached:** internet is treated as unavailable, and operations stay queued (FR-42). **E3. The queue cannot be saved, for example because storage is full:** the user is told (FR-44). |
| Business Rules | BR-13 |
| Assumptions | None specific to this use case. |

| **Field** | **Guidance** |
|-------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Use Case ID | UC-13 |
| Use Case Name | Manage Trusted Contacts |
| Actors | **Primary:** Safety User. **Secondary:** Trusted Contact (accepts the invite), Device SMS and Cellular Network (sends the invite). |
| Description | Lets the user add, edit and remove trusted contacts. A new contact is invited by SMS and becomes active only after installing the application, signing in and accepting the invite. |
| Trigger | The user opens trusted contact settings. |
| Preconditions | The user is signed in, and onboarding is complete, including the contacts and SMS permissions. |
| Postconditions | **Success:** the updated contact configuration is saved and available to emergency workflows. A new contact stays pending until they accept. **Failure:** the configuration is unchanged, and the user is told what to correct. |
| Normal Flow | 1\. The user opens trusted contact settings. 2. The user chooses to add a contact. 3. The user picks a person from the phone’s contacts. 4. The system validates the entry. 5. The system sends the person an invite by SMS and shows them as pending. 6. The contact installs the application, signs in (UC-01) and accepts the invite. 7. The system makes the contact active, and the new configuration becomes available to emergency workflows. Each add, edit or remove takes no more than five interactions (USE-5). |
| Alternative Flows | **2a. Edit a contact:** the user changes the contact’s settings, such as SOS sharing selection (BR-7) or SOS voice authorization (FR-30), and the system saves the change. **2b. Remove a contact:** the system removes the contact, who receives no further alerts, location or incident information. **4a. Offline change:** the change is saved on the device and synced when connectivity returns. |
| Exceptions | **E1. Invalid entry:** the user’s own number, a contact who has already been added, or an entry without a phone number is rejected. **E2. Invite cannot be sent:** the user is told and can resend it. **E3. Contact has not accepted:** the contact is shown as pending and receives no alerts (BR-18). **E4. Another account tries to change the user’s trusted contacts:** the change is rejected. |
| Business Rules | BR-6, BR-7, BR-9, BR-11, BR-17, BR-18 |
| Assumptions | ASM-5: each safety user configures at least one trusted contact with a valid phone number. |

| **Field** | **Guidance** |
|-------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Use Case ID | UC-14 |
| Use Case Name | Manage Privacy/Consent |
| Actors | **Primary:** Safety User. |
| Description | Lets the user review and change their privacy and consent choices, including stopping the sharing of any incident, from one place. It also covers what happens when a required permission is turned off later. |
| Trigger | The user opens privacy settings, or the system detects that a required permission or setting has been turned off. |
| Preconditions | The user is signed in, and onboarding is complete. |
| Postconditions | Changed choices are saved, synced and applied by every module that shares data. If a required permission was turned off, the app stays blocked until it is restored. |
| Normal Flow | 1\. The user opens privacy settings. 2. The system displays the available controls, including an overview of every shared incident and who can see it (FR-54). 3. The user changes a setting. 4. The system validates the setting, stores it on the device and syncs it (FR-57). 5. The relevant modules apply the new setting. |
| Alternative Flows | **3a. Stop sharing an incident:** from the overview, the user stops sharing an incident with a contact, who can no longer see it (FR-54). **4a. Offline change:** the change is saved on the device and applied when connectivity returns. |
| Exceptions | **E1. A required permission or setting is turned off in the phone’s settings:** the system detects this when the app opens or returns to the foreground, and blocks the app until it is restored. An active emergency or journey continues, and the block applies once it ends (FR-55). **E2. Android no longer shows the permission prompt:** the user is directed to the app’s page in the phone’s settings. |
| Business Rules | BR-8, BR-11, BR-16 |
| Assumptions | ASM-2: users do not revoke required permissions after onboarding. |

## 3.3 Business Rules

| **BR ID** | **Business Rule** | **Source or Rationale** | **Related FR or UC** | **Priority** |
|-----------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------|--------------|
| BR-1 | A detected anomaly (elevated risk, route deviation or significant delay) shall trigger a safety check first. It shall be treated as an emergency only when the user requests help or does not respond. | Approved principle: safety checks come before escalation, and not every anomaly is an emergency. | FR-4, FR-5, FR-12, FR-19; UC-06, UC-07 | High |
| BR-2 | The safety check response period, route deviation threshold, delay threshold and low-battery level shall use system default values unless the safety user changes them in their safety preferences. | The FRs refer to "configured" values; users configure them through safety preferences. | FR-6, FR-16, FR-18, FR-46, FR-51 | High |
| BR-3 | A route deviation shall be identified only when the user's location remains beyond the configured deviation threshold. | FR-16; avoids false alerts from a single inaccurate location reading. | FR-16; UC-06 | High |
| BR-4 | A significant delay shall be identified only when journey progress falls behind the expected arrival time by more than the configured delay threshold. | FR-18. | FR-18; UC-06 | High |
| BR-5 | Emergency alerts shall be sent over the internet when connectivity is available. When it is not, alerts shall be sent by SMS if cellular service, SMS permission and device support are available. If neither channel is available, the alert shall be queued for retry. | UC-08 main and alternate flows; FR-23 fallback conditions. | FR-22, FR-23, FR-25, FR-44; UC-08 | High |
| BR-6 | Emergency alerts shall be sent to every trusted contact the safety user has selected for SOS sharing, and to no one else. | Team decision; SEC-3. | FR-22, FR-23, FR-26; UC-08 | High |
| BR-7 | During an emergency, the user's location and help requests shall be shared only with the trusted contacts the safety user has selected for SOS sharing. The user can change this selection in their trusted contact settings. | Team decision; SEC-3. | FR-24, FR-26, FR-52; UC-09, UC-13 | High |
| BR-8 | Incident information shall be shared only with the recipients and through the sharing actions the user authorizes. | SEC-3. | FR-40, FR-54; UC-11 | High |
| BR-9 | Only trusted contacts authorized for SOS voice shall be able to join an SOS voice session. | M5 trusted contact authorization; FR-30. | FR-30, FR-31; UC-10 | High |
| BR-10 | Users shall be authenticated before accessing their safety settings, trusted contacts and stored incident information. | SEC-1. | FR-41, FR-51, FR-52, FR-53; UC-01 | High |
| BR-11 | A safety user shall access and change only their own account data. Trusted contacts shall not change the safety user's account, preferences or trusted contacts. | SEC-2, SEC-7; user role permissions. | FR-52, FR-53; UC-13 | High |
| BR-12 | Until a user's normal pattern has been learned, risk detection shall rely on rule-based risk scoring. | CON-16, ASM-8. | FR-8, FR-9, FR-10, FR-11; UC-04 | High |
| BR-13 | Each queued or retried operation shall be applied only once and shall not create duplicate records. | REL-5. | FR-21, FR-39, FR-45, FR-48; UC-12 | High |
| BR-14 | A failure in a non-essential function shall not end an active emergency or cause loss of active emergency information. | REL-6. | FR-43, FR-47; UC-02 | High |
| BR-15 | When low battery is detected, non-essential functions shall be reduced first so that critical safety functions keep running. | FR-46, FR-47. | FR-46, FR-47 | Medium |
| BR-16 | Before using the application, every user shall grant the location, background location ("Allow all the time"), contacts, SMS, notifications and microphone permissions, and turn off battery optimization and "Pause app activity if unused" for the application. If any of these is later turned off, the application shall be blocked until it is restored. An active emergency or journey continues, and the block applies once it ends. | Team decision; background location, SMS fallback, alerts and voice only work if these are in place before an emergency. | FR-50, FR-55; UC-14 | High |
| BR-17 | Every trusted contact shall install the application, create an account and sign in. Internet-based emergency alerts and SOS voice sessions shall be delivered through the application. | Team decision; push alerts and in-app voice can reach a contact only through the application on a signed-in device. | FR-22, FR-28, FR-30, FR-52, FR-53; UC-08, UC-10, UC-13 | High |
| BR-18 | A trusted contact shall become active, and receive alerts, location, incident information or SOS voice, only after accepting the safety user's invite. | Team decision; the contact agrees to receive emergency information before any is sent. | FR-52; UC-13 | High |
| BR-19 | The user’s learned profile (places, routines and movement patterns) shall stay on the phone unless the user turns on the encrypted backup. The backend shall store only the encrypted backup, shall never hold the passphrase or key needed to decrypt it, and shall not use it to train any model. | Team decision; privacy of personal location and routine data. | FR-57, FR-58; UC-14 | |

## 3.4 Non-Functional Requirements

**Reliability:**

| **ID** | **Requirement** | **Measurement or Target** | **Verification Method** |
|--------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| REL-1 | The system shall successfully process valid manual SOS activations under supported device, permission and operating conditions. | At least 99 out of 100 valid activations succeed. | Controlled test: 100 manual SOS activations on supported test devices, counting those that reach the emergency state. |
| REL-2 | The system shall preserve all locally stored emergency, journey and queued communication data when the application restarts, where device local storage remains available. | No data lost in 100% of tested restart scenarios. | Controlled test: restart the app and the phone during an emergency, an active journey and with operations queued, then compare stored data before and after. |
| REL-3 | The system shall continue all applicable offline-supported safety functions when internet connectivity is unavailable but required device services remain available. | 100% of controlled test cases. | Controlled test with mobile data and Wi-Fi off, running each offline function listed in FR-43. |
| REL-4 | The system shall retain each eligible failed connectivity-dependent operation for later retry. | 100% of controlled network-failure test cases. | Controlled test: cut the network during alert, sync and sharing operations, then check that each failed operation is in the queue. |
| REL-5 | After network connectivity is restored, the system shall resume processing eligible queued operations without creating duplicate records. | At least 99 out of 100 recovery test cases succeed, with zero duplicate records. | Controlled test: queue operations offline, restore connectivity, then check the backend for completed operations and duplicates. |
| REL-6 | A failure of a non-essential system function shall not end the emergency state or cause loss of active emergency information. | 100% of controlled failure-isolation test cases. | Fault injection: make non-essential functions, such as the map display or sync, fail during an active emergency, then check that the emergency state and its information remain. |

**Usability:**

| **ID** | **Requirement** | **Measurement or Target** | **Verification Method** |
|--------|-----------------------------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| USE-1 | The system shall allow a user to activate a manual SOS from the primary emergency interface. | No more than two user interactions. | Walkthrough on the built app, counting interactions from the primary emergency interface to activation. |
| USE-2 | The system shall display the current emergency state and the available emergency actions after a valid emergency activation. | Within 3 seconds. | Timed measurement from activation to display, repeated across test runs. |
| USE-3 | The system shall give a clear confirmation or error indication after user-initiated safety-critical actions. | 100% of safety-critical actions. | Test each safety-critical action (SOS, safety check response, journey start and end, contact changes) for success and failure, checking that an indication appears. |
| USE-4 | The system shall allow a user to start or end a monitored journey from the journey interface. | No more than three user interactions. | Walkthrough on the built app, counting interactions. |
| USE-5 | The system shall allow a user to add, edit or remove a trusted contact from the trusted contact interface. | No more than five user interactions on the safety user’s side. | Walkthrough on the built app, counting interactions. |
| USE-6 | The system shall give an actionable recovery instruction whenever a user-initiated safety-critical operation cannot be completed. | 100% of tested failure scenarios. | Test each failure scenario (no internet, no route, no contact selected, permission turned off), checking that the instruction tells the user what to do. |

**Performance:**

| **ID** | **Requirement** | **Measurement or Target** | **Verification Method** |
|--------|---------------------------------------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------|
| PER-1 | The system shall move from a valid manual SOS activation to the emergency state. | Within 2 seconds in at least 95% of controlled test cases on supported devices. | Instrumented timing over repeated activations on supported test devices. |
| PER-2 | The system shall update the user’s locally processed location during an active monitored journey when location services provide a valid location. | At intervals of no more than 30 seconds. | Test journey, real or simulated (DEP-7), checking the interval between stored location updates. |
| PER-3 | The system shall evaluate each new journey location against the route-deviation criteria. | Within 2 seconds of receiving the location. | Instrumented timing using test journey data (DEP-7). |
| PER-4 | The system shall generate an emergency alert for transmission after the emergency state is activated. | Within 3 seconds, excluding network transmission time. | Instrumented timing from emergency activation to alert generation. |
| PER-5 | The system shall load the primary emergency interface. | Within 3 seconds in at least 95% of controlled test cases on supported devices. | Repeated timed app launches on supported test devices. |
| PER-6 | The system shall process locally queued operations after connectivity is restored. | Within 5 seconds per operation, excluding server response and network transmission time. | Instrumented timing during recovery tests. |

<span id="_Toc243593065" class="anchor"></span>**Security:**

| **ID** | **Requirement** | **Measurement or Target** | **Verification Method** |
|--------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------|
| SEC-1 | The system shall require successful user authentication before allowing access to account-specific safety settings, trusted contacts and stored incident information. | 100% of controlled test cases: protected screens and data are reachable only after sign-in. | Try to open each protected screen and call each protected backend endpoint while signed out. |
| SEC-2 | The system shall prevent unauthorized users from changing trusted contacts, emergency preferences, consent settings or other protected safety configurations. | 100% of unauthorized change attempts are rejected. | Try to change another user’s contacts, preferences and consent settings, using a second test account and an unauthenticated client. |
| SEC-3 | The system shall restrict incident information sharing to the recipients and sharing actions the user authorizes. | 100% of controlled test cases: incident information reaches only the selected recipients. | Share a test incident with one of two test contacts and check the other cannot see it, including after the share is removed. |
| SEC-4 | The system shall transmit protected user and emergency information only through authenticated and authorized communication channels. | 100% of protected traffic uses HTTPS or secure WebSockets with a valid sign-in token; 100% of requests without a valid token are rejected. | Inspect app network traffic during tests, and send requests to protected endpoints with no token or an invalid one. |
| SEC-5 | The system shall enforce Android platform permission controls for location, SMS, notifications, microphone and other protected resources required by applicable features. | 100% of controlled test cases: no protected resource is used without its permission. | Run each feature with its permission turned off, and check that the resource is not accessed and the app behaves as FR-55 requires. |
| SEC-6 | The system shall not transmit the user’s location or incident information to anyone the user has not selected or authorized. Location shall be sent to trusted contacts only during an emergency, and only to contacts selected for SOS sharing. | 100% of controlled test cases: no location outside an emergency, no location to unselected contacts, and no incident information to contacts it was not shared with. | Inspect network traffic and the test contacts’ apps during tests with selected and unselected test contacts. |
| SEC-7 | The system shall reject unauthorized requests to access or change user-specific emergency and incident information. | 100% of controlled authorization test cases. | Authorization test suite against the backend endpoints, using unauthenticated, wrong-user and trusted contact accounts. |
| SEC-8 | The system shall record security-relevant access or authorization failures needed for security monitoring, without storing unnecessary personal information. | 100% of failed sign-ins and unauthorized access attempts are logged, and no log entry contains locations, incident details or passwords. | Trigger failed sign-ins and unauthorized requests, then review the security log entries. |

<span id="_Toc243593066" class="anchor"></span>**Maintainability**

| **ID** | **Requirement** | **Measurement or Target** | **Verification Method** |
|--------|-----------------------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------|
| MNT-1 | The mobile application shall be organized into separate code modules matching M1 to M8, which interact only through defined interfaces. | Each of M1 to M8 has its own code module, and no module directly uses another module’s internal code. | Code review of the project structure and module imports. |
| MNT-2 | The core logic of the mobile application and the backend shall be covered by automated tests. | At least 70% line coverage of the business logic in each. | Coverage report from the automated test run. |
| MNT-3 | Every backend API endpoint shall be documented with its method, path, request, response and error codes. | 100% of endpoints are documented. | Documentation review against the list of endpoints in the code. |

<span id="_Toc243593067" class="anchor"></span>**Availability**

| **ID** | **Requirement** | **Measurement or Target** | **Verification Method** |
|--------|---------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------|
| AVL-1 | The backend services (API, voice signaling, TURN server and database) shall be available for use. | At least 99% uptime per month during testing and evaluation. | Automated health check of each service every 5 minutes over 30 days; uptime is successful checks divided by total checks. |
| AVL-2 | On-device safety functions shall remain available when the backend cannot be reached. | SOS activation, safety checks, SMS alerts and monitoring of started journeys work in 100% of controlled test cases. | Controlled test: stop the backend while the phone keeps internet access, then run each function. |

<span id="_Toc243593068" class="anchor"></span>

**Compatibility**

| **ID** | **Requirement** | **Measurement or Target** | **Verification Method** |
|--------|-----------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------|
| CMP-1 | The mobile application shall install and operate on Android 10 (API 29) through Android 16 (API 36). | All acceptance tests pass on Android 10 and on Android 16. | Run the acceptance tests on Android 10 and Android 16 test devices. |
| CMP-2 | The mobile application shall install and operate on iOS 15 and later. | The app installs, and the core flows (sign-in, manual SOS, push alerts and journey monitoring) pass on an iOS 15 or later test device. | Run the core-flow tests on an iOS test device. |
| CMP-3 | The admin dashboard shall operate correctly on current versions of Chrome, Edge, Firefox and Safari on desktop. | All admin dashboard functions work in each of the four browsers. | Run the admin dashboard test checklist in each browser. |

<span id="_Toc243593069" class="anchor"></span>**Privacy**

| **ID** | **Requirement** | **Measurement or Target** | **Verification Method** |
|--------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------|
| PRV-1 | The admin dashboard shall not expose users’ locations, journeys, incident details, trusted contacts’ details or voice content, and shall show phone numbers masked to the last 4 digits. | 100% of admin screens and admin API responses. | Review every admin screen and admin API response using test accounts that hold full data. |
| PRV-2 | SOS voice sessions shall not be recorded or stored. | No audio is stored on the device or the server after any test session. | After test voice sessions, inspect device storage, the backend database and server storage for audio. |
| PRV-3 | The system shall store the user’s location only during an active monitored journey or an active emergency. | No location records are stored outside these periods in 100% of test cases. | Use the app for a test period with no journey or emergency, then inspect the local and server databases. |
| PRV-4 | The learned profile shall leave the phone only as an encrypted backup the user has turned on, and the backend shall never receive the passphrase or the key needed to decrypt it. | 100% of controlled test cases: no profile data is sent with backup off; only encrypted data is stored with backup on; no passphrase or key appears in traffic or server storage. | Inspect network traffic and server storage with backup off and on, and try to read the stored backup without the passphrase. |

## 3.5 External Interface Requirements

.**User Interface Requirements**

**UI-1 (GUI standard):** The mobile application and the admin dashboard shall each use one consistent design system for colors, fonts, icons and controls across all screens, following the conventions of their platforms.

**UI-2 (Visual elements):** Emergency actions such as SOS shall be visually distinct from all other controls. The specific fonts, icons and color scheme shall be defined in the team’s UI design.

**UI-3 (Screen layout):** Mobile screens shall fit supported phone screen sizes without clipped content or horizontal scrolling. The admin dashboard shall fit desktop browser windows.

**UI-4 (Navigation and help):** The primary emergency interface shall be reachable from the app’s main navigation, and a manual SOS shall need no more than two interactions from it (USE-1). Each permission request shall explain why it is needed (FR-50).

**UI-5 (Messages and notifications):** Every safety-critical action shall show a clear confirmation or error (USE-3). Every failed safety-critical operation shall show an actionable recovery instruction (USE-6). An ongoing notification shall be shown while a journey is active (FR-15).

**UI-6 (Localization):** The mobile application shall be available in English and Urdu, and the user shall be able to choose the language. All screens, notifications and SMS text shall exist in both languages, and Urdu screens shall use a right-to-left layout.

**UI-7 (Accessibility):** The application shall respect the phone’s text-size settings, give screen-reader labels to its controls, and use controls large and clear enough to operate under stress.

**UI-8 (Admin dashboard):** The admin dashboard shall be in English only. It shall present admin operations in a desktop web interface, showing phone numbers masked to the last 4 digits and none of the restricted user data (CON-15, PRV-1).

**UI-9 (Mock-ups):** The Figma prototype and earlier UI mock-ups are conceptual and are not committed designs.

| **Interface ID** | **Interface Type** | **External Element** | **Data or Interaction** | **Protocol or Standard** | **Error Handling** |
|------------------|--------------------|-----------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| SI-1 | Software | Firebase Authentication | Sign-up, sign-in, email verification and password reset for users and administrators. The backend verifies each request’s Firebase ID token, and the admin role is read from Firebase custom claims. | Firebase Authentication SDKs (Flutter, web) and Firebase Admin SDK (backend), over HTTPS | Failed sign-in shows a message (FR-53). A request with a missing or invalid token is rejected (SEC-4, SEC-7). |
| SI-2 | Software | Firebase Cloud Messaging (FCM) | The app registers its device token after sign-in. The backend sends emergency push alerts to the apps of the trusted contacts selected for SOS sharing. | FCM HTTP v1 API, through the Firebase Admin SDK | A failed send is recorded as failed and retried (FR-25, FR-27). |
| SI-3 | Software | Mapbox | Map display in the app. Route between origin and destination obtained at journey start, plus route data for the expected arrival time. | Mapbox Maps SDK for Flutter (mapbox_maps_flutter); Mapbox Directions API v5, over HTTPS | If no route can be obtained, the journey is not started (FR-13). If the map can’t load, monitoring continues using the stored route. |
| SI-4 | Software | Backend REST API (Node.js 24 LTS, Express 5) | The mobile app syncs journeys, incidents, sharing choices, settings and trusted contacts, and sends alert requests. | REST with JSON over HTTPS | Failed requests are queued and retried without duplicates (FR-44, FR-45, BR-13). |
| SI-5 | Software | Signaling service (Socket.IO 4) | Exchanges session-setup messages between the safety user’s and contacts’ apps for SOS voice. | Socket.IO 4 over secure WebSockets (WSS) | A failed or lost session is reported, and the communication fallback starts (FR-34, FR-35). |
| SI-6 | Software | TURN server (coturn) | Relays voice media when a direct connection between devices is not possible. | TURN/STUN | If the relay fails, the voice failure is handled as in FR-34 and FR-35. |
| SI-7 | Software | Server database (PostgreSQL 18) | Stores synced user, contact, journey and incident data. Only the backend connects to it. | PostgreSQL client protocol | The backend returns an error, and the app keeps the operation queued for retry. |
| SI-8 | Software | On-device database (drift with SQLCipher) | Stores journey data, incidents, settings and the operation queue on the phone. | SQLite, encrypted with SQLCipher | If a save fails, the user is told and the emergency continues (FR-37, FR-44). |
| SI-9 | Software | Mobile operating systems (Android 10–16, API 29–36; iOS 15 and later) | Location services, SMS, notifications, runtime permissions, background location service and battery status. | Platform APIs, accessed through Flutter plugins and platform code | A required permission or setting turned off blocks the app until it is restored. An active emergency or journey continues (FR-55). |
| SI-10 | Software | Admin dashboard (React, Vite, TypeScript) | Admin-only operations: account management, system health, alert delivery totals, sync status, security logs and default settings. | REST with JSON over HTTPS, using a Firebase ID token with the admin custom claim | A request without a valid admin claim is rejected and logged (SEC-7, SEC-8). |
| HI-1 | Hardware | GPS/GNSS receiver, through the OS location services | Location fixes during an active journey, at intervals of no more than 30 seconds (PER-2), and during an emergency. | OS location services | If location is unavailable, the affected indicators are marked unavailable and the last known location is shared (FR-8, FR-24). |
| HI-2 | Hardware | Device hardware button | The configured press pattern starts the emergency workflow (FR-2). | OS hardware events, where the device and OS allow capture | If the event can’t be captured, no activation is reported and other methods remain available. |
| HI-3 | Hardware | Microphone and speaker | Captures and plays voice during SOS voice sessions. | OS audio interfaces, through flutter_webrtc | If audio fails, the voice failure is handled as in FR-34 and FR-35. |
| HI-4 | Hardware | Cellular modem and SIM | Sends emergency SMS alerts and trusted contact invites. | GSM/cellular SMS | With no cellular service, the alert is queued for retry (FR-23). |
| HI-5 | Hardware | Battery | Reads the battery level to start power saving at the low-battery level, 15% by default (FR-46). | OS battery status interface | If the level can’t be read, normal operation continues. |
| CI-1 | Communications | Backend services | All app and admin dashboard requests. | HTTPS (TLS) | A failed connection is treated as offline and the operations are queued (FR-42). |
| CI-2 | Communications | Signaling service | Voice session setup messages. | Secure WebSockets (WSS) | As SI-5. |
| CI-3 | Communications | Other participants’ devices | SOS voice media, sent directly or relayed through TURN. | WebRTC, encrypted with DTLS-SRTP | As SI-6. |
| CI-4 | Communications | Trusted contacts’ applications | Emergency push alerts and notice of shared incident information. | FCM push notifications | As SI-2. |
| CI-5 | Communications | Trusted contacts’ phones | SMS emergency alert containing the alert text, the user’s coordinates and a Google Maps link in the form https://www.google.com/maps/search/?api=1&query=LAT%2CLNG, written in the safety user’s selected language. | SMS, sent from the safety user’s phone | An invalid number is marked failed and the user informed. With no service, the alert is queued. Urdu text is sent as Unicode SMS, so one alert may be split into more parts. |
| CI-6 | Communications | Invited person’s phone | SMS invite with instructions to install the application and accept. | SMS | If sending fails, the user is told and can resend (FR-52). |
| CI-7 | Communications | User’s email inbox | Email verification link and password-reset email. | Email sent by Firebase Authentication | If the email doesn’t arrive, the user can request it again. |
| CI-8 | Communications | Administrator’s web browser | Access to the admin dashboard on a separate subdomain. | HTTPS (TLS) in current Chrome, Edge, Firefox and Saf | |

**Chapter Summary**

This chapter specified the functional requirements for modules M1 to M8. Each requirement has a unique identifier, a priority, its expected response to valid input, invalid input and error conditions, and observable acceptance criteria. It described the interaction between actors and the system through use cases UC-01 to UC-14, and stated the business rules that the requirements and use cases reference. It defined measurable non-functional requirements for reliability, usability, performance, security, maintainability, availability, compatibility and privacy, each with a verification method. It also specified the external interfaces, including those of the admin dashboard. The next chapter translates these requirements into the system’s architecture and design.

# Chapter 4: System Design

This chapter translates approved requirements into architecture, models, data structures, interface design, security controls, operational behavior and an implementation plan.

## 4.1 Design Methodology and Software Process Model

**Design Methodology**

The system uses **object-oriented design**.

- **Matches the implementation languages.** The mobile application is written in Dart (Flutter), and the backend and admin dashboard in TypeScript. Both are object-oriented.

- **Continues from the requirements.** The requirements were captured through use case analysis (UC-01 to UC-14), which leads directly into object-oriented models such as class, sequence and state diagrams (Section 4.3).

- **Supports modularity and testing.** Each module, M1 to M8, is designed as a group of classes behind defined interfaces. This keeps modules separate (MNT-1) and allows them to be tested independently (MNT-2).

- **Maps cleanly to data.** The main domain objects (user, trusted contact, journey, incident, alert and queued operation) become classes and database entities (Section 4.4).

- **Covers event-driven behavior.** Background behavior, such as location updates, connectivity changes and safety check timeouts, is modeled with state diagrams and the event-response analysis from Section 2.5.

**Software Process Model**

The project follows a **Scrum-based incremental model**. The system is built in increments, each delivering complete, working modules, and each increment is developed in two-week sprints from a prioritized backlog.

- **Scope:** the backlog follows the priorities in Section 3.1. High-priority requirements, starting with the core emergency path (sign-in, SOS and emergency alerts), are built first. If time runs short, Low and some Medium requirements can be deferred without breaking the core path.

- **Risks:** the highest technical risks are tested in the earliest sprints with small prototypes. These include Android background location limits, voice connectivity through the TURN server, and the accuracy of on-device pattern learning. Each sprint ends with testing on real phones.

- **Team:** Scrum is kept light for a three-member team, with sprint planning, short regular stand-ups, a sprint review and a retrospective. The team gives the supervisor regular progress updates and collects feedback.

- **Evaluation schedule:** increments are aligned with the FYP2 and FYP3 evaluations, so each evaluation sees a working build. Requirement changes, such as the planned UI changes, enter the backlog at sprint boundaries.

- **Definition of done:** a backlog item is done when it meets its acceptance criteria in Section 3.2 and the related NFR targets in Section 3.4.

## 4.2 Architectural Design

The system is a client-server application with an offline-first mobile client. It has four subsystems:

- a Flutter mobile application, used by safety users and trusted contacts

- backend services on a single Linux virtual machine

- a PostgreSQL server database

- a web-based admin dashboard

The mobile application runs all critical safety functions on the phone. The backend handles sign-in checks, synchronization, push alerts and voice-session setup, but is not needed for the basic operation of an active journey. The box-and-line view of the system is Figure 4.1.

#### **Architecture Style**

| **Style or Pattern** | **Where It Is Applied** | **Why** |
|----------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------|
| Client-server | Mobile app and admin dashboard as clients; Node.js backend as server | Central sync, push alerts, voice signaling and administration |
| Offline-first | The mobile app keeps its own encrypted database and an operation queue, and syncs when internet returns | Critical safety functions must work without internet (CON-11, FR-43) |
| Modular | Mobile app divided into modules M1–M8 with defined interfaces | Separate development and testing of each module (MNT-1) |
| Layered | Inside the mobile app and the backend (see Decomposition) | Keeps screens, logic and data access separate |
| Event-driven | Inside the app, modules react to events such as location updates, connectivity changes, safety check timeouts, low battery and the hardware trigger. Voice signaling exchanges events over Socket.IO. | Much of the system's behavior happens without direct user action (event-response analysis, Section 2.5) |

#### **Subsystems**

| **Subsystem** | **Technology** | **Responsibilities** |
|--------------------|----------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Mobile application | Flutter (Dart); drift with SQLCipher | All user-facing features of M1–M8; on-device risk detection; journey monitoring; SMS fallback; local storage and the sync queue |
| Backend services | Node.js 24 LTS, Express 5, TypeScript, Socket.IO 4 | Verifies sign-in tokens; sync endpoints for journeys, incidents, contacts and settings; sends push alerts through FCM; voice-session signaling; admin API; security logging |
| Server database | PostgreSQL 18 | Stores synced user, contact, journey, incident and alert data; reachable only by the backend |
| TURN server | coturn | Relays voice when phones can't connect directly |
| Admin dashboard | React, Vite, TypeScript | Admin operations accepted in Section 2.2, through the admin API |

#### **Module mapping**

| **Module** | **In the Mobile App** | **On the Backend** |
|----------------------------------|----------------------------------------------------------------------------------------------|---------------------------------------------------------|
| M1 Emergency Activation | SOS, hardware trigger, safety check, escalation | None (alerts go through M4) |
| M2 Context-Aware Risk Detection | On-device pattern learning and rule-based scoring, during journeys only | None |
| M3 Smart Journey Monitoring | Route at start (Mapbox), foreground location service, deviation, ETA, delay, offline storage | Journey sync endpoint |
| M4 Emergency Communication | Alert orchestration, SMS sending, alert status | Push alert dispatch through FCM; alert status |
| M5 Instant SOS Voice | WebRTC push-to-talk | Socket.IO signaling; coturn relay |
| M6 Evidence Capture and Security | Incident capture, details, sharing, retrieval | Incident sync, sharing and restore endpoints |
| M7 System Reliability | Connectivity monitor, operation queue, retry, low battery, status | Duplicate-free endpoints (BR-13); health checks |
| M8 Privacy and Consent | Onboarding and permissions, sign-in, trusted contacts, preferences, consent | Token verification, contacts and invites, settings sync |

**Layers inside each part**

- **Mobile app:** Presentation (screens) → Module logic (one part per module, M1–M8) → Domain rules (risk scoring, deviation, delay) → Data and platform (encrypted local database, sync queue, location, SMS, notifications, battery, WebRTC). Shared services such as the database, sync queue, connectivity monitor and sign-in session are used by all modules.

- **Backend:** Routes and socket handlers → Middleware (token and admin-role checks, input validation, logging) → Services (sync, alerts, contacts and invites, incidents, signaling, admin) → Data access (PostgreSQL) and integrations (Firebase Admin SDK).

#### **Deployment View**

The deployment view (Figure 4.2) is drawn from this table.

| **Node** | **Hosted On** | **Runs** | **Connects To** |
|----------------------------------------------------------------------------------|---------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| User's phone | Android 10+ or iOS 15+ smartphone | Flutter app; encrypted local database; foreground location service during journeys | Backend (HTTPS and WSS, port 443); coturn (TURN on port 3478, TURN over TLS on 5349, plus a relay port range); Firebase Auth and FCM; Mapbox; mobile network (SMS) |
| Admin workstation | Desktop browser (current Chrome, Edge, Firefox, Safari) | Admin dashboard, loaded from the VM | Backend admin API (HTTPS); Firebase Auth |
| Linux VM (cloud provider to be selected; region chosen by latency from Pakistan) | Docker | **Nginx reverse proxy:** HTTPS termination, serves the admin dashboard files, forwards API and Socket.IO traffic to the backend. **Backend (one service):** REST API, Socket.IO signaling and admin API. **PostgreSQL 18:** persistent storage volume, internal network only. **coturn:** TURN relay on its own public ports. | Firebase (token checks, FCM); phones and admin browsers |
| Google Firebase | Google cloud | Authentication; Cloud Messaging | Phones, admin browsers, backend |
| Mapbox | Mapbox cloud | Maps SDK tiles; Directions API v5 | Phones |
| Mobile network operators | Cellular network | SMS delivery | Phones |

#### **Architecture Decision Records**

All fifteen ADRs below are **Accepted**.

| **ADR** | **Decision** | **Reason** | **Alternatives Considered** | **Consequences** |
|---------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| ADR-1 | Client-server, offline-first, modular architecture | Approved in the original project document. Critical safety functions must work without internet. | None; approved at the start | The app needs its own database, a sync queue and duplicate-free sync (BR-13) |
| ADR-2 | Flutter (Dart) for the Android and iOS app | The original Kotlin + Jetpack Compose plan can't produce an iOS app; one codebase serves both platforms | Kotlin + Jetpack Compose; React Native; Kotlin Multiplatform | Some platform code (Kotlin/Swift) is needed for SMS, the hardware trigger and background location |
| ADR-3 | drift (SQLite) encrypted with SQLCipher on the device | Offline-first storage that survives restarts and protects safety data | Room (can't be used from Flutter); Firebase Realtime Database offline persistence | The app manages its own sync |
| ADR-4 | Node.js 24 LTS + Express 5 in TypeScript | Original Socket.IO implementation; same language as the admin dashboard; in the approved document | Python + FastAPI | The team works in TypeScript on the server |
| ADR-5 | PostgreSQL 18 as the server database | Relational data (users, contacts, journeys, incidents, alerts); constraints support duplicate-free sync; backend-only access | Firebase Realtime Database; Cloud Firestore; MongoDB; MySQL | Schema migrations needed; ER design in Section 4.4 |
| ADR-6 | Firebase Authentication with email and password; admin role through custom claims checked on every admin route | Managed sign-in, email verification and password reset at no cost | JWTs issued by the backend; phone-number sign-in (billed per SMS) | Depends on Google (DEP-1); the backend verifies Firebase tokens |
| ADR-7 | In-app WebRTC push-to-talk, with Socket.IO 4 signaling and a coturn TURN relay | Forced answering of cellular calls is excluded from scope; many mobile networks block direct connections | WebRTC without a TURN server | Voice needs internet; coturn must be hosted (ADR-10) |
| ADR-8 | Alerts by push through the app when the user's phone has internet, otherwise by on-device SMS; every trusted contact installs the app | Push and voice can only reach contacts who have the app | SMS to contacts without the app; both push and SMS to everyone | BR-5, BR-17; contacts need accounts |
| ADR-9 | Mapbox for maps and routing; route obtained at journey start and stored on the device | Monitoring and deviation checks then work offline; no offline route calculation | Google Maps Platform; OpenStreetMap-based option; starting a journey with tracking only | A journey can't start without internet (FR-13) |
| ADR-10 | Single Linux VM running Docker | Can host coturn and long-lived WebSocket connections | Firebase hosting and serverless functions | A single point of failure for online features; on-device functions and SMS continue if it is down (DEP-3) |
| ADR-11 | Admin dashboard as a separate React + Vite + TypeScript web app on its own subdomain | Uses existing skills, shares TypeScript with the backend, and needs no extra server | Next.js; Flutter Web | A second frontend codebase |
| ADR-12 | Risk detection by on-device learning of each user's personal context plus rule-based scoring, during active journeys only. The detection logic and default parameters are built by the team and shipped in app updates, and are not trained on user data. | Needs no external dataset. Personal location and routine data stays on the phone by default. | Rule-based only; supervised ML with a labelled dataset; always-on detection | The learned profile leaves the phone only if the user opts into an encrypted backup protected by their own passphrase, which the backend can't decrypt (FR-58, BR-19). Test journey data is needed (DEP-7). |
| ADR-13 | Android foreground location service during journeys; background location, battery-optimization exemption and unused-app exemption required at onboarding | Android gives background apps only a few location updates per hour | Background updates without a foreground service | Ongoing notification during journeys; mandatory onboarding (BR-16) |
| ADR-14 | One backend service containing the REST API, Socket.IO signaling and admin API | Simplest to build, deploy and debug for a three-member team | Separate API and signaling services | One Node process to scale; enough for the FYP |
| ADR-15 | Nginx as the HTTPS reverse proxy on the VM | TLS termination, serves the admin dashboard files, routes traffic to the backend | Caddy; no proxy (Node handles TLS itself) | One more component to configure and keep updated |

## 4.3 Design Models

Include only the design models applicable to the project’s architecture and development approach. Explain every model and ensure that all labels and relationships are readable. Do not mechanically include every diagram.

- Use case diagram

- Class diagram

- Sequence diagrams

- Activity diagram

- State diagram

- Component diagram

- Data flow diagrams

Object-oriented projects may use use-case, activity, class, system-sequence, detailed-sequence, state and component diagrams.

Procedural projects may use activity diagrams, data-flow diagrams extended to appropriate levels, structure charts and state diagrams.

Event-driven or real-time projects may use event-response tables, state models and timing or sequence views.

**Use Case Diagram:**

#### **Use Case Emergency and Communication**

<img src="media/image2.png" style="width:6.26806in;height:2.95694in" />

#### **Use Case Account, Journey and Data**<img src="media/image3.png" style="width:6.26806in;height:3.00577in" />

#### **Activity Diagram**<img src="media/image4.png" style="width:5.17546in;height:7.3125in" />

#### **Sequence Diagram**<img src="media/image5.png" style="width:6.26806in;height:5.86736in" />

#### **State Machine**<img src="media/image6.png" style="width:6.26806in;height:2.40069in" />

#### **Data Flow Diagram**

<img src="media/image7.png" style="width:6.26806in;height:3.38889in" />

<img src="media/image8.png" style="width:6.26806in;height:4.53194in" />

<img src="media/image9.png" style="width:6.26806in;height:4.38958in" />

#### **Class Diagram**<img src="media/image10.png" style="width:6.26806in;height:4.34583in" />

## 4.4 Data Design

Data is held in two places:

- **The phone** keeps an encrypted SQLite database (drift with SQLCipher), which is the app's primary store. It holds everything the app needs to work offline.

- **The server** keeps a PostgreSQL 18 database, which holds the data that must be synced or shared, or must survive a lost phone.

#### **Information Flow**

1.  **Capture:** the app records data on the phone: locations, journey state, risk events, incident evidence, settings and contact changes.

2.  **Store locally:** each record is saved in the encrypted local database, with an ID generated on the phone.

3.  **Queue:** anything the server needs becomes a queued operation (FR-44).

4.  **Sync:** when internet is available, queued operations go to the backend over HTTPS, emergency operations first (FR-48).

5.  **Validate and store:** the backend checks each request and writes it to PostgreSQL.

6.  **Share and restore:** the backend serves shared incidents to trusted contacts (FR-40). On a new phone, it restores the user's incidents (FR-41) and, if the user opted in, the encrypted learned-profile backup (FR-58).

Risk scores, ETA and deviation results are calculated on the phone as needed and are not stored. Only risk events and their safety-check outcomes are kept.

The learned profile is the user's personal learned context: familiar places, routines and movement patterns. It is not a separate AI model. The risk-detection logic and its default parameters are built by the team and shipped in app updates, and are not trained on user data.

#### **Units and Formats**

- **Time durations:** seconds, minutes or hours, with the unit in the attribute name (for example, safetyCheckTimeoutSeconds).

- **Distance and location accuracy:** meters.

- **Percentages, including battery:** %.

- **Coordinates:** decimal degrees.

- **Phone numbers:** E.164 format.

- **Timestamps:** stored in UTC, and exchanged with the backend as ISO 8601.

#### **Storage and Retention**

| **Data** | **On the Phone** | **On the Server** | **Retention** |
|----------------------------------------------------|---------------------|--------------------------------------------------------------------|------------------------------------------------------------------------------------|
| User (profile, safety preferences, device details) | Yes (no push token) | Yes | Until the account is deleted |
| Consent | Yes | Yes | Until the account is deleted |
| TrustedContact | Yes | Yes | Until removed or the account is deleted |
| Journey summary and its RiskEvents | Yes | Yes | Until the account is deleted |
| Journey route and JourneyLocation | Yes | No | Location points deleted 30 days after the journey ends |
| Incident, Evidence, IncidentShare | Yes | Yes | Until the account is deleted |
| EmergencyAlert | Yes | Yes | Until the account is deleted |
| LearnedProfile | Yes, encrypted | Only as an optional encrypted backup that the server can’t decrypt | Until the account is deleted; the backup is deleted when the user turns backup off |
| QueuedOperation | Yes | No | Removed once completed |
| VoiceSession (no audio) | No | Yes | Until the account is deleted |
| SecurityLog, AdminActivityLog | No | Yes | 90 days, then deleted automatically unless a documented retention exception exists |
| SystemDefaults | No | Yes | Until changed by an administrator |

Deleting an account removes all of that user's data from the server. Log entries that refer to the user follow the 90-day log retention. Expired data is removed by scheduled cleanup jobs: one on the server for logs, and one on the phone for journey location points.

#### **Validation and Integrity**

- **In the app:** inputs are checked as the FRs require. A destination is needed to start a journey (FR-13). Incident text can't be empty (FR-38). A trusted contact must have a phone number, can't be the user's own number, and can't be added twice (FR-52).

- **On the backend:** every request is checked against a defined schema before anything is stored. Every record must belong to the signed-in user (BR-11), or be shared with them (FR-40).

- **Duplicate-free sync:** a record's ID is generated on the phone and used as its primary key on both sides. A resent operation hits the same key and is ignored rather than stored twice (BR-13, REL-5).

- **Consistency:** related rows, such as an incident and its evidence, are written in a single database transaction.

#### **Data Dictionary**

| **Entity** | **Stored** | **Description** | **Attributes (type)** | **Methods (parameters)** |
|------------------|-----------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------|
| AdminActivityLog | Server | One action taken by an administrator; kept 90 days | id (UUID); adminId (Text); action (Text); targetUserId (Text, optional); performedAt (Timestamp, UTC) | record(adminId, action, targetUserId); deleteExpired(days) |
| Consent | Device, Server | The user's consent record. SOS sharing and voice choices are held on TrustedContact, and incident sharing on IncidentShare (FR-57). | userId (Text); onboardingConfirmedAt (Timestamp, UTC); profileBackupEnabled (Boolean, default false) | confirmOnboarding(); setProfileBackup(enabled) |
| EmergencyAlert | Device, Server | One alert to one trusted contact for one incident, with its delivery status (FR-27) | id (UUID); incidentId (UUID); trustedContactId (UUID); channel (Enum: push, sms); status (Enum: pending, successful, failed, retrying); attemptCount (Integer); lastAttemptAt (Timestamp, UTC); failureReason (Text, optional); createdAt (Timestamp, UTC) | send(); markResult(status, failureReason); scheduleRetry(delaySeconds) |
| Evidence | Device, Server | Information captured for an incident: a location or a typed detail | id (UUID); incidentId (UUID); type (Enum: location, text_detail); latitude, longitude (Decimal, degrees; location only); accuracyMeters (Decimal, m; location only); locationAvailable (Boolean; location only); text (Text; text_detail only); recordedAt (Timestamp, UTC) | recordLocation(incidentId, latitude, longitude, accuracyMeters); addDetail(incidentId, text) |
| Incident | Device, Server | The record of one emergency | id (UUID); userId (Text); trigger (Enum: manual, hardware, discreet, risk, safety_check); startedAt (Timestamp, UTC); endedAt (Timestamp, UTC; null while the emergency is active, set when the user confirms "I'm safe"); syncStatus (Enum: pending, synced; device only) | create(userId, trigger); end(); shareWith(trustedContactIds); stopSharing(trustedContactId) |
| IncidentShare | Device, Server | Supporting entity: permission for one trusted contact to see one incident | incidentId (UUID); trustedContactId (UUID); sharedAt (Timestamp, UTC) | grant(incidentId, trustedContactId); revoke(incidentId, trustedContactId) |
| Journey | Device; Server holds the summary only | One monitored journey | id (UUID); userId (Text); destinationName (Text); destinationLatitude, destinationLongitude (Decimal, degrees); plannedRoute (Text, encoded route; device only); expectedArrivalAt (Timestamp, UTC; device only); startedAt (Timestamp, UTC); endedAt (Timestamp, UTC, optional); status (Enum: active, ended) | start(destination, plannedRoute); end(); updateExpectedArrival(latitude, longitude) |
| JourneyLocation | Device | A location recorded during a journey; deleted 30 days after the journey ends | id (UUID); journeyId (UUID); latitude, longitude (Decimal, degrees); accuracyMeters (Decimal, m); recordedAt (Timestamp, UTC) | record(journeyId, latitude, longitude, accuracyMeters); deleteOlderThan(days) |
| LearnedProfile | Device; Server only as an optional encrypted backup | The user's personal learned context (familiar places, routines, movement patterns) used by the risk-detection logic; not a separate AI model | userId (Text); profileData (Binary, encrypted on the phone); backupCiphertext (Binary; server; encrypted with a key derived on the phone from the user's backup passphrase); keyDerivationSalt (Binary; server; not secret, needed to derive the key again); updatedAt (Timestamp, UTC) | update(observation); createBackup(passphrase); restoreBackup(passphrase); deleteBackup() |
| QueuedOperation | Device | Supporting entity: an operation waiting for internet | id (UUID, also sent to the server as the duplicate-check key); type (Enum: sync_journey, sync_incident, send_alert, share_change, settings_change, contact_change, profile_backup); payload (Text, JSON); priority (Enum: emergency, normal); status (Enum: queued, sending, failed); attemptCount (Integer); nextAttemptAt (Timestamp, UTC); createdAt (Timestamp, UTC) | enqueue(type, payload, priority); markDone(); scheduleRetry(delaySeconds) |
| RiskEvent | Device, Server | A situation that required a safety check, and its outcome | id (UUID); userId (Text); journeyId (UUID, optional); incidentId (UUID, optional; set if it led to an emergency); reason (Enum: risk_threshold, route_deviation, journey_delay); occurredAt (Timestamp, UTC); outcome (Enum: pending, safe, help, no_response); respondedAt (Timestamp, UTC, optional) | respond(outcome); expire() |
| SecurityLog | Server | A security failure detected by the backend (SEC-8); kept 90 days | id (UUID); eventType (Enum: invalid_token, unauthorized_request); userId (Text, optional); endpoint (Text); occurredAt (Timestamp, UTC) | record(eventType, userId, endpoint); deleteExpired(days) |
| SystemDefaults | Server | Supporting entity: system-wide default settings set by an administrator (BR-2) | key (Text, e.g. safety_check_timeout_seconds); value (Text); updatedBy (Text, admin ID); updatedAt (Timestamp, UTC) | set(key, value, adminId) |
| TrustedContact | Device, Server | The link between a safety user and one of their trusted contacts | id (UUID); ownerUserId (Text); contactUserId (Text, set on acceptance); contactName (Text); phoneNumber (Text, E.164); status (Enum: invite_pending, invite_failed, active); sosSharing (Boolean); voiceAuthorized (Boolean); inviteCode (Text, single use); invitedAt (Timestamp, UTC); acceptedAt (Timestamp, UTC, optional) | invite(); resendInvite(); accept(contactUserId, inviteCode); setSosSharing(enabled); setVoiceAuthorized(enabled); remove() |
| User | Device, Server | A registered person, who may be a safety user, a trusted contact or both | id (Text, Firebase UID); name (Text); email (Text); phoneNumber (Text, E.164); accountStatus (Enum: active, suspended); language (Enum: en, ur); safetyCheckTimeoutSeconds (Integer, s); routeDeviationMeters (Integer, m); delayThresholdMinutes (Integer, min); lowBatteryPercent (Integer, %, default 15); fcmToken (Text; server only); platform (Enum: android, ios); appVersion (Text); registeredAt (Timestamp, UTC); lastActiveAt (Timestamp, UTC) | updateProfile(name, phoneNumber); updatePreference(setting, value); updateDevice(fcmToken, platform, appVersion) |
| VoiceSession | Server | Supporting entity: one SOS voice session's outcome, for admin totals; no audio is stored (PRV-2) | id (UUID); incidentId (UUID); startedBy (Text, user ID); startedAt (Timestamp, UTC); endedAt (Timestamp, UTC, optional); outcome (Enum: connected, failed) | start(incidentId, startedBy); end(outcome) |

- **ER diagram**

> <img src="media/image11.png" style="width:6.26806in;height:4.77639in" />

#### **Normalization, Indexes and Constraints**

**Normalization:** the server schema is in third normal form.

- Every non-key attribute depends only on its table's key.

- Repeating data (evidence, shares, alerts) has its own table.

- The many-to-many link between incidents and trusted contacts is resolved by IncidentShare.

- Admin totals, such as alerts sent and failed or voice-session success, are calculated by queries, not stored.

**Indexes:**

- On every foreign key, for example userId, incidentId, journeyId and trustedContactId.

- TrustedContact: unique on (ownerUserId, phoneNumber); unique on inviteCode.

- Incident (userId, startedAt) and Journey (userId, startedAt), for newest-first lists.

- EmergencyAlert (status), for finding pending and failed alerts.

- SecurityLog (occurredAt) and AdminActivityLog (performedAt), for the 90-day cleanup.

- On the phone: QueuedOperation (priority, nextAttemptAt), for processing order, and JourneyLocation (recordedAt), for the 30-day cleanup.

**Constraints:**

- Primary keys use UUIDs generated on the phone, which keeps sync duplicate-free. User.id is the Firebase UID.

- Foreign keys have ON DELETE CASCADE from User, so deleting an account removes all of that user's data.

- NOT NULL on required fields, and unique email per User.

- CHECK constraints:

  - every enum value

  - lowBatteryPercent between 0 and 100, and other thresholds greater than 0

  - Evidence of type location has coordinates, and Evidence of type text_detail has non-empty text

  - TrustedContact.contactUserId differs from ownerUserId

- Phone numbers are validated as E.164.

## 4.5 Human Interface Design

> Safety users and trusted contacts use the same mobile application. One person can be both, for example a safety user who is also someone else’s trusted contact. Every screen uses the same layout: a black header with the screen title, a white content area and, on the main screens, a bottom navigation bar with five tabs (Home, Journey, Contacts, Incidents and Settings). Screens opened from a main screen show a back arrow in the header. Red is used only for emergency actions (SOS, Hold to talk and I need help) and green only for “I’m safe”, so these actions stand out from everything else (UI-2). **\[11\]**

**How Users Complete Tasks and What Feedback They Get**

> **Starting an emergency:** the user presses and holds the SOS button on Home or Active journey for 2 seconds; the hold prevents accidental activation. The Emergency active screen then shows the start time, which contacts can see the user’s location, and the delivery status of each alert (USE-2, FR-27).
>
> **Ending an emergency:** the user selects “I’m safe” and confirms in a dialog. Cancel keeps the emergency active.
>
> **Monitored journey:** the user enters a destination, checks the route on the map, and taps Start monitoring. During the journey, the screen shows whether the user is on route, the arrival time and the distance left. If an anomaly is detected, a safety check dialog appears with a countdown timer and two choices: I’m safe or I need help.
>
> **Status feedback:** status is shown with chips that combine an icon, text and colour:

- Online or Offline

- On route or Off route

- Delivered or Sent

- Active or Pending

- Synced or Not synced

When the phone is offline, a banner says monitoring continues on the phone (FR-49).

> **Confirmations, errors and recovery:** every safety-critical action shows a confirmation or an error (USE-3). When something blocks the user, the screen says what to do next, for example “Open phone settings” when a required permission is off (USE-6).
>
> **Guidance notes:** short grey notes explain behavior where the user might wonder, such as why a contact is still pending or that incident details are typed text only.

**Screen Images**

> Figures 5.1 to 5.30 in Section 5.4 show the 30 screens from the user’s perspective. Each screen’s figure number matches its screen ID: SCR-01 is Fig. 5.1, and so on.

**Screen Objects and Actions**

<table>
<colgroup>
<col style="width: 26%" />
<col style="width: 31%" />
<col style="width: 41%" />
</colgroup>
<thead>
<tr class="header">
<th><blockquote>
<p><strong>Screen Object</strong></p>
</blockquote></th>
<th><blockquote>
<p><strong>Where It Appears</strong></p>
</blockquote></th>
<th><blockquote>
<p><strong>Action and Feedback</strong></p>
</blockquote></th>
</tr>
</thead>
<tbody>
<tr class="odd">
<td><blockquote>
<p>SOS button (red)</p>
</blockquote></td>
<td><blockquote>
<p>Home, Active journey</p>
</blockquote></td>
<td><blockquote>
<p>Press and hold for 2 seconds to start an emergency. The Emergency active screen opens.</p>
</blockquote></td>
</tr>
<tr class="even">
<td><blockquote>
<p>Hold to talk button (red)</p>
</blockquote></td>
<td><blockquote>
<p>Emergency active, SOS voice, Emergency alert received</p>
</blockquote></td>
<td><blockquote>
<p>Hold to talk and release to listen. Each participant’s connection status is shown (FR-33).</p>
</blockquote></td>
</tr>
<tr class="odd">
<td><blockquote>
<p>Safety check dialog</p>
</blockquote></td>
<td><blockquote>
<p>Over Active journey</p>
</blockquote></td>
<td><blockquote>
<p>Shows the reason and a countdown timer. “I’m safe” closes the dialog and monitoring continues. “I need help”, or no answer before the timer ends, starts the emergency.</p>
</blockquote></td>
</tr>
<tr class="even">
<td><blockquote>
<p>Confirmation dialog</p>
</blockquote></td>
<td><blockquote>
<p>End emergency</p>
</blockquote></td>
<td><blockquote>
<p>“Yes, I’m safe” ends the emergency, and Cancel keeps it active.</p>
</blockquote></td>
</tr>
<tr class="odd">
<td><blockquote>
<p>Status chips</p>
</blockquote></td>
<td><blockquote>
<p>Most screens</p>
</blockquote></td>
<td><blockquote>
<p>Show connection, route, alert, contact and sync status as an icon, text and colour.</p>
</blockquote></td>
</tr>
<tr class="even">
<td><blockquote>
<p>Offline banner</p>
</blockquote></td>
<td><blockquote>
<p>Active journey</p>
</blockquote></td>
<td><blockquote>
<p>Appears when there is no internet.</p>
</blockquote></td>
</tr>
<tr class="odd">
<td><blockquote>
<p>Map</p>
</blockquote></td>
<td><blockquote>
<p>Start journey, Active journey, Emergency active, Incident details, Emergency alert received</p>
</blockquote></td>
<td><blockquote>
<p>Shows the planned route, the current position or the emergency location.</p>
</blockquote></td>
</tr>
<tr class="even">
<td><blockquote>
<p>Text fields</p>
</blockquote></td>
<td><blockquote>
<p>Account screens, Profile, Profile backup</p>
</blockquote></td>
<td><blockquote>
<p>Each field has an icon. Password fields have a show/hide control.</p>
</blockquote></td>
</tr>
<tr class="odd">
<td><blockquote>
<p>Primary and secondary buttons</p>
</blockquote></td>
<td><blockquote>
<p>All screens</p>
</blockquote></td>
<td><blockquote>
<p>A black filled button is the main action, and an outlined button is the alternative. Continue stays disabled until onboarding is complete.</p>
</blockquote></td>
</tr>
<tr class="even">
<td><blockquote>
<p>Permission rows</p>
</blockquote></td>
<td><blockquote>
<p>Before you start</p>
</blockquote></td>
<td><blockquote>
<p>Each row has an Allow or Turn off button and a tick when done. A counter shows progress.</p>
</blockquote></td>
</tr>
<tr class="odd">
<td><blockquote>
<p>Lists with rows</p>
</blockquote></td>
<td><blockquote>
<p>Trusted contacts, Add contact, Incidents, Incidents shared with you, Settings</p>
</blockquote></td>
<td><blockquote>
<p>Tapping a row opens its details.</p>
</blockquote></td>
</tr>
<tr class="even">
<td><blockquote>
<p>Switches</p>
</blockquote></td>
<td><blockquote>
<p>Contact details, Safety settings</p>
</blockquote></td>
<td><blockquote>
<p>Turn SOS alerts, SOS voice or power-button SOS on and off.</p>
</blockquote></td>
</tr>
<tr class="odd">
<td><blockquote>
<p>Checkboxes and radio buttons</p>
</blockquote></td>
<td><blockquote>
<p>Share incident; Add contact, Language</p>
</blockquote></td>
<td><blockquote>
<p>Checkboxes pick which contacts can see an incident. Radio buttons choose one contact or one language.</p>
</blockquote></td>
</tr>
<tr class="even">
<td><blockquote>
<p>Mine / Shared with you tabs</p>
</blockquote></td>
<td><blockquote>
<p>Incidents</p>
</blockquote></td>
<td><blockquote>
<p>Switch between the user’s own incidents and those shared with them.</p>
</blockquote></td>
</tr>
<tr class="odd">
<td><blockquote>
<p>Text area</p>
</blockquote></td>
<td><blockquote>
<p>Add details</p>
</blockquote></td>
<td><blockquote>
<p>The user types incident details. An empty entry is not saved.</p>
</blockquote></td>
</tr>
<tr class="even">
<td><blockquote>
<p>Bottom navigation bar</p>
</blockquote></td>
<td><blockquote>
<p>Main screens</p>
</blockquote></td>
<td><blockquote>
<p>Moves between Home, Journey, Contacts, Incidents and Settings.</p>
</blockquote></td>
</tr>
</tbody>
</table>

**Navigation Flow**

> **First use:** Welcome → Sign up → Verify your email → Sign in → Profile → Before you start → Home.
>
> **Returning user:** Welcome → Sign in → Home. A forgotten password goes Sign in → Reset password → Sign in.
>
> **Emergency:** Home → hold SOS → Emergency active. From there:
>
> Hold to talk → SOS voice
>
> Add details → Add details
>
> I’m safe → End emergency → Home
>
> **Journey:** Home or the Journey tab → Start journey → Active journey. From there:
>
> If an anomaly is detected → Safety check. “I’m safe” returns to Active journey. “I need help”, or no answer, → Emergency active.
>
> End journey → Home.
>
> **Trusted contacts:** Contacts tab → Trusted contacts. From there:
>
> Add contact
>
> A contact → Contact details
>
> Invitations → Accept
>
> **Incidents:** Incidents tab → Incidents → Incident details. From there, Edit details → Add details, or Share → Share incident.
>
> **As a trusted contact:**
>
> An emergency push alert opens Emergency alert received.
>
> Incidents tab → Shared with you → the shared incident.
>
> **Settings:** Settings tab → Settings. From there, Profile, Safety settings, Privacy, Profile backup or Language. Sign out returns to Welcome.
>
> **At any time:** if a required permission or setting is turned off, App blocked appears. It leads to the phone’s settings and returns to the app once the item is restored.

| **Screen ID and Name** | **User or Role** | **Purpose** | **Main Objects and Actions** | **Related FR or UC** |
|----------------------------------|--------------------------|------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------|
| SCR-01 Welcome | Any user (signed out) | Entry point to the app | System name; Create account and Sign in buttons | FR-53; UC-01 |
| SCR-02 Sign up | Any user | Create an account | Email and password fields; Create account button; Sign in link | FR-53; UC-01 |
| SCR-03 Verify your email | Any user | Confirm the email address | Message naming the email; “I’ve verified my email” and Resend link buttons | FR-53; UC-01 |
| SCR-04 Sign in | Any user | Sign in to the account | Email and password fields; Sign in button; Forgot password and Create account links | FR-53; UC-01 |
| SCR-05 Reset password | Any user | Reset a forgotten password | Email field; Send reset link button | FR-53; UC-01 |
| SCR-06 Profile | Any user | Enter personal details | Full name, email and phone number fields; Save and continue button | FR-53; UC-01 |
| SCR-07 Before you start | Any user (first sign-in) | Mandatory onboarding | Seven permission and setting rows with Allow or Turn off; progress counter; Continue, enabled when all are done | FR-50; UC-01; BR-16 |
| SCR-08 App blocked | Any user | Restore a required permission or setting | Explanation; the missing item; Open phone settings button | FR-55; UC-14; BR-16 |
| SCR-09 Home | Safety user | Main emergency interface | Connection status chip; SOS button (hold 2 seconds); journey card with Start journey; bottom navigation bar | FR-1, FR-49; UC-02 |
| SCR-10 Start journey | Safety user | Plan and start a monitored journey | Destination search; map with driving route; distance and arrival time; Start monitoring button | FR-13, FR-17; UC-05 |
| SCR-11 Active journey | Safety user | Follow a monitored journey | Offline banner; map with route and position; route status, arrival time and distance left; End journey and SOS buttons | FR-14 to FR-18, FR-43; UC-05, UC-06 |
| SCR-12 Safety check | Safety user | Confirm safety after an anomaly | Reason; countdown timer; I’m safe and I need help buttons | FR-5, FR-6, FR-19; UC-07 |
| SCR-13 Emergency active | Safety user | Manage an active emergency | Start time and connection status; location card with map; alert status per contact; Hold to talk, Add details and I’m safe buttons | FR-1, FR-22 to FR-24, FR-27; UC-02, UC-08, UC-09 |
| SCR-14 SOS voice | Safety user | Talk to trusted contacts | Connection status; participants with status; Hold to talk button | FR-28, FR-29, FR-31 to FR-33; UC-10 |
| SCR-15 End emergency | Safety user | Confirm ending the emergency | Confirmation dialog; Cancel and “Yes, I’m safe” buttons | FR-1; UC-02 |
| SCR-16 Trusted contacts | Safety user | View and manage trusted contacts | Contact list with status and settings; Resend for pending invites; Invitations link; Add contact button | FR-26, FR-52; UC-13 |
| SCR-17 Add contact | Safety user | Invite a trusted contact | Phone contact search; contact list with selection; Send SMS invite button | FR-52; UC-13 |
| SCR-18 Contact details | Safety user | Set what a contact receives | SOS alerts and SOS voice switches; Remove contact button | FR-30, FR-52, FR-57; UC-13 |
| SCR-19 Invitations | Trusted contact | Accept an invite | Inviter’s name; what accepting allows; Accept button | FR-52; UC-13 |
| SCR-20 Emergency alert received | Trusted contact | Respond to an emergency alert | Map, latest location and time; SOS voice status; Hold to talk button | FR-22, FR-24, FR-31; UC-08, UC-09, UC-10 |
| SCR-21 Incidents shared with you | Trusted contact | View incidents shared with them | Shared with you tab; list of shared incidents | FR-40; UC-11 |
| SCR-22 Incidents | Safety user | View own incidents | Mine tab; incident list with sync status | FR-37, FR-39, FR-41; UC-11, UC-12 |
| SCR-23 Incident details | Safety user | View one incident | Date and time; map; typed details; shared-with list; Edit details and Share buttons | FR-36, FR-38, FR-40, FR-41; UC-11 |
| SCR-24 Add details | Safety user | Describe what happened | Text area; Save button | FR-38; UC-11 |
| SCR-25 Share incident | Safety user | Choose who can see an incident | Contact checkboxes; Share button | FR-40; UC-11 |
| SCR-26 Settings | Any user | Reach settings | Profile row; Safety settings, Privacy, Profile backup and Language rows; Sign out | FR-51, FR-53, FR-57; UC-14 |
| SCR-27 Safety settings | Safety user | Set safety preferences | Safety check time, route deviation, delay and low-battery values; power-button SOS switch | FR-2, FR-46, FR-51 |
| SCR-28 Privacy | Safety user | Review incident sharing | Shared incidents with who can see each; Stop sharing buttons | FR-40, FR-54; UC-14 |
| SCR-29 Profile backup | Safety user | Back up or restore the learned profile | Passphrase fields; last backup; Back up now and Restore from backup buttons | FR-58; UC-01, UC-14 |
| SCR-30 Language | Any user | Choose the app language | English and Urdu options; Save button | UI-6 |

## 4.6 Security, Error Handling and Logging Design

#### **Authentication and Authorization**

- Users and administrators sign in through Firebase Authentication with email and password. The backend never handles passwords.

- Every protected request to the backend carries a Firebase ID token, which the backend verifies before doing anything (SEC-1, SEC-4).

- **Ownership:** every query is limited to the signed-in user's own records. The one exception is incidents explicitly shared with that user through IncidentShare (SEC-2, SEC-3, BR-11).

- **Admin role:** admin routes also check the admin role in the token's custom claims (CON-5).

#### **Input Validation**

- **In the app:** inputs are checked as the FRs require, for example destination, incident text and contact phone numbers (E.164).

- **On the backend:** every request is checked against a defined schema, and anything malformed is rejected.

- **Database queries:** always use parameters, never text joined into a query, which prevents SQL injection.

- **Admin dashboard:** shows data through React, which escapes displayed text by default.

#### **Sensitive-Data Handling**

- **On the phone:** data is encrypted with SQLCipher, and the database key is kept in the phone's secure key storage (Android Keystore or iOS Keychain).

- **In transit:**

  - HTTPS (TLS) for the API

  - secure WebSockets for signaling

  - DTLS-SRTP for voice

- **On the server:**

  - PostgreSQL is reachable only by the backend, inside the VM's internal network.

  - Secrets (database password, Firebase service key, TURN secret) are kept in server environment variables, never in the code repository.

- **Personal data:**

  - Voice is never recorded (PRV-2).

  - Administrators see only masked phone numbers and no location, journey, incident, contact or voice data (PRV-1, CON-15).

  - The learned-profile backup is encrypted with the user's passphrase, which the server never receives (PRV-4).

#### **Error Propagation and User-Facing Messages**

- **In the app:** errors from the data and platform layers are turned into clear results for each module.

  - A network failure becomes a queued operation (FR-44).

  - A non-essential failure never ends an emergency (REL-6, BR-14).

  - Safety-critical failures show a recovery instruction (USE-6).

- **On the backend:** errors return a standard HTTP status with a short error code and message. Error codes are documented with each endpoint (MNT-3). Internal details and stack traces are never sent to clients.

- **Messages:** user-facing messages are written in plain language, in the user's chosen language (English or Urdu). They say what happened and what to do next. Sign-in errors never reveal whether the email or the password was wrong (FR-53).

#### **Audit Trails, Logging and Monitoring**

- **Audit trails:**

  - AdminActivityLog records every admin action.

  - SecurityLog records security failures the backend detects.

  - EmergencyAlert records the status of every alert attempt (FR-27).

- **Logging levels:**

  - ERROR: failures that need attention.

  - WARN: recoverable problems, such as retries and rejected requests.

  - INFO: normal events, such as server start and completed sync.

- **Log content:** no log contains locations, incident text, passwords, tokens or passphrases (SEC-8).

- **Log protection and retention:** logs are kept only on the server, and only administrators can view security and admin logs, through the dashboard. Logs are deleted automatically after 90 days unless a documented retention exception exists.

- **Monitoring:** the API, signaling, TURN server and database are health-checked every 5 minutes (AVL-1). Their status, alert delivery totals and sync failures are shown on the admin dashboard.

| **Design ID** | **Threat Failure or Event** | **Control or Handling Strategy** | **Log or Alert** | **Related Requirement** |
|---------------|--------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------|----------------------------|
| SED-1 | Request without a valid sign-in token | Backend verifies the Firebase ID token on every protected request and rejects missing or invalid tokens | SecurityLog entry (WARN) | SEC-1, SEC-4, SEC-7 |
| SED-2 | User tries to read or change another user's data | Every query is limited to the signed-in user, or to incidents shared through IncidentShare; anything else is rejected | SecurityLog entry (WARN) | SEC-2, SEC-3, SEC-7, BR-11 |
| SED-3 | Non-admin calls an admin route | Admin role checked from custom claims on every admin route | SecurityLog entry (WARN) | SEC-7, CON-5 |
| SED-4 | Wrong email or password | Firebase Authentication rejects it; the app shows a message that doesn't reveal which field was wrong | Not logged by the backend, because password checks happen inside Firebase Authentication | FR-53 |
| SED-5 | Data intercepted on the network | HTTPS for the API, secure WebSockets for signaling, DTLS-SRTP for voice; no plain-HTTP access | — | SEC-4 |
| SED-6 | Phone lost or stolen | Local database encrypted with SQLCipher; key held in the phone's secure key storage | — | CON-2, FR-37 |
| SED-7 | Server database exposed | PostgreSQL only on the VM's internal network; credentials in environment variables | — | SEC-7 |
| SED-8 | Malformed or malicious input | Schema validation on every request; parameterized queries; React escaping on the dashboard | Rejected request logged without its contents (WARN) | SEC-7 |
| SED-9 | Administrator sees personal data | Admin API returns only permitted fields; phone numbers masked; no endpoints for locations, incidents, contacts or voice | AdminActivityLog entry for every admin action | PRV-1, CON-15 |
| SED-10 | TURN server used by outsiders as an open relay | coturn accepts only credentials the backend issues to signed-in users | — | SEC-4 |
| SED-11 | Learned-profile backup read on the server | Encrypted on the phone with a key derived from the user's passphrase; the server never receives either | — | PRV-4, BR-19 |
| SED-12 | Network fails during an emergency | SMS fallback, queueing and retry; the emergency continues | Alert status recorded per contact; failed push logged (WARN) | REL-4, BR-5, FR-25 |
| SED-13 | Operation resent after reconnecting | Phone-generated IDs as primary keys, so resends are ignored | INFO | REL-5, BR-13 |
| SED-14 | Non-essential function fails during an emergency | Failure kept separate; the emergency state and its data are kept | — | REL-6, BR-14 |
| SED-15 | Unexpected server error | Standard error response with a documented code; no internal details sent | ERROR | MNT-3, USE-6 |
| SED-16 | Required permission turned off | App blocked until it is restored, after any active emergency or journey ends; recovery instruction shown | — | FR-55, SEC-5, USE-6 |
| SED-17 | Backend service or TURN server goes down | Health check every 5 minutes; status shown on the admin dashboard; on-device functions and SMS keep working | ERROR; shown on the dashboard | AVL-1, AVL-2 |
| SED-18 | Sensitive data leaks into logs | Logs exclude locations, incident text, passwords, tokens and passphrases; admin-only access; deleted after 90 days | — | SEC-8 |

## 4.7 Risk Analysis and Sprint Plan

Identify technical, data, schedule, integration, privacy, security and usability risks. Define probability, impact, owner, mitigation and contingency. Map prioritized work to sprints or milestones and show dependencies.

| **Risk ID** | **Risk** | **Probability** | **Impact** | **Mitigation or Contingency** | **Owner** |
|--------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------|
| R01 | R01 | R01 | R01 | R01 | R01 |
| GPS inaccuracies or weak location signals may cause incorrect route-deviation detection. | GPS inaccuracies or weak location signals may cause incorrect route-deviation detection. | GPS inaccuracies or weak location signals may cause incorrect route-deviation detection. | GPS inaccuracies or weak location signals may cause incorrect route-deviation detection. | GPS inaccuracies or weak location signals may cause incorrect route-deviation detection. | GPS inaccuracies or weak location signals may cause incorrect route-deviation detection. |
| Medium | Medium | Medium | Medium | Medium | Medium |
| High | High | High | High | High | High |
| Test in different locations, apply a configurable deviation threshold, and account for GPS inaccuracies before raising alerts. | Test in different locations, apply a configurable deviation threshold, and account for GPS inaccuracies before raising alerts. | Test in different locations, apply a configurable deviation threshold, and account for GPS inaccuracies before raising alerts. | Test in different locations, apply a configurable deviation threshold, and account for GPS inaccuracies before raising alerts. | Test in different locations, apply a configurable deviation threshold, and account for GPS inaccuracies before raising alerts. | Test in different locations, apply a configurable deviation threshold, and account for GPS inaccuracies before raising alerts. |
| Backend Developer | Backend Developer | Backend Developer | Backend Developer | Backend Developer | Backend Developer |

| **Sprint or Milestone** | **Objectives** | **Requirements or Modules** | **Deliverables** | **Dependencies** | **Status** |
|-------------------------------------|-------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------|----------------------|
| Sprint 1: July 2026 | Establish the project foundation and define the implementation approach. | Requirements review, architecture, database design, development environment and repository setup. | Scope-aligned technical design, database schema, configured development environment. | Scope document submitted in June 2026. | Completed / verify |
| Sprint 2: August 2026 | Develop the initial backend and database functionality. | FastAPI setup, PostgreSQL integration, user model, authentication foundation and trusted contacts. | Initial backend APIs, database tables, authentication and contact-management endpoints. | Sprint 1 architecture and environment. | Completed / verify |
| Sprint 3: September to October 2026 | Implement the core journey-monitoring functionality. | GPS location ingestion, journey creation and termination, planned routes, route-deviation detection and risk evaluation. | Working journey-monitoring APIs, route-deviation results, stored location history and risk assessments. | Backend foundation and database schema. | In progress / verify |
| Sprint 4: November to December 2026 | Integrate the mobile application with backend services and emergency-alert functionality. | Flutter UI, map display, GPS integration, journey controls, trusted contacts and emergency notifications. | Integrated mobile and backend prototype with journey tracking and alert workflows. | Core APIs, mapping integration and notification configuration. | Planned / verify |
| Sprint 5: January 2027 | Validate functionality, security, usability and integration. | Unit, integration, system and usability testing; access control; error handling; deployment preparation. | Test cases and results, defect fixes, security checks and deployment-ready release candidate. | Integrated application and implemented core modules. | Planned |
| Sprint 6: 1 to 15 February 2027 | Finalize development and prepare the project for demonstration. | Final bug fixes, performance checks, deployment, documentation and demonstration preparation. | Completed development release, deployed prototype, final technical documentation and demonstration build. | Testing results, resolved critical defects and stable deployment. | Planned |

**Chapter Summary**

This chapter adopted object-oriented design and a Scrum-based incremental process model. It presented a client-server, offline-first and modular architecture in which critical safety functions run on the phone, and recorded the main design decisions as architecture decision records. It modeled the system’s structure and behavior through use case, activity, sequence, state, class, component and data flow diagrams, together with an event–response table. It described the data design across the encrypted on-device database and the PostgreSQL server database, with a data dictionary, ER relationships, normalization, indexes and constraints. It also presented the human interface design, the security, error-handling and logging controls, and the risk analysis and sprint plan. The next chapter describes how this design is implemented and deployed.

# Chapter 5: Implementation and Deployment

This chapter documents how the approved design was implemented and deployed. Do not reproduce source code; present only the algorithms, integrations, interfaces and operational configuration needed to understand and evaluate the system.

## 5.1 Algorithms

Pending

## 5.2 External APIs/SDKs

The versions below are the latest stable releases as of 20 October 2026, checked on pub.dev, npm and the official documentation. Exact versions are pinned when development starts.

| **Name and Version** | **Description** | **Purpose of Usage** | **Endpoint Function or Class Used** |
|------------------------------------------------------------------------------------|--------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Firebase Authentication for Flutter: firebase_auth 7.0.0, with firebase_core 5.0.0 | Google's managed sign-in service | Email and password sign-up and sign-in, email verification, password reset, and ID tokens for backend requests (FR-53) | FirebaseAuth.instance: createUserWithEmailAndPassword(), signInWithEmailAndPassword(), sendPasswordResetEmail(); User.sendEmailVerification(), User.getIdToken() |
| Firebase JavaScript SDK 13.0.0 (admin dashboard) | Firebase client SDK for web apps | Administrator sign-in, and reading the admin role from the token | getAuth(), signInWithEmailAndPassword(auth, email, password), User.getIdTokenResult() |
| Firebase Cloud Messaging for Flutter: firebase_messaging 17.0.0 | Push messaging client | Registers the phone's push token, and receives emergency push alerts on trusted contacts' phones (FR-22) | FirebaseMessaging.instance.getToken(), onTokenRefresh, FirebaseMessaging.onMessage, FirebaseMessaging.onBackgroundMessage() |
| Firebase Admin SDK for Node.js: firebase-admin 14.5.0 | Server-side Firebase SDK; requires Node.js 22 or later, which Node.js 24 meets | Verifies ID tokens on every protected request, assigns and checks the admin role, and sends push alerts | getAuth().verifyIdToken(), getAuth().setCustomUserClaims(), getMessaging().send(), which uses the FCM HTTP v1 endpoint POST https://fcm.googleapis.com/v1/projects/{project_id}/messages:send |
| Mapbox Maps SDK for Flutter: mapbox_maps_flutter 3.33.0 | Official Mapbox map SDK for Flutter | Shows the map, the planned route and the user's position during a journey | MapWidget, MapboxOptions.setAccessToken() |
| Mapbox Directions API v5 | Mapbox routing web API | Gets the driving route at journey start, which is then stored on the phone (FR-13, FR-17) | GET https://api.mapbox.com/directions/v5/mapbox/driving/{coordinates} |
| flutter_webrtc 1.6.2+hotfix.4 | WebRTC implementation for Flutter | SOS voice: audio capture, peer connection through the TURN server, and push-to-talk (FR-29, FR-32) | createPeerConnection() with the TURN server in iceServers; navigator.mediaDevices.getUserMedia({'audio': true}); MediaStreamTrack.enabled to switch the microphone on and off for push-to-talk |
| Socket.IO server 4.8.4 (npm: socket.io) | Real-time event library for Node.js | Voice session signaling on the backend (FR-28) | new Server(httpServer), io.on('connection'), socket.join(room), io.to(room).emit() |
| socket_io_client 3.1.6 (Dart) | Socket.IO client for Dart, compatible with Socket.IO server 4.7 and later | Voice session signaling from the app | io(uri, OptionBuilder()...), socket.emit(), socket.on() |
| drift 2.35.2, with sqlite3 3.7.1 using its SQLCipher build | Persistence library for Flutter, built on SQLite | Encrypted local database on the phone (CON-2, FR-37) | @DriftDatabase class; NativeDatabase(file, setup: ...) running PRAGMA key; pubspec.yaml hook option sqlite3: source: sqlcipher |
| Google Maps URLs (api=1) | Link format; needs no API key | Map link in SMS alerts (CI-5) | https://www.google.com/maps/search/?api=1&query=LAT%2CLNG |

Notes:

- **SQLCipher** is enabled through the sqlite3 package's built-in source option, shown in the drift row. The older sqlcipher_flutter_libs package is obsolete. The stack item "drift with SQLCipher" is unchanged.

- **Platform features** such as location, sending SMS, battery status and the foreground service use the phone's own APIs. If the team picks a Flutter plugin for any of these during development, it is added to this table then.

Sources: [firebase_auth](https://pub.dev/packages/firebase_auth), [firebase_messaging](https://pub.dev/packages/firebase_messaging), [firebase_core](https://pub.dev/packages/firebase_core), [mapbox_maps_flutter](https://pub.dev/packages/mapbox_maps_flutter), [flutter_webrtc](https://pub.dev/packages/flutter_webrtc), [socket_io_client](https://pub.dev/packages/socket_io_client), [drift](https://pub.dev/packages/drift), [sqlite3](https://pub.dev/packages/sqlite3), [drift: Encryption](https://drift.simonbinder.eu/platforms/encryption/), [Mapbox Directions API](https://docs.mapbox.com/api/navigation/directions/), [Google Maps URLs](https://developers.google.com/maps/documentation/urls/get-started), npm registry for firebase-admin, socket.io and firebase.

## 5.3 REST API Specification

Records the phone creates are sent with **PUT** and the phone's own ID, so a resent request overwrites the same record instead of creating a duplicate (BR-13).

**Conventions for All Endpoints**

- **Base path:** /api/v1, over HTTPS only.

- **Format:** JSON with camelCase fields; timestamps in ISO 8601 UTC; coordinates in decimal degrees; phone numbers in E.164.

- **Authentication:**

  - **User token:** a Firebase ID token in the Authorization: Bearer \<token\> header.

  - **Admin token:** a user token that also carries the admin claim.

  - Contacts use their own user token; the backend then checks they are an active trusted contact of the record's owner.

- **Error body:** { "error": { "code": "...", "message": "..." } }, with these standard codes:

| **Code** | **HTTP Status** | **Meaning** |
|-------------------|-----------------|----------------------------------------------------------------------------------------------------------|
| VALIDATION_FAILED | 400 | The request doesn't match the schema, or breaks a rule (for example, a phone number not in E.164 format) |
| UNAUTHENTICATED | 401 | The token is missing, invalid or expired (logged, SEC-8) |
| FORBIDDEN | 403 | The record isn't the user's own or shared with them, or the admin claim is missing (logged, SEC-8) |
| NOT_FOUND | 404 | No such record |
| CONFLICT | 409 | A duplicate, or an invite that has already been used |
| INTERNAL_ERROR | 500 | An unexpected server error; no internal details are returned |

| **API ID** | **Method** | **Endpoint** | **Purpose** | **Authentication** | **Request** | **Success Response** | | **Errors** |
|------------|------------|---------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|--------------------------|------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------|------------------------------------------------|------------|
| API-01 | GET | /health | Automated health check (AVL-1). Component: backend. | None | — | 200 {status: "ok"} | 500 | |
| API-02 | GET | /me | Get own profile, preferences (defaults applied) and consent, for example after signing in on a new phone. Component: user service; FR-51, FR-53, FR-57. | User token | — | 200 profile, preferences and consent | 401 | |
| API-03 | PUT | /me | Create or update own profile and current device. Component: user service; FR-53. | User token | name, phoneNumber, language (en or ur), fcmToken, platform, appVersion | 200 profile | 400, 401 | |
| API-04 | PUT | /me/preferences | Update safety preferences. Component: user service; FR-46, FR-51. | User token | safetyCheckTimeoutSeconds, routeDeviationMeters, delayThresholdMinutes, lowBatteryPercent | 200 preferences | 400, 401 | |
| API-05 | PUT | /me/consent | Record onboarding confirmation and the backup choice. Component: user service; FR-50, FR-57. | User token | onboardingConfirmedAt, profileBackupEnabled | 200 consent | 400, 401 | |
| API-06 | GET | /contacts | List own trusted contacts. Component: contacts service; FR-52. | User token | — | 200 list (id, contactName, phoneNumber, status, sosSharing, voiceAuthorized) | 401 | |
| API-07 | PUT | /contacts/{id} | Add or edit a trusted contact. On add, returns the invite code that the app sends by SMS. Component: contacts service; FR-30, FR-52. | User token | contactName, phoneNumber, sosSharing, voiceAuthorized | 200 contact, including inviteCode when new | 400 (own number), 401, 409 (already added) | |
| API-08 | DELETE | /contacts/{id} | Remove a trusted contact. Component: contacts service; FR-52. | User token | — | 204 | 401, 403, 404 | |
| API-09 | POST | /invites/accept | Contact accepts an invite. Component: contacts service; FR-52, BR-18. | User token (the contact) | inviteCode | 200 link now active | 400 (own invite), 401, 404, 409 (already used) | |
| API-10 | PUT | /journeys/{id} | Sync a journey summary. Component: sync service; FR-14, FR-21. | User token | destinationName, destinationLatitude, destinationLongitude, startedAt, endedAt, status | 200 journey | 400, 401, 403 | |
| API-11 | PUT | /risk-events/{id} | Sync a risk event and its safety-check outcome. Component: sync service; FR-5, FR-19, FR-21. | User token | journeyId, incidentId, reason, occurredAt, outcome, respondedAt | 200 risk event | 400, 401, 403 | |
| API-12 | PUT | /incidents/{id} | Sync an incident. When endedAt is first received, the backend sends a push notification to the contacts selected for SOS sharing that the user is safe. Component: incident service; FR-1, FR-36, FR-39. | User token | trigger, startedAt, endedAt (null while the emergency is active) | 200 incident | 400, 401, 403 | |
| API-13 | PUT | /incidents/{id}/evidence/{evidenceId} | Sync one piece of evidence: a location or a text detail. Component: incident service; FR-36, FR-38, FR-39. | User token | type; latitude, longitude, accuracyMeters, locationAvailable (for a location) or text (for a detail); recordedAt | 200 evidence | 400 (empty text), 401, 403, 404 | |
| API-14 | GET | /incidents | List own incidents with their evidence and shares, used for restore on a new phone and for the privacy overview. Component: incident service; FR-41, FR-54. | User token | — | 200 list | 401 | |
| API-15 | PUT | /incidents/{id}/shares/{contactId} | Share an incident with a trusted contact. Component: incident service; FR-40. | User token | — | 200 share | 400 (not an active contact), 401, 403, 404 | |
| API-16 | DELETE | /incidents/{id}/shares/{contactId} | Stop sharing an incident. Component: incident service; FR-40, FR-54. | User token | — | 204 | 401, 403, 404 | |
| API-17 | GET | /shared-incidents | List incidents shared with me, with their location and details. Component: incident service; FR-40. | User token (the contact) | — | 200 list | 401 | |
| API-18 | POST | /incidents/{id}/alerts | Send push alerts to all active contacts selected for SOS sharing. Resending the same alertId doesn't send again. Component: alert service; FR-22, FR-26, BR-6. | User token | alertId, latitude, longitude, accuracyMeters | 200 list per contact (trustedContactId, emergencyAlertId, status) | 400 (code NO_SELECTED_CONTACTS), 401, 403, 404 | |
| API-19 | PUT | /emergency-alerts/{id} | Sync the status of an SMS alert sent from the phone. Component: alert service; FR-23, FR-27. | User token | incidentId, trustedContactId, channel (sms), status, attemptCount, lastAttemptAt, failureReason | 200 alert | 400, 401, 403 | |
| API-20 | GET | /incidents/{id}/alerts | Get the delivery status of every alert for an incident. Component: alert service; FR-27. | User token | — | 200 list | 401, 403, 404 | |
| API-21 | GET | /emergencies | For a trusted contact: active emergencies of people who selected them for SOS sharing, with the latest location only (no text details). Component: alert service; FR-24, BR-7. | User token (the contact) | — | 200 list (userName, incidentId, startedAt, latestLocation) | 401 | |
| API-22 | GET | /voice/turn-credentials | Get short-lived TURN credentials for a voice session. Component: signaling service; FR-29, SED-10. | User token | — | 200 {urls, username, credential, expiresAt} | 401 | |
| API-23 | PUT | /voice-sessions/{id} | Record a voice session's start and outcome; no audio is ever sent. Component: signaling service; FR-28, FR-33, PRV-2. | User token | incidentId, startedAt, endedAt, outcome | 200 session | 400, 401, 403 | |
| API-24 | PUT | /me/profile-backup | Upload the encrypted learned-profile backup. Component: user service; FR-58, BR-19. | User token | backupCiphertext (base64), keyDerivationSalt (base64) | 200 {updatedAt} | 400, 401, 403 (backup turned off) | |
| API-25 | GET | /me/profile-backup | Download the encrypted backup to restore on a new phone. Component: user service; FR-58. | User token | — | 200 {backupCiphertext, keyDerivationSalt} | 401, 404 (no backup) | |
| API-26 | DELETE | /me/profile-backup | Delete the server copy when backup is turned off. Component: user service; FR-58. | User token | — | 204 | 401 | |
| API-27 | GET | /admin/users | List users with permitted fields only, phone numbers masked. Component: admin service; PRV-1. | Admin token | search, page (query) | 200 list (name, email, maskedPhone, registeredAt, accountStatus, lastActiveAt, platform, appVersion) | 401, 403 | |
| API-28 | PATCH | /admin/users/{id} | Suspend or reactivate an account. Component: admin service. | Admin token | accountStatus (active or suspended) | 200 user | 400, 401, 403, 404 | |
| API-29 | DELETE | /admin/users/{id} | Delete an account and all of its data, including the Firebase account. Component: admin service. | Admin token | — | 204 | 401, 403, 404 | |
| API-30 | GET | /admin/health | Status of the API, database, signaling and TURN server. Component: admin service; AVL-1. | Admin token | — | 200 status per component | 401, 403 | |
| API-31 | GET | /admin/stats | Totals only: alerts sent, successful, failed and retried; voice session outcomes; failed sync requests. Component: admin service. | Admin token | from, to (query) | 200 totals | 401, 403 | |
| API-32 | GET | /admin/security-logs | Security log entries from the last 90 days. Component: admin service; SEC-8. | Admin token | from, to, page (query) | 200 list | 401, 403 | |
| API-33 | GET | /admin/activity-log | Admin activity log from the last 90 days. Component: admin service. | Admin token | from, to, page (query) | 200 list | 401, 403 | |
| API-34 | GET | /admin/defaults | Get the system default settings. Component: admin service; BR-2. | Admin token | — | 200 defaults | 401, 403 | |
| API-35 | PUT | /admin/defaults | Change the system default settings. Component: admin service; BR-2. | Admin token | safetyCheckTimeoutSeconds, routeDeviationMeters, delayThresholdMinutes, lowBatteryPercent | 200 defaults | 400, 401, 403 | |

**Voice Signaling (Not REST)**

SOS voice sessions are set up with Socket.IO events over secure WebSockets. The app connects with its user token, and uses the events join (incidentId), offer, answer, ice-candidate and leave. These are standard WebRTC signaling steps.

## 5.4 Implemented User Interface

The mobile application is used by both safety users and trusted contacts, and has 30 screens in nine groups. Figures 5.19 to 5.21 show what a trusted contact sees; all the other screens belong to the safety user. Every screen follows the same design: a white background with a black header and bottom navigation bar (Home, Journey, Contacts, Incidents and Settings). Red is reserved for SOS, push-to-talk and “I need help”, and green for “I’m safe” (UI-1, UI-2). The screens show example data for a fictional user, Ayesha Khan. They are the Figma designs of the interface (UI-9), and will be replaced with screenshots of the built application once development is complete. \[11\]

**Account**

**Welcome (Fig. 5.1):** This is the first screen a signed-out user sees, whether they are a safety user or a trusted contact. It shows the system name and two buttons: Create account and Sign in. *Related: FR-53, UC-01.*

**Sign up (Fig. 5.2):** The user enters an email and a password and taps Create account. The account is created through Firebase Authentication, and a verification link is sent to the email. A link at the bottom opens Sign in for existing users. *Related: FR-53, UC-01.*

**Verify your email (Fig. 5.3):** This screen tells the user that a verification link was sent to their email. After confirming the email through the link, the user taps “I’ve verified my email” to continue. “Resend link” sends the link again. *Related: FR-53, UC-01.*

**Sign in (Fig. 5.4):** The user signs in with email and password. “Forgot password?” opens Reset password, and “Create account” opens Sign up. A failed sign-in shows a message that does not reveal whether the email or the password was wrong. *Related: FR-53, UC-01.*

**Reset password (Fig. 5.5):** The user enters their account email and taps Send reset link. Firebase Authentication sends an email for setting a new password. *Related: FR-53, UC-01.*

**Profile (Fig. 5.6):** The user enters their full name and phone number in international format; the email is filled in from the account. Save and continue stores the profile. The phone number is used for SMS alerts and invites. *Related: FR-53, UC-01.*

**Onboarding**

**Before you start (Fig. 5.7):** This is the mandatory onboarding shown after the first sign-in. It lists seven items, each with its reason and an Allow or Turn off button:

- Location: “Allow all the time”

- Contacts

- SMS

- Notifications

- Microphone

- Battery optimization turned off

- “Pause app activity if unused” turned off

A counter shows progress. Continue stays disabled until all seven are done. *Related: FR-50, UC-01, BR-16.*

**App blocked (Fig. 5.8):** This screen appears when a required permission or setting is later turned off, location in this example. It explains why the app is blocked, and “Open phone settings” takes the user to the setting. An active emergency or journey continues, and the block applies once it ends. *Related: FR-55, UC-14, BR-16.*

**Home**

**Home (Fig. 5.9):** This is the safety user’s main screen. A status chip shows whether the phone is online. The large red SOS button starts an emergency when pressed and held for 2 seconds, which prevents accidental activation. The journey card shows whether a journey is active and has a Start journey button. The bottom navigation bar leads to the other sections. *Related: FR-1, FR-49, UC-02.*

**Journey**

**Start journey (Fig. 5.10):** The user searches for a destination. The map then shows the driving route from Mapbox, with its distance and expected arrival time. A note explains that the route is saved on the phone, so monitoring works without internet. Start monitoring begins the journey. If the route can’t be obtained, the journey doesn’t start. *Related: FR-13, FR-17, UC-05.*

**Active journey (Fig. 5.11):** The map shows the planned route and the user’s current position. Below it are the destination, an On route or Off route status, the arrival time and the distance left. When the phone is offline, a banner says monitoring continues on the phone. End journey stops monitoring, and the small SOS button works in the same way as on Home. *Related: FR-14 to FR-18, FR-43, UC-05, UC-06.*

**Safety check (Fig. 5.12):** This dialog appears over the active journey when an anomaly is detected, a route deviation in this example. A countdown timer shows the time left to answer.

- “I’m safe” (green) records the response, and monitoring continues.

- “I need help” (red) starts the emergency.

- If the user doesn’t answer before the timer ends, help is sent automatically.

*Related: FR-5, FR-6, FR-19, UC-07.*

**Emergency**

**Emergency active (Fig. 5.13):** This screen appears after an SOS or a help request, with a red dot in the header. It shows:

- when the emergency started, and the connection status

- a location card with a map, naming the contacts who can see the location

- an alerts card with each contact’s channel and delivery status, such as a push alert delivered or an SMS sent

Hold to talk opens SOS voice, Add details opens the incident text, and “I’m safe” ends the emergency. *Related: FR-1, FR-22 to FR-24, FR-27, UC-02, UC-08, UC-09.*

**SOS voice (Fig. 5.14):** This is the push-to-talk voice screen. It shows the connection status and each contact’s state, such as joined or couldn’t be reached. The user holds the large red button to talk and releases it to listen. SOS voice is not recorded. *Related: FR-28, FR-29, FR-31 to FR-33, UC-10, PRV-2.*

**End emergency (Fig. 5.15):** This confirmation dialog appears after the user selects “I’m safe”. “Yes, I’m safe” ends the emergency, records the end time, and tells the selected contacts that the user is safe. Cancel keeps the emergency active. *Related: FR-1, UC-02.*

**Trusted Contacts**

**Trusted contacts (Fig. 5.16):** This lists the user’s trusted contacts with their status (Active or Pending) and whether SOS alerts and SOS voice are on for each. A pending invite can be resent. A link opens the invitations the user has received, and Add contact adds someone new. Only active contacts receive alerts. *Related: FR-26, FR-52, UC-13, BR-18.*

**Add contact (Fig. 5.17):** The user searches their phone contacts, selects one and taps Send SMS invite. A note explains that the contact becomes active only after they install the app, sign in and accept. *Related: FR-52, UC-13, BR-17, BR-18.*

**Contact details (Fig. 5.18):** This shows a contact’s name, phone number and status, with two switches:

- **SOS alerts:** the contact receives alerts and the user’s location in an emergency.

- **SOS voice:** the contact joins SOS voice automatically.

Remove contact deletes the contact. *Related: FR-30, FR-52, FR-57, UC-13.*

**As a Trusted Contact**

**Invitations (Fig. 5.19):** A trusted contact sees an invite from a safety user, with what accepting means: they may receive SOS alerts and location, may join SOS voice, and will see only incidents shared with them. Accept makes them an active contact. *Related: FR-52, UC-13, BR-18.*

**Emergency alert received (Fig. 5.20):** This is what a trusted contact sees when an alert arrives. The header names the person who needs help. The map, coordinates and time show their latest location. The SOS voice card shows that the contact joined automatically, and Hold to talk lets them speak. *Related: FR-22, FR-24, FR-31, UC-08, UC-09, UC-10.*

**Incidents shared with you (Fig. 5.21):** The “Shared with you” tab of Incidents lists incidents other users have shared, with the person’s name and date. A note explains that they appear only because those users chose to share them. *Related: FR-40, UC-11.*

**Incidents**

**Incidents (Fig. 5.22):** The “Mine” tab lists the user’s incidents, with the date, time span and sync status (Synced or Not synced). Incidents are stored on the phone, so they open without internet. *Related: FR-37, FR-39, FR-41, UC-11, UC-12.*

**Incident details (Fig. 5.23):** This shows one incident:

- its date, time span and status

- a map of the emergency location

- the user’s typed details

- the contacts it is shared with

Edit details and Share open the next two screens. *Related: FR-36, FR-38, FR-40, FR-41, UC-11.*

**Add details (Fig. 5.24):** The user types what happened and taps Save. Details are typed text only; they are saved on the phone and synced when the phone is online. An empty entry is not saved. *Related: FR-38, UC-11.*

**Share incident (Fig. 5.25):** The user ticks which active contacts can see the incident and taps Share. A note explains that sharing can be stopped at any time from Privacy. *Related: FR-40, UC-11.*

**Settings**

**Settings (Fig. 5.26):** This shows the user’s profile and links to Safety settings, Privacy, Profile backup and Language, plus Sign out. *Related: FR-51, FR-53, FR-57, UC-14.*

**Safety settings (Fig. 5.27):** The user sets:

- the time allowed to answer a safety check

- the distance off route before a safety check

- the delay before a safety check

- the low-battery level, 15% by default

A switch turns power-button SOS on or off. The other values on the screen are examples. *Related: FR-2, FR-46, FR-51.*

**Privacy (Fig. 5.28):** This lists every incident the user has shared and who can see it. Stop sharing removes a contact’s access to that incident. *Related: FR-40, FR-54, UC-14.*

**Profile backup (Fig. 5.29):** The user sets and confirms a backup passphrase, then taps Back up now to upload the encrypted learned profile. Restore from backup brings it back on a new phone. A warning explains that a forgotten passphrase means the backup can’t be restored. The screen shows when the last backup was made. *Related: FR-58, UC-01, UC-14, BR-19.*

**Language (Fig. 5.30):** The user chooses English or Urdu and taps Save. *Related: UI-6.*

## 5.5 Deployment

The backend services run in Docker containers on a single Linux virtual machine. The mobile application is installed on the team’s test phones, and the admin dashboard is served from the same virtual machine. No credentials or secret values appear in this document.

**Environments**

| **Environment** | **Where It Runs** | **Used For** | **Components** |
|------------------------------------------|----------------------------------------------------------------------------------------------|----------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Development | Team members’ laptops and test phones | Coding, debugging and unit testing | Flutter app in Android Studio, run on emulators and test phones; backend, PostgreSQL and coturn in local Docker containers; admin dashboard on the Vite development server |
| Staging | Not used | — | With a single virtual machine, no separate staging server is set up. Each release is tested in development before it is deployed. |
| Production (live testing and evaluation) | Linux virtual machine; cloud provider to be selected; region chosen by latency from Pakistan | Live testing with test accounts, and the FYP evaluations | Nginx, backend, PostgreSQL 18 and coturn containers; admin dashboard files; mobile app builds on test phones |

**Server Setup**

| **Container** | **Software and Version** | **Role** | **Network Access** |
|-----------------------|-------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------|
| Nginx | Nginx, current stable release | HTTPS termination; serves the admin dashboard files on its own subdomain; forwards REST API and Socket.IO traffic to the backend | Public: port 443 (HTTPS and WSS) |
| Backend (one service) | Node.js 24 LTS, Express 5, TypeScript; Socket.IO 4.8.4; firebase-admin 14.5.0 | REST API, Socket.IO signaling and admin API | Internal only, reached through Nginx |
| PostgreSQL | PostgreSQL 18 | Server database, on a persistent storage volume | Internal network only |
| coturn | coturn, current stable release | TURN relay for SOS voice | Public: port 3478 (TURN), port 5349 (TURN over TLS), and a relay port range |

The four containers are defined in one Docker Compose file, so the whole server can be started, stopped and rebuilt with one command. Each container restarts automatically if it stops unexpectedly.

**Client builds:**

- **Android:** the app is built in Android Studio and installed directly on test phones, because it is not published on Google Play during the FYP.

- **iOS:** builds are produced through Codemagic.

- **Admin dashboard:** built with Vite into static files, which Nginx serves.

**Environment variables and secrets:**

- **On the server:** the database password, the Firebase service account key and the TURN shared secret are stored only as environment variables on the virtual machine. They are never committed to the code repository.

- **In the mobile app:** the app contains only public client configuration, namely the Firebase app configuration and the Mapbox public access token. It holds no server secrets.

- **TURN credentials:** phones receive short-lived TURN credentials from the backend (API-22), never the shared secret itself.

**CI/CD**

1.  **Version control:** all code is kept in a Git repository. Changes are merged into the main branch only after review.

2.  **Automated tests:** the automated test suites for the mobile app and the backend run before each merge (MNT-2).

3.  **Release:** each release is given a version number, and its Docker images are tagged with that number.

4.  **Deployment:** a deployment script on the virtual machine takes a database backup, pulls the tagged release, rebuilds the containers, runs any database migrations, and restarts the services.

5.  **Check:** after deployment, the team confirms that the health check (API-01) passes.

6.  **Mobile releases:** Android builds are produced in Android Studio and iOS builds in Codemagic, then installed on the test phones.

**Backup and Monitoring**

**Backup:**

- PostgreSQL is backed up with a full database dump once a day. Backups are kept for 7 days, with a copy stored outside the virtual machine.

- A backup is also taken before every deployment.

- Because backups are kept for 7 days, data deleted from the database leaves the backups within 7 days.

- Data on the phone is not backed up by the server. The server holds the synced data needed to restore a user on a new phone (FR-41), and the optional encrypted learned-profile backup (FR-58).

**Monitoring:**

- The API, signaling, TURN server and database are health-checked every 5 minutes (AVL-1).

- The admin dashboard shows each service’s status (API-30), alert delivery totals and failed sync requests (API-31).

- The backend writes ERROR, WARN and INFO log entries. Logs are deleted automatically after 90 days, and no log contains locations, incident text, passwords, tokens or passphrases (SEC-8).

**Rollback:**

- If a release fails its health check or causes errors, the previous tagged images are deployed again.

- If a database migration caused the problem, the backup taken before deployment is restored.

- A faulty mobile build is replaced by reinstalling the previous build on the test phones.

**Deployment Diagram**

The deployment diagram is Figure 4.2 (Section 4.2). It shows the phones, the admin workstation, the Linux virtual machine with its four containers, Firebase, Mapbox and the mobile network operators.

**Chapter Summary**

This chapter described the algorithms that implement the system’s core functions and identified the external APIs and SDKs it relies on. These include Firebase Authentication, Firebase Cloud Messaging, Mapbox, WebRTC, Socket.IO and the encrypted on-device database. It specified the REST API endpoints, with their methods, authentication, requests, responses and errors. It presented the implemented user interface of the mobile application and the admin dashboard. Finally, it described the deployment of the backend services on a single Linux virtual machine. The next chapter tests the implemented system against its requirements.

<span id="_Toc243593085" class="anchor"></span>

# Chapter 6: Testing, Evaluation and Conclusion

This chapter shows whether the implemented system meets its functional and non-functional requirements. It presents unit, functional, business rule, integration and non-functional testing, followed by a test summary and defect log. It then traces each requirement to its design, implementation and test evidence in the requirements traceability matrix. It closes with the conclusion, the system’s limitations and possible future enhancements.

## 6.1 Unit Testing

Test individual functions, classes, components or modules to confirm that each unit performs as designed. Include valid, invalid and boundary inputs.

- Test cases UT-01 to UT-10

| **No.** | **Test Case or Script** | **Input Attribute and Value** | **Expected Result** | **Actual Result** | **Result** |
|---------|---------------------------------------------------------------|-----------------------------------------------------|--------------------------------------------------------------------|-------------------------------------------------------------------|------------|
| UT-01 | Start a journey with a valid planned route | Two valid GPS coordinates | Journey is created with active status | Journey created successfully with active status | Pass |
| UT-02 | Reject a journey with insufficient route points | Route contains only one GPS coordinate | Request is rejected with a validation error | Request rejected with a validation error | Pass |
| UT-03 | Accept a valid GPS location update | Valid coordinates within the planned route | Location is stored and classified as on-route | Location stored and classified as on-route | Pass |
| UT-04 | Detect route deviation | GPS location more than 100 m from the planned route | Deviation is detected and risk level is set to high | Deviation detected and risk level set to high | Pass |
| UT-05 | Validate invalid GPS coordinates | Latitude: 95, Longitude: 200 | Invalid coordinates are rejected | Invalid coordinates rejected with a validation error | Pass |
| UT-06 | Prevent duplicate active journeys | Start a second journey while one is active | System rejects the second journey request | System rejects the request with a conflict response | Pass |
| UT-07 | End an active journey | Valid active journey ID | Status changes to ended and end time is recorded | Status changes to ended and end time is recorded | Pass |
| UT-08 | Reject location updates for an ended journey | Location update submitted for an ended journey | Update is rejected | Update is rejected with a conflict response | Pass |
| UT-09 | Display the route-deviation distance with consistent rounding | Calculated distance: 125.678 m | Distance is displayed rounded to two decimal places | Distance is displayed as 125.7 m | Fail |
| UT-10 | Handle a missing optional journey description | Journey request omits the optional description | Journey is created using the default description or no description | Form displays a validation warning for the omitted optional field | Fail |

## 6.2 Functional Testing

## 6.3 Business Rules Testing

Pending

## 6.4 Integration Testing

Pending

## 6.5 Non-Functional Testing

Pending

## 6.6 Test Summary and Defect Log

| **Test Type** | **Planned** | **Executed** | **Passed** | **Failed** | **Blocked** | **Pass Rate** |
|----------------------------------------|-------------|--------------|------------|------------|-------------|---------------|
| Unit Testing: Smart Journey Monitoring | 10 | 10 | 8 | 2 | 0 | 80% |
| Integration Testing | 0 | 0 | 0 | 0 | 0 | N/A |
| System Testing | 0 | 0 | 0 | 0 | 0 | N/A |

## Requirements Traceability Matrix

Pending

**Chapter Summary**

This chapter evaluated the system through unit, functional, business rule, integration and non-functional testing, and summarized the results in the test summary and defect log. The requirements traceability matrix linked each requirement to its design element, implementation component and test case. The chapter concluded by assessing how far the project’s objectives were achieved, stating the system’s limitations, and identifying realistic future enhancements. This completes the document; the references and appendices follow.

# References

| \[1\] | S. P. a. S. A. S. Mandapati, "A mobile based women safety application," Jan-Feb 2015. \[Online\]. Available: https://url-shortener.me/KG4F. \[Accessed Apr 2026\]. |
|--------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| \[2\] | J. S. a. S. Jayakumar, "Implementation of children tracking system on Android mobile terminals," Apr 2013. \[Online\]. Available: https://www.researchgate.net/publication/261261073_Implementation_of\_%20children_tracking_system_on_android_mobile_terminals. |
| \[3\] | A. Developers, "SDK Platform release notes," Google, \[Online\]. Available: https://developer.android.com/tools/releases/platforms. \[Accessed Oct 2026\]. |
| \[4\] | A. D. Documentation, "iOS & iPadOS 15 Release Notes," Apple, \[Online\]. Available: https://developer.apple.com/documentation/ios-ipados-release-notes/ios-ipados-15-release-notes. \[Accessed Oct 2026\]. |
| \[5\] | F. Docs, "Flutter Documentation," Google, \[Online\]. Available: https://docs.flutter.dev/. \[Accessed Oct 2026\]. |
| \[6\] | Zetetic, "SQLCipher - Full Database Encryption for SQLite," Zetetic, \[Online\]. Available: https://www.zetetic.net/sqlcipher/. \[Accessed Oct 2026\]. |
| \[7\] | Socket.IO, "More About Socket.IO," Socket.IO, \[Online\]. Available: https://socket.io/docs/v4/. \[Accessed Oct 2026\]. |
| \[8\] | Github, "coturn TURN server," coturn project, \[Online\]. Available: https://github.com/coturn/coturn. \[Accessed Oct 2026\]. |
| \[9\] | Google, "Firebase Cloud Messaging," Firebase, \[Online\]. Available: https://firebase.google.com/docs/cloud-messaging. \[Accessed Oct 2026\]. |
| \[10\] | Mapbox, "Mapbox Docs," \[Online\]. Available: https://docs.mapbox.com/. \[Accessed Oct 2026\]. |
| \[11\] | F. D. f. App, "Figma," \[Online\]. Available: https://www.figma.com/design/m8GTxISiR6F0lBto1qpWbS/Personal-Safety-App-%E2%80%93-Mobile-Screens?node-id=0-1&t=Mtdyy5sQIiWh1ot8-1. |
