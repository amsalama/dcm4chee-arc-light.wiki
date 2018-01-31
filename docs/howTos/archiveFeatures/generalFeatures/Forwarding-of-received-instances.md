## Overview

This feature can be enabled to auto forward the DICOM objects as they are received in the DCM4CHEE archive. It is useful 
when one wants to back up the studies on central archive for long term purposes.

![forward-series.puml](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/forward-series.puml)

Alternatively, [UI triggered DICOM export](https://github.com/dcm4che/dcm4chee-arc-light/wiki/UI-Triggered-Export) 
is explained as well, if one chooses to export objects using Archive UI instead of based on rules .

## Configuration

Configure one or more [Export Rule](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Export-Rule)
Configure one or more [Remote Application Entity](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Remote-Application-Entities)
acting as destination(s).
Also add one [DICOM Exporter](https://github.com/dcm4che/dcm4chee-arc-light/wiki/DICOM-Exporter) for each destination.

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

## Testing

### Required dcm4che Tools

- [storescu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescu/README.md)
  simulating the external object source (e.g. modality) STORESCU, from which objects are being received.
- [storescp](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescp/README.md)
  simulating the external object destination (e.g. central archive) STORESCP, to which received objects are forwarded.

### Verification

1. Start STORESCP tool. 
          
          storescp -b STORESCP:11115

2. Store images in archive using STORESCU tool.                        

          storescu -c DCM4CHEE@hostname:port /pathToStudy                            
   
   Below is a snippet of Request - Response log

         15:15:25,283 INFO  - STORESCU->DCM4CHEE(1) << 1:C-STORE-RQ[pcid=5, prior=0
           cuid=1.2.840.10008.5.1.4.1.1.2 - CT Image Storage
           iuid=1.3.12.2.1107.5.8.1.12345678.199508041416590861483 - ?
           tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
         15:15:25,300 DEBUG - Command:
         (0000,0002) UI [1.2.840.10008.5.1.4.1.1.2] AffectedSOPClassUID
         (0000,0100) US [1] CommandField
         (0000,0110) US [1] MessageID
         (0000,0700) US [0] Priority
         (0000,0800) US [0] CommandDataSetType
         (0000,1000) UI [1.3.12.2.1107.5.8.1.12345678.199508041416590861483] AffectedSO
         
         15:15:25,360 INFO  - STORESCU->DCM4CHEE(1) >> 1:C-STORE-RSP[pcid=5, status=0H
           cuid=1.2.840.10008.5.1.4.1.1.2 - CT Image Storage
           iuid=1.3.12.2.1107.5.8.1.12345678.199508041416590861483 - ?
           tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
         15:15:25,360 DEBUG - Command:
         (0000,0002) UI [1.2.840.10008.5.1.4.1.1.2] AffectedSOPClassUID
         (0000,0100) US [32769] CommandField
         (0000,0120) US [1] MessageIDBeingRespondedTo
         (0000,0800) US [257] CommandDataSetType
         (0000,0900) US [0] Status
         (0000,1000) UI [1.3.12.2.1107.5.8.1.12345678.199508041416590861483] AffectedSO


3. After the configured delay, the object is being received on STORESCP side.
   Below is a snippet of the Request - Response log

         15:20:23,237 INFO  - STORESCP<-DCM4CHEE(4) >> 1:C-STORE-RQ[pcid=1, prior=0
           cuid=1.2.840.10008.5.1.4.1.1.2 - CT Image Storage
           iuid=1.3.12.2.1107.5.8.1.12345678.199508041416590861483 - ?
           tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
         15:20:23,237 DEBUG - Command:
         (0000,0002) UI [1.2.840.10008.5.1.4.1.1.2] AffectedSOPClassUID
         (0000,0100) US [1] CommandField
         (0000,0110) US [1] MessageID
         (0000,0700) US [0] Priority
         (0000,0800) US [0] CommandDataSetType
         (0000,1000) UI [1.3.12.2.1107.5.8.1.12345678.199508041416590861483] AffectedSO
         
         15:20:23,238 INFO  - STORESCP<-DCM4CHEE(4) << 1:C-STORE-RSP[pcid=1, status=0H
           cuid=1.2.840.10008.5.1.4.1.1.2 - CT Image Storage
           iuid=1.3.12.2.1107.5.8.1.12345678.199508041416590861483 - ?
           tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
         15:20:23,238 DEBUG - Command:
         (0000,0002) UI [1.2.840.10008.5.1.4.1.1.2] AffectedSOPClassUID
         (0000,0100) US [32769] CommandField
         (0000,0120) US [1] MessageIDBeingRespondedTo
         (0000,0800) US [257] CommandDataSetType
         (0000,0900) US [0] Status
         (0000,1000) UI [1.3.12.2.1107.5.8.1.12345678.199508041416590861483] AffectedSO


4. Once the export forwarding is complete, the status in the Export Queue changes to `Completed` as can be seen on the 
`Monitoring` page in the `Queues` tab as seen below : 

![forwarding_of_instances.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/forwarding_of_instances.png) 

5. Alternatively, one can also view the Export tasks in `Export` tab in `Monitoring` page. 

## Export Triggered Additional Features

- Instance Availability Notification : After exporting study/series/objects, send an Instance Availability Notification 
to one or more system(s). Refer [Export Triggered IAN](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Export-Triggered#rule-based-export-triggered-ian)

- Storage Commitment request : After exporting study/series/objects, send Storage Commitment request to system.
Refer [Export Triggered Storage Commitment](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Storage-Commitment)


## Monitoring Export Tasks

Go to the `Menu->Monitoring` page and click on `Export` tab. 
- Here you can select the filters and query for the Export tasks. You can also just get the `Count` of Export tasks or also
`Download CSV` the results as per your set filters.
- You also have the option to `reschedule/cancel/delete` a single Export Task (icons available against each task, hover for info) 
or use bulk operations on Export tasks i.e `Reschedule all matching tasks/Cancel all matching tasks/Delete all matching tasks`.
- For doing bulk reschedule, one of the following status `COMPLETED/WARNING/FAILED/CANCELED` must always be selected in 
order to be able to see the option `Reschedule all matching tasks` in the `All actions` dropdown.
- For doing bulk cancel, one of the following status `SCHEDULED/IN PROCESS` must always be selected in order to be able
to see the option `Cancel all matching tasks` in the `All actions` dropdown.
- For doing bulk delete, one can select `Delete all matching tasks` in the `All actions` dropdown.
