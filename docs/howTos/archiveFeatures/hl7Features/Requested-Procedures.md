## Overview
One can use this feature when there is need to notify the configured HL7 receivers about changes of status of requested procedures. 
These changes in requested procedures may be triggered by MPPS or when study is completely received. One needs to note that, if this notification 
is to be sent on Study Receive trigger, then there should be modality worklist entries referencing this study already in the archive.

## Configuration

Add a [HL7 Receiver](https://github.com/dcm4che/dcm4chee-arc-light/wiki/HL7-Receiver) if not configured already.

### Using Archive UI

1. Go to `Menu->Configuration`, then on `Devices` page, `Edit` the `dcm4chee-arc` device.Go to `Extensions` and 
`Edit extension` of `Device Extension`. Again go to its `Extensions` and `Edit extension` of `Archive Device`.
2. Enter values in fields `HL7 Procedure Status Update Task Polling Interval`, `HL7 Procedure Status Update Tasks Fetch Size`, 
`HL7 Procedure Status Update Sending Application` and `HL7 Procedure Status Update Receiving Application` as shown below.
3. As explained above, if one wants this synchronization to be done on :

    a. MPPS trigger : Set values for fields `HL7 Procedure Status Update Timeout` and `HL7 Procedure Status Update On Timeout`.
    
    b. Study Receive trigger : Set value for field `HL7 Procedure Status Update Delay`
    
and `Save`.

### Using LDAP

Common configuration for MPPS or Study receive triggered notification : 

One may create a LDIF file and import it to the LDAP Server by using the _ldapmodify_ command line utility.

        version: 1
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: hl7PSUTaskPollingInterval
        hl7PSUTaskPollingInterval: PT1M

        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: hl7PSUTaskFetchSize
        hl7PSUTaskFetchSize: 10

        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: hl7PSUSendingApplication
        hl7PSUSendingApplication: *|*

        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: hl7PSUReceivingApplication
        hl7PSUReceivingApplication: HL7RCV|DCM4CHEE

1. MPPS Triggered

        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: hl7PSUTimeout
        hl7PSUTimeout: PT1M

        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: hl7PSUOnTimeout
        hl7PSUOnTimeout: TRUE

2. Study receive Triggered

        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: hl7PSUDelay
        hl7PSUDelay: PT1M


- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) to add attributes on Device Level (e.g.: `dicomDeviceName=dcm4chee-arc`) or on Application Entity Level (e.g: `dicomAETitle=DCM4CHEE`) of the Archive Configuration.

Refer [ISO-8601 Duration format](https://en.wikipedia.org/wiki/ISO_8601#Durations) for more know-how on Durations.

One may refer to [Archive Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveDevice.html#id1) and 
[Archive Network AE](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveNetworkAE.html#id1) to understand the description of attributes.

Go to the Control tab in archive UI and reload the configuration.

## Testing

One can test this feature using dcm4che tools.

**MPPS Triggered**

1. Start the HL7 receiver using hl7rcv tool.
         
            hl7rcv -b 2576

2. Send study to archive using storescu tool.

            storescu  -c  DCM4CHEE@localhost:11112  /study.dcm

3. Send the MPPS to the archive using mppsscu tool. Ensure that PlacerOrderNumberImagingServiceRequest and FillerOrderNumberImagingServiceRequest are present in the ScheduledStepAttributesSequence in MPPS that is being sent to the archive.

            mppsscu  -c  DCM4CHEE@localhost:11112  /mpps.dcm

4. After the configured _hl7PSUTimeout_ and _hl7PSUTaskPollingInterval_, it can be seen in the hl7rcv tool window that the OMG^O19 notification has been received.

**Study receive Triggered**

1. Start the HL7 receiver using hl7rcv tool.
         
            hl7rcv -b 2576

2. Send study (which has MWL items referenced in archive) to archive using storescu tool.

            storescu  -c  DCM4CHEE@localhost:11112  /study.dcm

3. After the configured _hl7PSUDelay_ and _hl7PSUTaskPollingInterval_, it can be seen in the hl7rcv tool window that the OMG^O19 notification has been received.