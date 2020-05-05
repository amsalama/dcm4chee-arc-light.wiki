Below is the list of trigger events and emitted audit messages supported by the archive.

| Event | Audit Message |
| --- | --- |
| [[Accessing external archive PAM Services]] | [Patient Record for Source](http://ihe.net/uploadedFiles/Documents/ITI/IHE_ITI_TF_Vol2a.pdf#page=47) (pages 47 and 50) |
| Archive Start/Stop | [Application Activity](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.1) |
| Association Rejected by Archive | [Security Alert](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.11) |
| Association Initiation to Remote AE Failure | [Security Alert](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.11) |
| [[Authentication and logging HTTP proxy to Kibana]] | [Audit Log Used](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.2) |
| Export Instances | [Begin Transferring DICOM Instances](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.3), [DICOM Instances Transferred](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.7) |
| Export Study, Series, Instance from External Archive | [DICOM Instances Accessed](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.6) |
| [[Forward received HL7 messages]] | [Patient Record](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.14), [Procedure Record](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.15) |
| [[Forward Authorization Requests]] | [User Authentication](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.12) |
| HL7 Triggered Update Study/Series Expiration Date | [Procedure Record](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.15) |
| [Import Text Report (HL7 ORU^R01)](http://ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#page=286) | [DICOM Instances Transferred](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.7), [Patient Record](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.14) |
| Instances Stored | [DICOM Instances Transferred](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.7) |
| IOCM triggered HL7 messages | [Patient Record](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.14) |
| Link Instances with MWL Entry | [Procedure Record](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.15), [DICOM Instances Accessed](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.6)/[DICOM Study Deleted](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.8), [DICOM Instances Transferred](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.7) |
| LDAP Changes over archive UI | [Security Alert](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.11) |
| MPPS received by archive | [Procedure Record](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.15), [DICOM Instances Accessed](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.6)/[DICOM Study Deleted](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.8), [DICOM Instances Transferred](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.7) |
| Patient Service (Changes done by UI/HL7 messages/PDQ Service) | [Patient Record](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.14) |
| Procedure Service (Changes done by UI/[HL7 Order messages](http://ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#page=92)) | [Procedure Record](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.15) |
| Procedure Status Update (MPPS Triggered or Study Received Completely) | [Procedure Record](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.15) |
| Query Instances (C-FIND) | [Query](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.10) |
| [QIDO Query](http://dicom.nema.org/medical/dicom/current/output/html/part18.html#sect_6.7) | [Query](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.10) |
| Rejection Note Stored (Only some instances of study rejected) | [DICOM Instances Accessed](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.6) |
| Rejection Note Stored (All instances of study rejected) | [DICOM Study Deleted](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.6) |
| Reject Study from External Archive | [DICOM Study Deleted](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.6) |
| Reject Series, Instance from External Archive | [DICOM Instances Accessed](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.6) |
| Retrieve Instances | [Begin Transferring DICOM Instances](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.3), [DICOM Instances Transferred](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.7) |
| RESTful Triggered Update Study/Series Expiration Date | [Procedure Record](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.15) |
| [[Storage Commitment]] | [DICOM Instances Transferred](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.7) |
| [STOW-RS](http://dicom.nema.org/medical/dicom/current/output/html/part18.html#sect_6.6) | [DICOM Instances Transferred](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.7) |
| Study Deleted (by scheduler or UI) | [DICOM Study Deleted](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.8) |
| Study Service (Update Study attributes) | [Procedure Record](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.15) |
| TCP Connection failure | [Security Alert](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.11) |
| TLS Node Authentication failure | [Security Alert](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.11) |
| UI triggered Reschedule/Cancel/Delete of Queue(s)/Export Task(s)/Retrieve Task(s) | [Security Alert](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.11) |
| [WADO-URI](http://dicom.nema.org/medical/dicom/current/output/html/part18.html#sect_6.2) | [DICOM Instances Transferred](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.7) |
| [WADO-RS](http://dicom.nema.org/medical/dicom/current/output/html/part18.html#sect_6.5) | [Begin Transferring DICOM Instances](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.3), [DICOM Instances Transferred](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.7) |
| [XDSI Provide & Register (RAD-68)](http://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol3.pdf#page=163) | [Export](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.4) | 
| [XDSI Retrieve Imaging Document Set (RAD-69)](http://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol3.pdf#page=183) | [Begin Transferring DICOM Instances](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.3), [DICOM Instances Transferred](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.7) | 


Below is the list of trigger events and emitted audit messages only for secured archive. Below list is in addition to above 
trigger events and audit messages.

| Event | Audit Message |
| --- | --- |
| Super User authentication by Keycloak | [Security Alert](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.11) |
| User authentication by Keycloak | [User Authentication](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.12) |
| User password update | [Security Alert](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.11) |
| Keycloak Admin User's actions in Admin console | [Security Alert](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.11) |