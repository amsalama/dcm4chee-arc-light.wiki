## Overview

Storage commitment can be triggered by archive in following two cases : 
- Rule based Export : Export objects to the destination and send Storage Commitment request.

![rule-based-export-triggered-stgcmt.puml](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/rule-based-export-triggered-stgcmt.puml)

- UI Triggered Export : Without export of objects to the destination, send Storage Commitment request.

![ui-export-triggered-stgcmt.puml](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/ui-export-triggered-stgcmt.puml)

## Configuration

Configure one or more [Remote Application Entity](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Remote-Application-Entities)
acting as destination(s).
Also add one [DICOM Exporter](https://github.com/dcm4che/dcm4chee-arc-light/wiki/DICOM-Exporter) for each destination.

### Rule based Export

Configure one or more [Export Rule](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Export-Rule)

Also, one may modify `Export task polling interval`, either by :
- Using Archive UI : Go to `Menu->Configuration`, then on `Devices` page click on `Edit` of the `dcm4chee-arc` device. 
Go to `Extensions` and `Edit extension` of `Device Extension`. Again go to its `Extensions` and `Edit extension` of 
`Archive Device`. Here, the default value of the field `Export Task Polling Interval` may be modified as required.  
- Using LDAP : 

        version: 1
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmExportTaskPollingInterval
        dcmExportTaskPollingInterval: PT1M

    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) 
to add attributes on Exporter Descriptor level (e.g.: `dcmExporterID=STORESCP`) in the Archive Configuration.

### UI Triggered Export

If configured in LDAP to be triggered on export, storage commitment can be sent automatically if the export of objects 
has been completed successfully.

One may either
- create a LDIF file (e.g.):

 

One may refer to [Exporter Descriptor](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exporter.html#id1) 
to understand the description of attributes.

Note : Only for testing purpose explained below, one needs to modify the value of _**dcmURI**_ attribute as shown in above 
ldif example.

Go to the Control tab on Configuration page in archive UI and reload the configuration.

## Testing

For testing purpose, 
- Configure `DCMQRSCP` as a [Remote Application Entity](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Remote-Application-Entities), 
as `dcmqrscp` tool can be used to simulate the Storage Commitment SCP.
- Additionally, you need to modify the `Exporter` you created above.
    
    - Using Archive UI : Go to `Menu->Configuration`, then on `Devices` page click on `Edit` of the `dcm4chee-arc` device. 
Go to `Extensions` and `Edit extension` of `Device Extension`. Again go to its `Extensions` and `Edit extension` of `Archive Device`. 
Go to its `Child Objects` and select the `Exporter` you created above. Modify the `URI` field to have value as `dicom:DCMQRSCP`.
Add value in the field `Storage Commitment SCP AE Title` as `DCMQRSCP` and click `Save`. 

    - Using LDAP : You may either create a LDIF file (e.g.):
    
            version: 1
            dn: dcmExporterID=STORESCP,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
            changetype: modify
            replace: dcmURI
            dcmURI: dicom:DCMQRSCP
            
            dn: dcmExporterID=STORESCP,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
            changetype: modify
            add: dcmStgCmtSCP
            dcmStgCmtSCP: DCMQRSCP
        	
        and import it to the LDAP Server by using the _ldapmodify_ command line utility.
    
        OR use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) 
to add attributes on Exporter Descriptor level (e.g.: `dcmExporterID=STORESCP`) in the Archive Configuration.

### Required dcm4che tools

- [storescu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescu/README.md)
  (needed only for rule based export), simulating the external object source (e.g. modality) STORESCU, from which objects 
  are being received.
- [dcmqrscp](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-dcmqrscp/README.md)
  simulating the storage commitment SCP

### Verification

1. Add (as shown below) to one's $dcm4che-tools/etc/dcmqrscp/ae.properties 

             DCM4CHEE=localhost:11112

2. Start the dcmqrscp tool as shown below 

             dcmqrscp -b DCMQRSCP:11113 --dicomdir /tmp/DICOMDIR

#### Rule based Export

- Store object(s) to the archive using `storescu` tool, and after the configured delay see in the `dcmqrscp` tool window.
Below is a snippet of the request-response logs 


        17:12:23,537 INFO  - DCMQRSCP<-DCM4CHEE(8) >> 1:C-STORE-RQ[pcid=1, prior=0
          cuid=1.2.840.10008.5.1.4.1.1.2 - CT Image Storage
          iuid=1.3.12.2.1107.5.8.1.12345678.199508041417040742898 - ?
          tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
        17:12:23,537 DEBUG - Command:
        (0000,0002) UI [1.2.840.10008.5.1.4.1.1.2] AffectedSOPClassUID
        (0000,0100) US [1] CommandField
        (0000,0110) US [1] MessageID
        (0000,0700) US [0] Priority
        (0000,0800) US [0] CommandDataSetType
        (0000,1000) UI [1.3.12.2.1107.5.8.1.12345678.199508041417040742898] AffectedSO
        
        17:12:23,538 INFO  - DCMQRSCP<-DCM4CHEE(8): M-WRITE /home/vrinda/work/1.3.12.2.1107.5.8.1.12345678.199508041417040742898
        17:12:23,541 INFO  - DCMQRSCP<-DCM4CHEE(8): M-RENAME /home/vrinda/work/1.3.12.2.1107.5.8.1.12345678.199508041417040742898
        17:12:23,541 INFO  - DCMQRSCP<-DCM4CHEE(8): ignore received object
        17:12:23,541 INFO  - DCMQRSCP<-DCM4CHEE(8): M-DELETE /home/vrinda/work/DICOM/5E9204E8/5E9C00D5/6479206C
        17:12:23,541 INFO  - DCMQRSCP<-DCM4CHEE(8) << 1:C-STORE-RSP[pcid=1, status=0H
          cuid=1.2.840.10008.5.1.4.1.1.2 - CT Image Storage
          iuid=1.3.12.2.1107.5.8.1.12345678.199508041417040742898 - ?
          tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
        17:12:23,541 DEBUG - Command:
        (0000,0002) UI [1.2.840.10008.5.1.4.1.1.2] AffectedSOPClassUID
        (0000,0100) US [32769] CommandField
        (0000,0120) US [1] MessageIDBeingRespondedTo
        (0000,0800) US [257] CommandDataSetType
        (0000,0900) US [0] Status
        (0000,1000) UI [1.3.12.2.1107.5.8.1.12345678.199508041417040742898] AffectedSO
        .........
        .........
        17:12:23,602 INFO  - DCMQRSCP<-DCM4CHEE(9) >> 1:N-ACTION-RQ[pcid=1, actionID=1
          cuid=1.2.840.10008.1.20.1 - Storage Commitment Push Model SOP Class
          iuid=1.2.840.10008.1.20.1.1 - Storage Commitment Push Model SOP Instance
          tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
        17:12:23,602 DEBUG - Command:
        (0000,0003) UI [1.2.840.10008.1.20.1] RequestedSOPClassUID
        (0000,0100) US [304] CommandField
        (0000,0110) US [1] MessageID
        (0000,0800) US [0] CommandDataSetType
        (0000,1001) UI [1.2.840.10008.1.20.1.1] RequestedSOPInstanceUID
        (0000,1008) US [1] ActionTypeID
        
        17:12:23,602 DEBUG - Dataset:
        (0008,1195) UI [2.25.334560532751407191738551182553997903399] TransactionUID
        (0008,1199) SQ [1 Items] ReferencedSOPSequence
        >Item #1
        >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.2] ReferencedSOPClassUID
        >(0008,1155) UI [1.3.12.2.1107.5.8.1.12345678.199508041417040742898] Reference
        
        17:12:23,602 INFO  - DCMQRSCP<-DCM4CHEE(9) << 1:N-ACTION-RSP[pcid=1, status=0H
          cuid=1.2.840.10008.1.20.1 - Storage Commitment Push Model SOP Class
          iuid=1.2.840.10008.1.20.1.1 - Storage Commitment Push Model SOP Instance
          tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
        17:12:23,602 DEBUG - Command:
        (0000,0002) UI [1.2.840.10008.1.20.1] AffectedSOPClassUID
        (0000,0100) US [33072] CommandField
        (0000,0120) US [1] MessageIDBeingRespondedTo
        (0000,0800) US [257] CommandDataSetType
        (0000,0900) US [0] Status
        (0000,1000) UI [1.2.840.10008.1.20.1.1] AffectedSOPInstanceUID
        .........
        .........
        17:12:23,609 INFO  - DCMQRSCP->DCM4CHEE(10) << 1:N-EVENT-REPORT-RQ[pcid=1, eventID=1
          cuid=1.2.840.10008.1.20.1 - Storage Commitment Push Model SOP Class
          iuid=1.2.840.10008.1.20.1.1 - Storage Commitment Push Model SOP Instance
          tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
        17:12:23,609 DEBUG - Command:
        (0000,0002) UI [1.2.840.10008.1.20.1] AffectedSOPClassUID
        (0000,0100) US [256] CommandField
        (0000,0110) US [1] MessageID
        (0000,0800) US [0] CommandDataSetType
        (0000,1000) UI [1.2.840.10008.1.20.1.1] AffectedSOPInstanceUID
        (0000,1002) US [1] EventTypeID
        
        17:12:23,609 DEBUG - Dataset:
        (0008,0054) AE [DCMQRSCP] RetrieveAETitle
        (0008,1195) UI [2.25.334560532751407191738551182553997903399] TransactionUID
        (0008,1199) SQ [1 Items] ReferencedSOPSequence
        >Item #1
        >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.2] ReferencedSOPClassUID
        >(0008,1155) UI [1.3.12.2.1107.5.8.1.12345678.199508041417040742898] Reference
        (0088,0130) SH [] StorageMediaFileSetID
        (0088,0140) SH [2.25.326260633870148203949558908192974950465] StorageMediaFile
        
        17:12:23,650 INFO  - DCMQRSCP->DCM4CHEE(10) >> 1:N-EVENT-REPORT-RSP[pcid=1, status=0H
          cuid=1.2.840.10008.1.20.1 - Storage Commitment Push Model SOP Class
          iuid=1.2.840.10008.1.20.1.1 - Storage Commitment Push Model SOP Instance
          tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
        17:12:23,651 DEBUG - Command:
        (0000,0002) UI [1.2.840.10008.1.20.1] AffectedSOPClassUID
        (0000,0100) US [33024] CommandField
        (0000,0120) US [1] MessageIDBeingRespondedTo
        (0000,0800) US [257] CommandDataSetType
        (0000,0900) US [0] Status
        (0000,1000) UI [1.2.840.10008.1.20.1.1] AffectedSOPInstanceUID

#### UI triggered Export

- Export single study/series/object (select the `Queued Export` option) or export multiple studies using the archive UI. 
Select the `Exporter` as `STORESCP` and also select the checkbox `Storage Commitment without export` and click `Export`.
One can see in the dcmqrscp tool window that the storage commitment is successfully received. Below is a snippet of the request-response logs


         17:03:13,946 INFO  - DCMQRSCP->DCM4CHEE(2) << 1:N-EVENT-REPORT-RQ[pcid=1, eventID=2
           cuid=1.2.840.10008.1.20.1 - Storage Commitment Push Model SOP Class
           iuid=1.2.840.10008.1.20.1.1 - Storage Commitment Push Model SOP Instance
           tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
         17:03:13,946 DEBUG - Command:
         (0000,0002) UI [1.2.840.10008.1.20.1] AffectedSOPClassUID
         (0000,0100) US [256] CommandField
         (0000,0110) US [1] MessageID
         (0000,0800) US [0] CommandDataSetType
         (0000,1000) UI [1.2.840.10008.1.20.1.1] AffectedSOPInstanceUID
         (0000,1002) US [2] EventTypeID
         
         17:03:13,946 DEBUG - Dataset:
         (0008,0054) AE [DCMQRSCP] RetrieveAETitle
         (0008,1195) UI [2.25.204151507923418100092192666246618814977] TransactionUID
         (0008,1198) SQ [1 Items] FailedSOPSequence
         >Item #1
         >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.2] ReferencedSOPClassUID
         >(0008,1155) UI [1.3.12.2.1107.5.8.1.12345678.199508041416590861483] Reference
         >(0008,1197) US [274] FailureReason
         (0008,1199) SQ [0 Items] ReferencedSOPSequence
         (0088,0130) SH [] StorageMediaFileSetID
         (0088,0140) SH [2.25.326260633870148203949558908192974950465] StorageMediaFile
         
         17:03:13,958 INFO  - DCMQRSCP->DCM4CHEE(2) >> 1:N-EVENT-REPORT-RSP[pcid=1, status=0H
           cuid=1.2.840.10008.1.20.1 - Storage Commitment Push Model SOP Class
           iuid=1.2.840.10008.1.20.1.1 - Storage Commitment Push Model SOP Instance
           tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
         17:03:13,958 DEBUG - Command:
         (0000,0002) UI [1.2.840.10008.1.20.1] AffectedSOPClassUID
         (0000,0100) US [33024] CommandField
         (0000,0120) US [1] MessageIDBeingRespondedTo
         (0000,0800) US [257] CommandDataSetType
         (0000,0900) US [0] Status
         (0000,1000) UI [1.2.840.10008.1.20.1.1] AffectedSOPInstanceUID

## Monitoring Storage Commitment SCU Tasks

Go to the `Menu->Monitoring` page and click on `Queues` tab. 
- Here you need to select `Storage Commitment SCU Tasks` from `Queue` dropdown and may select one or more filters and 
query for the Storage Commitment SCU tasks. You can also just get the `Count` of Storage Commitment SCU tasks.
- You also have the option to `reschedule/cancel/delete` a single Storage Commitment SCU Task (icons available against 
each task, hover for info) or use bulk operations on Storage Commitment SCU tasks i.e `Reschedule all matching tasks/Cancel 
all matching tasks/Delete all matching tasks`.
- For doing bulk reschedule, one of the following status `COMPLETED/WARNING/FAILED/CANCELED` must always be selected in 
order to be able to see the option `Reschedule all matching tasks` in the `All actions` dropdown.
- For doing bulk cancel, one of the following status `SCHEDULED/IN PROCESS` must always be selected in order to be able
to see the option `Cancel all matching tasks` in the `All actions` dropdown.
- For doing bulk delete, one can select `Delete all matching tasks` in the `All actions` dropdown.