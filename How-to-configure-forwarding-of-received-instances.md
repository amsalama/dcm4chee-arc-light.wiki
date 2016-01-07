![forward-series.puml](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/forward-series.puml)

## Configuration

To configure forwarding of received instances you have to add one or several _Export Rules_
- on Device level - to forward instances received by **any** Application Entity of the Archive - or
- on Application Entity level - to forward instances received by **this** Application Entity of the Archive -

and also add one _Exporter_ for each destination.

You may adjusting following  [LDIF file](https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-assembly/src/main/resources/ldap/sample-export.ldif):
````
version: 1
# Sample configuration for forwarding of received instances

# The Export Rule specifies on which entity level the export shall be triggered, how long the export shall be
# delayed after the receive of the last instance of the entity, and optionally additional conditions which
# have to be matched by the instance to trigger the export
dn: cn=Forward to STORESCP,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
objectClass: dcmExportRule
cn: Forward to STORESCP
dcmEntity: Series
dcmDuration: PT1M
dcmExporterID: STORESCP
# Only export CT and MR Series received by DCM4CHEE from FORWARD between Monday and Friday
#dcmProperty: ReceivingApplicationEntityTitle=DCM4CHEE
#dcmProperty: SendingApplicationEntityTitle=FORWARD
#dcmProperty: Modality=CT|MR
#dcmSchedule: dayOfWeek=1-5

# The Exporter object, referenced by the Export Rule via the Exporter ID, specifies the type and destination
# of the export, which local AE shall perform the forward, and which JMS Queue shall be used to queue Export
# Tasks ready to be performed, and optionally to defer the export to specified times
dn: dcmExporterID=STORESCP,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
objectClass: dcmExporter
dcmExporterID: STORESCP
dcmURI: dicom:STORESCP
dicomAETitle: DCM4CHEE
dcmQueueName: Export1
# defer export after business hours (between 6 pm and 6 am, or at any time on Saturday and Sunday)
#dcmSchedule: hour=18-6 dayOfWeek=*
#dcmSchedule: hour=* dayOfWeek=0,6
````
and import it to the LDAP Server by using the _ldapadd_ command line utility or the _LDIF Import..._ function of
[Apache Directory Studio](https://directory.apache.org/studio/) - or directly use its _New Entry..._ function
to create corresponding _Export Rule_ and _Exporter_ entries.

## Verification

### Required dcm4che Tools
- [storescu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescu/README.md)
  simulating the external object source (e.g. modality) STORESCU, from which objects are getting received
- [storescp](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescp/README.md)
  simulating the external object destination (e.g. workstation) STORESCP, to which received objects are forwarded

### Procedure

Remote application entity needs to be configured. Refer [[How to configure remote Application Entities]]

1. storescu -c DCM4CHEE@hostname:port /image.dcm
2. storescp -b STORESCP:port

STORESCU stores the image in archive; if the export rule is matched it then schedules export of Series after a configured delay. The archive checks for export tasks that are scheduled and sends A-ASSOCIATE-RQ to STORESCP. Once the response is received from STORESCP with Status 0; it indicates that the Export Forwarding is complete. The Request - Repsonse logs and Export1 queue on Archive UI page is shown in brief below.

````
Below is a snippet of Request - Response of STORESCU

.11:51:19,678 INFO  - STORESCU->MAS1TLN(1) << 4:C-STORE-RQ[pcid=7, prior=0
  cuid=1.2.840.10008.5.1.4.1.1.1 - Computed Radiography Image Storage
  iuid=1.3.51.5146.1267.20050317.1140156.1.1.0 - ?
  tsuid=1.2.840.10008.1.2.4.80 - JPEG-LS Lossless Image Compression
11:51:19,678 DEBUG - Command:
(0000,0002) UI [1.2.840.10008.5.1.4.1.1.1] AffectedSOPClassUID
(0000,0100) US [1] CommandField
(0000,0110) US [4] MessageID
(0000,0700) US [0] Priority
(0000,0800) US [0] CommandDataSetType
(0000,1000) UI [1.3.51.5146.1267.20050317.1140156.1.1.0] AffectedSOPInstanceUI

.11:51:19,788 INFO  - STORESCU->MAS1TLN(1) >> 4:C-STORE-RSP[pcid=7, status=0H
  cuid=1.2.840.10008.5.1.4.1.1.1 - Computed Radiography Image Storage
  iuid=1.3.51.5146.1267.20050317.1140156.1.1.0 - ?
  tsuid=1.2.840.10008.1.2.4.80 - JPEG-LS Lossless Image Compression
11:51:19,788 DEBUG - Command:
(0000,0002) UI [1.2.840.10008.5.1.4.1.1.1] AffectedSOPClassUID
(0000,0100) US [32769] CommandField
(0000,0120) US [4] MessageIDBeingRespondedTo
(0000,0800) US [257] CommandDataSetType
(0000,0900) US [0] Status
(0000,1000) UI [1.3.51.5146.1267.20050317.1140156.1.1.0] AffectedSOPInstanceUI


Below is a snippet of Request - Response of STORESCP

11:30:23,846 INFO  - ARCPAS1TRT<-ARCACT1TLN(2) >> 1:C-STORE-RQ[pcid=5, prior=0
  cuid=1.2.840.10008.5.1.4.1.1.1 - Computed Radiography Image Storage
  iuid=1.3.51.5146.1267.20050317.1140156.1.1.0 - ?
  tsuid=1.2.840.10008.1.2.4.80 - JPEG-LS Lossless Image Compression
11:30:23,846 DEBUG - Command:
(0000,0002) UI [1.2.840.10008.5.1.4.1.1.1] AffectedSOPClassUID
(0000,0100) US [1] CommandField
(0000,0110) US [1] MessageID
(0000,0700) US [0] Priority
(0000,0800) US [0] CommandDataSetType
(0000,1000) UI [1.3.51.5146.1267.20050317.1140156.1.1.0] AffectedSOPInstanceUI

11:30:23,846 INFO  - ARCPAS1TRT<-ARCACT1TLN(2) << 1:C-STORE-RSP[pcid=5, status=0H
  cuid=1.2.840.10008.5.1.4.1.1.1 - Computed Radiography Image Storage
  iuid=1.3.51.5146.1267.20050317.1140156.1.1.0 - ?
  tsuid=1.2.840.10008.1.2.4.80 - JPEG-LS Lossless Image Compression
11:30:23,846 DEBUG - Command:
(0000,0002) UI [1.2.840.10008.5.1.4.1.1.1] AffectedSOPClassUID
(0000,0100) US [32769] CommandField
(0000,0120) US [1] MessageIDBeingRespondedTo
(0000,0800) US [257] CommandDataSetType
(0000,0900) US [0] Status
(0000,1000) UI [1.3.51.5146.1267.20050317.1140156.1.1.0] AffectedSOPInstanceUI

````

Once the export forwarding is complete, the status in the Export1 queue changes to Completed. Below is a snapshot of how it looks like below on the Archive UI page : 

[[images/export_forwarding.png]]