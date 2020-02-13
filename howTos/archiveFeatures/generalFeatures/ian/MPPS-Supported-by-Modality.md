## Overview

Instance Availability Notification can be sent when Modality Performed Procedure Step is triggered by a modality.

[[/uml/ian-mpps-supported.svg]]

This use case is applicable for the below two scenarios : 
- All Instances of a study referenced in MPPS, are not yet received by the archive.
- Only some out of all stored instances of a study are referenced in MPPS.


## Configuration

Configure one or more [Remote Application Entity](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Remote-Application-Entities)
for system(s) acting as an IAN destination(s). (In below example, `IANSCP`)

Other properties/fields required for this feature can be configured either by :
- Using Archive UI - Can be configured either on :  
    - Archive Device level (Send IAN for instances received by **any** Application Entity of the Archive) : 
    
        Go to `Menu->Configuration`, then on `Devices` page click on `Edit` of the `dcm4chee-arc` device. 
    Go to `Extensions` and `Edit extension` of `Device Extension`. Again go to its `Extensions` 
    and `Edit extension` of `Archive Device`. Enter values in fields `Ian Destination` (Remote AE Title configured as IAN destination), 
    `IAN Timeout` and set `IAN On Timeout` to `True`. To add more than one `IAN Destination` simply click `+ Add`.

    - Archive Application Extension level (Send IAN for instances received by **this** Application Entity of the Archive) : 
    
        Go to `Menu->Configuration`, then on `Devices` page click on `Edit` of the `dcm4chee-arc` device. 
    Go to `Child Objects` and select an Application Entity from `Network AEs` dropdown. Go to its `Extensions` 
    and `Edit extension` of `Network AE Extension`. Again go to its `Extensions` and `Edit extension` of `Archive Network AE`. 
    Enter values in fields `Ian Destination` (Remote AE Title configured as IAN destination), 
    `IAN Timeout` and set `IAN On Timeout` to `True`. To add more than one `IAN Destination` simply click `+ Add`.    

OR
- Using LDAP - One may either create a LDIF file to add attributes either on : 
    - Archive Device level (e.g.):

            version: 1
            dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
            changetype: modify
            add: dcmIanDestination
            dcmIanDestination: IANSCP
        
            dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
            changetype: modify
            add: dcmIanTimeout
            dcmIanTimeout: PT5M
        
            dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
            changetype: modify
            add: dcmIanOnTimeout
            dcmIanOnTimeout: TRUE        

    OR
    
    - Archive AE level (e.g.):

            version: 1
            dn: dicomAETitle=DCM4CHEE,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
            changetype: modify
            add: dcmIanDestination
            dcmIanDestination: IANSCP
        
            dn: dicomAETitle=DCM4CHEE,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
            changetype: modify
            add: dcmIanTimeout
            dcmIanTimeout: PT5M
        
            dn: dicomAETitle=DCM4CHEE,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
            changetype: modify
            add: dcmIanOnTimeout
            dcmIanOnTimeout: TRUE
            		
    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

   OR use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) 
to add attributes on Device Level (e.g.: `dicomDeviceName=dcm4chee-arc`) or on Application Entity Level (e.g: `dicomAETitle=DCM4CHEE`) 
of the Archive Configuration. 

One may refer to [Archive Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveDevice.html#id1) 
or [Archive Network AE](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveNetworkAE.html#id1)
to understand the description of attributes.

Refer [ISO-8601 Duration format](https://en.wikipedia.org/wiki/ISO_8601#Durations) for more know-how on Durations.

Go to the Control tab on Configuration page in archive UI and reload the configuration.

## Testing

### Required dcm4che Tools

- [ianscp](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-ianscp/README.md)
  simulating the Service Class Provider (SCP) for the Instance Available Notification (IAN) SOP Class.
- [storescu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescu/README.md)
  simulating the external object source (e.g. modality) STORESCU, from which objects are being received.
- [mppsscu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-mppsscu/README.md)
  simulating Service Class User (SCU) for the Modality Performed Procedure Step (MPPS) SOP Class and for the Verification SOP Class.
  
### Verification

1. Store a study on archive

          storescu -c DCM4CHEE@localhost:11112 /pathToStudy

2. Start IANSCP 

          ianscp -b IANSCP:11117

3. Send MPPS request (do this step if MPPS is supported by modality)

          mppsscu -c DCM4CHEE@localhost:11112 /pathToStudy

    Logs of N-CREATE and N-SET requests and responses in the `mppsscu` tool window
    
        11:04:22,294 INFO  - MPPSSCU->DCM4CHEE(1) << 1:N-CREATE-RQ[pcid=3
          cuid=1.2.840.10008.3.1.2.3.3 - Modality Performed Procedure Step SOP Class
          tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
        11:04:22,314 DEBUG - Command:
        (0000,0002) UI [1.2.840.10008.3.1.2.3.3] AffectedSOPClassUID
        (0000,0100) US [320] CommandField
        (0000,0110) US [1] MessageID
        (0000,0800) US [0] CommandDataSetType
        
        11:04:22,315 DEBUG - Dataset:
        (0008,0060) CS [CT] Modality
        (0008,1032) SQ [] ProcedureCodeSequence
        (0008,1120) SQ [] ReferencedPatientSequence
        (0010,0010) PN [COTTA^ANNA] PatientName
        (0010,0020) LO [SMS530102] PatientID
        (0010,0030) DA [19530102] PatientBirthDate
        (0010,0040) CS [f] PatientSex
        (0020,0010) SH [000001] StudyID
        (0040,0241) AE [MPPSSCU] PerformedStationAETitle
        (0040,0242) SH [] PerformedStationName
        (0040,0243) SH [] PerformedLocation
        (0040,0244) DA [19950602] PerformedProcedureStepStartDate
        (0040,0245) TM [000000.000000] PerformedProcedureStepStartTime
        (0040,0250) DA [] PerformedProcedureStepEndDate
        (0040,0251) TM [] PerformedProcedureStepEndTime
        (0040,0252) CS [IN PROGRESS] PerformedProcedureStepStatus
        (0040,0253) CS [PPS-1269606729] PerformedProcedureStepID
        (0040,0254) LO [] PerformedProcedureStepDescription
        (0040,0255) LO [] PerformedProcedureTypeDescription
        (0040,0260) SQ [] PerformedProtocolCodeSequence
        (0040,0270) SQ [1 Items] ScheduledStepAttributesSequence
        >Item #1
        >(0008,0050) SH [SMS000018] AccessionNumber
        >(0008,1110) SQ [] ReferencedStudySequence
        >(0020,000D) UI [1.3.12.2.1107.5.8.1.12345678.199508041416590859569] StudyInst
        >(0032,1060) LO [] RequestedProcedureDescription
        >(0040,0007) LO [] ScheduledProcedureStepDescription
        >(0040,0008) SQ [] ScheduledProtocolCodeSequence
        >(0040,0009) SH [] ScheduledProcedureStepID
        >(0040,1001) SH [] RequestedProcedureID
        (0040,0281) SQ [] PerformedProcedureStepDiscontinuationReasonCodeSequence
        (0040,0340) SQ [] PerformedSeriesSequence
        
        11:04:22,350 INFO  - MPPSSCU->DCM4CHEE(1) >> 1:N-CREATE-RSP[pcid=3, status=0H
          cuid=1.2.840.10008.3.1.2.3.3 - Modality Performed Procedure Step SOP Class
          iuid=2.25.113495504107423569215921616588351256550 - ?
          tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
        11:04:22,350 DEBUG - Command:
        (0000,0002) UI [1.2.840.10008.3.1.2.3.3] AffectedSOPClassUID
        (0000,0100) US [33088] CommandField
        (0000,0120) US [1] MessageIDBeingRespondedTo
        (0000,0800) US [257] CommandDataSetType
        (0000,0900) US [0] Status
        (0000,1000) UI [2.25.113495504107423569215921616588351256550] AffectedSOPInsta
        
        11:04:22,351 INFO  - MPPSSCU->DCM4CHEE(1) << 2:N-SET-RQ[pcid=3
          cuid=1.2.840.10008.3.1.2.3.3 - Modality Performed Procedure Step SOP Class
          iuid=2.25.113495504107423569215921616588351256550 - ?
          tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
        11:04:22,351 DEBUG - Command:
        (0000,0003) UI [1.2.840.10008.3.1.2.3.3] RequestedSOPClassUID
        (0000,0100) US [288] CommandField
        (0000,0110) US [2] MessageID
        (0000,0800) US [0] CommandDataSetType
        (0000,1001) UI [2.25.113495504107423569215921616588351256550] RequestedSOPInst
        
        11:04:22,351 DEBUG - Dataset:
        (0040,0250) DA [19950602] PerformedProcedureStepEndDate
        (0040,0251) TM [090759.370000] PerformedProcedureStepEndTime
        (0040,0252) CS [COMPLETED] PerformedProcedureStepStatus
        (0040,0281) SQ [0 Items] PerformedProcedureStepDiscontinuationReasonCodeSequen
        (0040,0340) SQ [1 Items] PerformedSeriesSequence
        >Item #1
        >(0008,0054) AE [] RetrieveAETitle
        >(0008,103E) LO [] SeriesDescription
        >(0008,1050) PN [] PerformingPhysicianName
        >(0008,1070) PN [] OperatorsName
        >(0008,1140) SQ [1 Items] ReferencedImageSequence
        >>Item #1
        >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.2] ReferencedSOPClassUID
        >>(0008,1155) UI [1.3.12.2.1107.5.8.1.12345678.199508041417220733405] Referenc
        >(0018,1030) LO [UNKNOWN] ProtocolName
        >(0020,000E) UI [1.3.12.2.1107.5.8.1.12345678.199508041416590860429] SeriesIns
        >(0040,0220) SQ [] ReferencedNonImageCompositeSOPInstanceSequence
        
        11:04:22,381 INFO  - MPPSSCU->DCM4CHEE(1) >> 2:N-SET-RSP[pcid=3, status=0H
          cuid=1.2.840.10008.3.1.2.3.3 - Modality Performed Procedure Step SOP Class
          iuid=2.25.113495504107423569215921616588351256550 - ?
          tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
        11:04:22,381 DEBUG - Command:
        (0000,0002) UI [1.2.840.10008.3.1.2.3.3] AffectedSOPClassUID
        (0000,0100) US [33056] CommandField
        (0000,0120) US [2] MessageIDBeingRespondedTo
        (0000,0800) US [257] CommandDataSetType
        (0000,0900) US [0] Status
        (0000,1000) UI [2.25.113495504107423569215921616588351256550] AffectedSOPInsta
        
4. After configured IAN timeout, one can see in the ianscp tool window that the Instance Availability notification has been received.
   
       11:04:23,762 INFO  - IANSCP<-DCM4CHEE(1) >> 1:N-CREATE-RQ[pcid=1
         cuid=1.2.840.10008.5.1.4.33 - Instance Availability Notification SOP Class
         iuid=2.25.234896505735354457492906814037360996250 - ?
         tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
       11:04:23,777 DEBUG - Command:
       (0000,0002) UI [1.2.840.10008.5.1.4.33] AffectedSOPClassUID
       (0000,0100) US [320] CommandField                                                                                                                                                                                                           
       (0000,0110) US [1] MessageID                                                                                                                                                                                                                
       (0000,0800) US [0] CommandDataSetType                                                                                                                                                                                                       
       (0000,1000) UI [2.25.234896505735354457492906814037360996250] AffectedSOPInsta                                                                                                                                                              
                                                                                                                                                                                                                                                   
       11:04:23,779 DEBUG - Dataset:                                                                                                                                                                                                               
       (0008,1111) SQ [1 Items] ReferencedPerformedProcedureStepSequence                                                                                                                                                                           
       >Item #1                                                                                                                                                                                                                                    
       >(0008,1150) UI [1.2.840.10008.3.1.2.3.3] ReferencedSOPClassUID                                                                                                                                                                             
       >(0008,1155) UI [2.25.113495504107423569215921616588351256550] ReferencedSOPIn                                                                                                                                                              
       >(0040,4019) SQ [] PerformedWorkitemCodeSequence                                                                                                                                                                                            
       (0008,1115) SQ [1 Items] ReferencedSeriesSequence                                                                                                                                                                                           
       >Item #1                                                                                                                                                                                                                                    
       >(0008,1199) SQ [1 Items] ReferencedSOPSequence                                                                                                                                                                                             
       >>Item #1                                                                                                                                                                                                                                   
       >>(0008,0054) AE [DCM4CHEE] RetrieveAETitle                                                                                                                                                                                                 
       >>(0008,0056) CS [ONLINE] InstanceAvailability                                                                                                                                                                                              
       >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.2] ReferencedSOPClassUID                                                                                                                                                                          
       >>(0008,1155) UI [1.3.12.2.1107.5.8.1.12345678.199508041417220733405] Referenc   
       
       11:04:23,780 INFO  - IANSCP<-DCM4CHEE(1) << 1:N-CREATE-RSP[pcid=1, status=0H
         cuid=1.2.840.10008.5.1.4.33 - Instance Availability Notification SOP Class
         iuid=2.25.234896505735354457492906814037360996250 - ?
         tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
       11:04:23,780 DEBUG - Command:
       (0000,0002) UI [1.2.840.10008.5.1.4.33] AffectedSOPClassUID
       (0000,0100) US [33088] CommandField
       (0000,0120) US [1] MessageIDBeingRespondedTo
       (0000,0800) US [257] CommandDataSetType
       (0000,0900) US [0] Status
       (0000,1000) UI [2.25.234896505735354457492906814037360996250] AffectedSOPInsta
       

## Monitoring IAN Tasks

Go to the `Menu->Monitoring` page and click on `Queues` tab. 
- Here you need to select `IAN Tasks` from `Queue` dropdown and may select one or more filters and query for the IAN tasks. 
You can also just get the `Count` of IAN tasks.
- You also have the option to `reschedule/cancel/delete` a single IAN Task (icons available against each task, hover for info) 
or use bulk operations on IAN tasks i.e `Reschedule all matching tasks/Cancel all matching tasks/Delete all matching tasks`.
- For doing bulk reschedule, one of the following status `COMPLETED/WARNING/FAILED/CANCELED` must always be selected in 
order to be able to see the option `Reschedule all matching tasks` in the `All actions` dropdown.
- For doing bulk cancel, one of the following status `SCHEDULED/IN PROCESS` must always be selected in order to be able
to see the option `Cancel all matching tasks` in the `All actions` dropdown.
- For doing bulk delete, one can select `Delete all matching tasks` in the `All actions` dropdown.
