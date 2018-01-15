## Overview

This feature can be enabled to auto forward the DICOM objects as they are received in the DCM4CHEE archive. It is useful when one wants to 
back up the studies on central archive for long term purposes.

![forward-series.puml](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/forward-series.puml)

## Configuration

To configure forwarding of received instances add one or several _Export Rules_
- on Device level - to forward instances received by **any** Application Entity of the Archive

OR

- on Application Entity level - to forward instances received by **this** Application Entity of the Archive 

and also add one _Exporter_ for each destination.

### Using Archive UI

1. Go to `Menu->Configuration`, then on `Devices` page click on `More Functions` and select `Create Exporter`. Select the 
archive device to which Exporter needs to be connected to. Next, by clicking on `Exporter` section, enter the values for
`Exporter ID`, `URI` and `Queue Name` and one or more optional values and click `Apply`.
2. If one wants to add more optional values to the `Exporter`, click on `Edit` of the `dcm4chee-arc` device. Go to 
`Extensions` and `Edit extension` of `Device Extension`. Again go to its `Extensions` and `Edit extension` of `Archive Device`. 
Go to its `Child objects` and select the `Exporter` you just created from the list of `Exporter Descriptor`. You may add 
values as needed for the optional properties.
3. To create an `Export Rule`, go back to `Child Objects` of `dcm4chee-arc Archive Device Extension` and click on `+` against 
the `Export Rule` field. Enter appropriate values and click `Save`.

### Using LDAP

One may adjust following  [LDIF file](https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-assembly/src/main/resources/ldap/sample-export.ldif):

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
        dcmExporterID: DCM4CHEE:STORESCP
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
        dcmExporterID: DCM4CHEE:
        dcmURI: dicom
        dicomAETitle: DCM4CHEE
        dcmQueueName: Export1
        dicomDescription: Generic DICOM Exporter (Unrejected Instances & Rejection Notes except Retention Expired)
        # defer export after business hours (between 6 pm and 6 am, or at any time on Saturday and Sunday)
        #dcmSchedule: hour=18-6 dayOfWeek=*
        #dcmSchedule: hour=* dayOfWeek=0,6

and import it to the LDAP Server by using the _ldapadd_ command line utility or the _LDIF Import..._ function of
[Apache Directory Studio](https://directory.apache.org/studio/) - or directly use its _New Entry..._ function
to create corresponding _Export Rule_ and _Exporter_ entries.

Note that some of the attributes in the above example have been commented out; these only show the possible configurations 
(one may choose to add them or set with different values based on one's application needs) related to schedules and properties.

One may refer to [Export Rule](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exportRule.html#id1) and 
[Exporter Descriptor](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exporter.html#id1) to understand the description 
of attributes.

Go to the Control tab in archive UI and reload the configuration.

## Verification

### Required dcm4che Tools
- [storescu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescu/README.md)
  simulating the external object source (e.g. modality) STORESCU, from which objects are getting received
- [storescp](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescp/README.md)
  simulating the external object destination (e.g. workstation) STORESCP, to which received objects are forwarded

### Testing

Remote application entity STORESCP needs to be configured, as it acts as a destination for instances that are forwarded by any Application Entity of Archive when the export rule is matched. Refer [[Remote Application Entities]]

1. Start storescp using STORESCP tool                                      
   storescp -b STORESCP:port                                         
   Below is a snippet of the same

             13:30:10,183 INFO  - Start TCP Listener on 0.0.0.0/0.0.0.0:5105

2. Store images in archive using STORESCU tool                         
   storescu -c DCM4CHEE@hostname:port /image.dcm                            
   Below is a snippet of Request - Response log

             13:33:40,267 INFO  - STORESCU->MAS1TLN(1) << 227:C-STORE-RQ[pcid=7, prior=0
               cuid=1.2.840.10008.5.1.4.1.1.2 - CT Image Storage
               iuid=1.3.12.2.1107.5.8.2.485251.834849.68674954.2000021711442141 - ?
               tsuid=1.2.840.10008.1.2.4.80 - JPEG-LS Lossless Image Compression

             13:33:40,267 INFO  - STORESCU->MAS1TLN(1) >> 216:C-STORE-RSP[pcid=7, status=0H
               cuid=1.2.840.10008.5.1.4.1.1.2 - CT Image Storage
               iuid=1.3.12.2.1107.5.8.2.485251.834849.68674954.2000021711472219 - ?
               tsuid=1.2.840.10008.1.2.4.80 - JPEG-LS Lossless Image Compression

3. After a delay of approximately 2 minutes, the image is being received on STORESCP side
   Below is a snippet of the Request - Response log

             13:35:24,780 INFO  - ARCPAS1TRT<-ARCACT1TLN(1) >> 228:C-STORE-RQ[pcid=5, prior=0
               cuid=1.2.840.10008.5.1.4.1.1.2 - CT Image Storage
               iuid=1.3.12.2.1107.5.8.2.485251.834849.68674954.2000021711414489 - ?
               tsuid=1.2.840.10008.1.2.4.80 - JPEG-LS Lossless Image Compression

             13:35:24,781 INFO  - ARCPAS1TRT<-ARCACT1TLN(1) << 228:C-STORE-RSP[pcid=5, status=0H
               cuid=1.2.840.10008.5.1.4.1.1.2 - CT Image Storage
               iuid=1.3.12.2.1107.5.8.2.485251.834849.68674954.2000021711414489 - ?
               tsuid=1.2.840.10008.1.2.4.80 - JPEG-LS Lossless Image Compression

4. Once the export forwarding is complete, the status in the Export Queue changes to `Completed` as can be seen on the 
`Monitoring` page in the `Queues` tab as seen below : 

![forwarding_of_instances.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/forwarding_of_instances.png) 


Export Triggered Features
-------------------------
1. One may trigger an Instance Availability Notification to be sent to systems on successful export/forwarding of instances 
then one can follow the steps mentioned in _**Export Triggered IAN**_ in [Instance Availability Notification](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Instance-Availability-Notification)

2. One may trigger a Storage Commitment to be sent to systems on successful export/forwarding of instances then one can 
follow the steps mentioned in _**Export Triggered**_ in [Storage Commitment](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Storage-Commitment)


Monitoring Export Tasks
-----------------------
One may also choose to monitor the export tasks by going to the `Menu->Monitoring` page and click on `Export` tab.