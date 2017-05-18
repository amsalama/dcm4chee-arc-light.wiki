Below is the list of trigger events and emitted audit messages supported by the archive.

| Event | Audit Message |
| --- | --- |
| Archive Start/Stop | [Application Activity](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.1) |
| Export Instances | [Begin Transferring DICOM Instances](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.3), [DICOM Instances Transferred](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.7) |
| Instances Stored | [DICOM Instances Transferred](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.7) |
| Patient Service | [Patient Record](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.14) |
| Procedure Service (MWL/HL7 Order messages) | [Procedure Record](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.15) |
| Provide Authentication & Logging HTTP Proxy to Kibana | [Audit Log Used](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.2) |
| Query Instances | [Query](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.10) |
| QIDO Query | [Query](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.10) |
| Rejection Note Stored (Only some instances of study rejected) | [DICOM Instances Accessed](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.6) |
| Rejection Note Stored (All instances of study rejected) | [DICOM Study Deleted](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.6) |
| Retrieve Instances | [Begin Transferring DICOM Instances](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.3), [DICOM Instances Transferred](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.7) |
| Retrieve Audit Event or Syslog Search | [Audit Log Used](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.2) |
| Storage Commitment | [DICOM Instances Transferred](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.7) |
| Study Deleted (by scheduler or UI) | [DICOM Study Deleted](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.8) |
| Study Service (Update Study attributes) | [Procedure Record](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.15) |
| TLS Node-Authentication failure | [Security Alert](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.11) |
| Update Study/Series Expiration Dates | [Procedure Record](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.15) |
| User authentication | [User Authentication](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.12) |
| WADO Retrieve | [Begin Transferring DICOM Instances](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.3), [DICOM Instances Transferred](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.7) |
| XDSI Provide & Register (RAD-68) | [Export](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.4) | 
| XDSI Retrieve Imaging Document Set (RAD-69) | [Begin Transferring DICOM Instances](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.3), [DICOM Instances Transferred](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_A.5.3.7) | 