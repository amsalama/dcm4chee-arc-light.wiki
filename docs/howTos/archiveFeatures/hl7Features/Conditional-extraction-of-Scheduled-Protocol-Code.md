## Overview

This feature can be enabled when one wants to extract the Scheduled Protocol code in OBR segment field 4 either from  component 1 or component 4 in the incoming HL7 Order message.

## Configuration

### Using Archive UI

1. Go to `Menu->Configuration`, then on `Devices` page, click on `Edit` of `dcm4chee-arc` device. Go to `Child objects` and select `*` from
`HL7 Applications`.
2. Go to `Èxtensions` and click on `Edit extension` of `Archive HL7 Application`. Select a value from the `HL7 Schedule Protocol Code in Order`
dropdown as required by one's application needs and click `Save`.

### Using LDAP

One may either
- create LDIF file

       version: 1
            
       dn: hl7ApplicationName=*,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
       changetype: modify
       add: hl7ScheduledProtocolCodeInOrder
       hl7ScheduledProtocolCodeInOrder: OBR_4_1

     and import it to the LDAP Server by using the ldapmodify command line utility.

- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) to add attributes on Archive Device level (e.g.: `dicomDeviceName=dcm4chee-arc`) or Archive HL7 Application level (eg.: `hl7ApplicationName=*`) in the Archive Configuration.

One may refer to [Archive Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveDevice.html#id1) and [Archive HL7 Application](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveHL7Application.html#id1) to understand the description of attributes.

Note : Pull the latest dcm4chee-arc-light code to get the updated stylesheets and  build the project. Then re-import the `dcm4chee-arc-conf-data-5.x.zip` in the `dicomVendorData` attribute on `dcm4chee-arc` device level.

Go to the Control tab in archive UI and reload the Archive configuration.

## Testing

Test this feature using dcm4che tools and archive UI.

1. Send a HL7 Order message to archive

         hl7snd -c localhost:2575  /path_to_msg.hl7

2. Query for modality worklist entries from Archive UI, and verify the value of Scheduled Protocol Code Order 
(depending on the value of `hl7ScheduledProtocolCodeInOrder` in one's LDAP configuration) in the attributes of the MWL whether it is taken from 
component 1 or component 4 of field 4 of OBR segment in the HL7 Order message.