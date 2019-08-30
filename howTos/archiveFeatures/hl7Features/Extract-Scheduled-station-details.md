## Overview
This feature helps the user to configure scheduled station AE titles and scheduled station names for incoming Modality Worklist HL7 Order 
feed messages. Note that if the incoming HL7 order message is of type OMI^O23 (HL7v2.5) and the IPC segment in it contains the scheduled 
station details as per the [link](http://www.hl7.eu/refactored/segIPC.html), then below configurations will not be applied. 
If the incoming HL7 order message is of type ORM^O01 (HL7v2.3), one may make use of LDAP attribute as mentioned 
[here](https://github.com/dcm4che/dcm4chee-arc-light/issues/599) to populate scheduled station AE title in ORC segment field 18.

## Configuration

Note : 
- Extraction of Scheduled station details can be configured on Archive Device level or on Archive HL7 Application Extension level. 
The values configured on Archive HL7 Application Extension level will overwrite values configured on Archive Device level.
- By default, the configuration already has a [default scheduled station](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Default-Scheduled-Station-for-HL7-Order-Messages)
- Ensure that one has [Vendor data](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Vendor-Data) on Archive Device level.

### Using Archive UI

1. Select the level on which the feature needs to be configured : 
    - To configure on Archive device level, go to `Menu->Configuration`, then on `Devices` page, `Edit` the 
    `dcm4chee-arc` device. Go to `Extensions` and `Edit extension` of `Device Extension`. Again go to its `Extensions` 
    and `Edit extension` of `Archive device`. Go to `Child Objects` and select `+` for adding `Scheduled Station for HL7 Order`. 
    - To configure on Archive HL7 application extension level, go to `Menu->Configuration`, then on `Devices` page and  
    `Edit` the `dcm4chee-arc` device. Go to `Extensions` and `Edit extension` of `Device Extension`. Go to `Child Objects` 
    and select the HL7 application for which this feature needs to be configured. Go to `Extensions` and `Edit extension` 
    of `Archive HL7 Application`. Go to `Child Objects` and select `+` for adding `Scheduled Station for HL7 Order`.
2. Enter values for mandatory fields `Name` and `Scheduled Station Device Reference` and any other optional fields and `Save`.

### Using LDAP

One may create a LDIF file and import it to the LDAP Server by using the _ldapmodify_ command line utility.
- To configure on Archive device level,

        
        version: 1
        
        dn: cn=Default Scheduled Station,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: hl7OrderScheduledStation
        cn: Default Scheduled Station
        hl7OrderScheduledStationDeviceReference: dicomDeviceName=scheduledstation,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        
        dn: cn=Test Scheduled Station,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: hl7OrderScheduledStation
        cn: Test Scheduled Station
        hl7OrderScheduledStationDeviceReference: dicomDeviceName=storescu,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        dcmProperty: ScheduledProcedureStepSequence.Modality=CR
        dcmRulePriority: 1

- To configure on Archive HL7 application extension level,


        version: 1
        
        dn: cn=Default Scheduled Station,hl7ApplicationName=*,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: hl7OrderScheduledStation
        cn: Default Scheduled Station
        hl7OrderScheduledStationDeviceReference: dicomDeviceName=scheduledstation,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        
        dn: cn=Test Scheduled Station,hl7ApplicationName=*,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: hl7OrderScheduledStation
        cn: Test Scheduled Station
        hl7OrderScheduledStationDeviceReference: dicomDeviceName=storescu,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        dcmProperty: ScheduledProcedureStepSequence.Modality=CR
        dcmRulePriority: 1


The _**hl7OrderScheduledStation**_ configuration shown above can be added on archive device level or archive HL7 application 
extension level. One may refer to [Scheduled Station for HL7 Order](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/hl7OrderScheduledStation.html#id1) 
to understand description of attributes.

Note : 

- For testing purpose _storescu_ dcm4che tool is configured against the attribute _hl7OrderScheduledStationDeviceReference_ 
in the _Test Scheduled Station_ configuration as can be seen above. One can change the value of this attribute but ensure 
that the device is present in one's LDAP configuration. If not present, then one needs to add the device and then reference 
it in the _hl7OrderScheduledStation_
- For testing the above configuration, an order feed message containing _modality_ as _CR_ is sent to the archive. 
Note that if priority is not set, then mwl item will also have the _scheduledstation device_ details set against it.

Go to the Control tab on Configuration page in archive UI and reload the configuration.

## Testing

1. Send an order feed message to archive using hl7snd tool

             hl7snd -c localhost:2575 \hl7messages\test.hl7

2. Using the archive UI, check the scheduled station details in MWL item attributes as shown below :

![mwlHL7_scheduledStation.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/mwlHL7_scheduledStation.png)