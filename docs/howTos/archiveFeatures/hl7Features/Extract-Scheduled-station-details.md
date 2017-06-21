## Overview
This feature helps the user to configure scheduled station AE titles and scheduled station names for incoming Modality Worklist HL7 Order 
feed messages. Note that if the incoming HL7 order message is of type OMI^O23 (HL7v2.5) and the IPC segment in it contains the scheduled 
station details as per the [link](http://www.hl7.eu/refactored/segIPC.html), then below configurations will not be applied. 
If the incoming HL7 order message is of type ORM^O01 (HL7v2.3), one may make use of LDAP attribute as mentioned 
[here](https://github.com/dcm4che/dcm4chee-arc-light/issues/599) to populate scheduled station AE title in ORC segment field 18.

## Configuration

### Using Archive UI

Note : By default, the configuration already has an `unknown` device, which would be used as default scheduled station when the information related to the Scheduled Station Name and AE Title is not present in incoming HL7 order messages or when there are no hl7OrderScheduledStation rules defined. Refer Note 9 on page 109 of [specification](http://ihe.net/uploadedFiles/Documents/Eye_Care/IHE_EyeCare_TF_Vol2.pdf)
1. Go to `Menu->Configuration`, then on `Devices` page, click on `Edit` of `dcm4chee-arc` device. Go to `Extensions` and click on 
`Edit extension` of `Archive device`. Go to `Child Objects` and click on `+` of `Scheduled Station for HL7 Order`.
2. Enter values for mandatory fields `Name` and `Scheduled Station Device Reference` and any other optional fields and click `Save`.

### Using LDAP

One may create a LDIF file and import it to the LDAP Server by using the _ldapmodify_ command line utility.

        version: 1
        
        dn: dicomDeviceName=unknown,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dicomDevice
        dicomDeviceName: unknown
        dicomInstalled: TRUE
        
        dn: cn=dicom,dicomDeviceName=unknown,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dicomNetworkConnection
        dicomHostname: localhost
        cn: dicom
        dicomPort: 104
        
        dn: dicomAETitle=UNKNOWN,dicomDeviceName=unknown,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dicomNetworkAE
        dicomAETitle: UNKNOWN
        dicomAssociationAcceptor: TRUE
        dicomAssociationInitiator: TRUE
        dicomNetworkConnectionReference: cn=dicom,dicomDeviceName=unknown,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        
        dn: cn=Default Scheduled Station,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: hl7OrderScheduledStation
        cn: Default Scheduled Station
        hl7OrderScheduledStationDeviceReference: dicomDeviceName=unknown,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        
        dn: cn=Test Scheduled Station,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: hl7OrderScheduledStation
        cn: Test Scheduled Station
        hl7OrderScheduledStationDeviceReference: dicomDeviceName=storescu,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        dcmProperty: ScheduledProcedureStepSequence.Modality=CR
        dcmRulePriority: 1

The _**hl7OrderScheduledStation**_ configuration shown above can be added on archive device level or archive HL7 application extension level. One may refer to [Scheduled Station for HL7 Order](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/hl7OrderScheduledStation.html#id1) to understand description of attributes.

Note : 

- For testing purpose _storescu_ dcm4che tool is configured against the attribute _hl7OrderScheduledStationDeviceReference_ in the _Test Scheduled Station_ configuration as can be seen above. One can change the value of this attribute but ensure that the device is present in one's LDAP configuration. If not present, then one needs to add the device and then reference it in the _hl7OrderScheduledStation_
- For testing the above configuration, an order feed message containing _modality_ as _CR_ is sent to the archive. Note that if priority is not set, then mwl item will also have the _unknown device_ details set against it.

Go to the Control tab in archive UI and reload the configuration.

## Testing

1. Send an order feed message to archive using hl7snd tool

             hl7snd -c localhost:2575 \hl7messages\test.hl7

2. Using the archive UI, check the scheduled station details in MWL item attributes.

[[images/mwlHL7_scheduledStation.png]]
