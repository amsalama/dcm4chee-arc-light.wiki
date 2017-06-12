## Overview

This feature can be enabled to store the text reports in incoming HL7 ORU^R01 messages as DICOM SRs in the archive.

## Configuration

### Using Archive UI

1. Go to `Menu->Configuration`, then on `Devices` page, click on `Edit` of `dcm4chee-arc` device. Go to `Child Objects` and select an option 
from `HL7 Applications`.
2. Add value `ORU^R01` in `Accepted Message Type` if not present already and click `Save`. 
3. Next got to its `Èxtensions` and click on `Edit extension` of `Archive HL7 Application`. Enter value `DCM4CHEE` in `AE Title` field
and click `Save`.
4. By default on archive device extension level, `HL7 Import Report Template URI` is already present, if absent the one may add value to this field
as `${jboss.server.temp.url}/dcm4chee-arc/hl7-oru2dsr.xsl`.
5. Ensure that the stylesheets are present in your wildfly, by checking the `Vendor Device Data` field on device level. Go to `Devices` 
page, click on `Edit` of `dcm4chee-arc` device, `Upload` indicates that one does not have the stylesheets; one can find it in the 
distribution package under `ldap` folder as a zip file (dcm4chee-arc-conf-data-5.x.x.zip). 

### Using LDAP

One may either
- create LDIF file

        version: 1
        dn: hl7ApplicationName=*,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
	    changetype: modify
	    add: dicomAETitle
	    dicomAETitle: DCM4CHEE

        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
	    changetype: modify
	    add: hl7ImportReportTemplateURI
	    hl7ImportReportTemplateURI: ${jboss.server.temp.url}/dcm4chee-arc/hl7-oru2dsr.xsl

        dn: hl7ApplicationName=*,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
	    changetype: modify
	    add: hl7AcceptedMessageType
	    hl7AcceptedMessageType: ORU^R01

     and import it to the LDAP Server by using the ldapmodify command line utility.

- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) to add attributes on Archive Device level (e.g.: `dicomDeviceName=dcm4chee-arc`) or Archive HL7 Application level (eg.: `hl7ApplicationName=*`) in the Archive Configuration.

One may refer to [Archive Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveDevice.html#id1) and 
[Archive HL7 Application](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveHL7Application.html#id1) to understand the description of attributes.

Note : If dicomAETitle is not set in the Archive HL7 Application, HL7 Exception will be thrown with Acknowledge status as _**AE**_. 
Add `dicomVendorData` attribute on `dcm4chee-arc` device level, its value should be the zip file (dcm4chee-arc-conf-data-5.x.x.zip) which 
one can get from the distribution package under `ldap` folder.

Go to the Control tab in archive UI and reload the Archive configuration.

## Testing

Test this feature using dcm4che tools and archive UI.

1. Send a HL7 ORU^R01 message to archive

         hl7snd -c localhost:2575  /path_to_msg.hl7

2. Query for studies from Archive UI, and it is seen in the results with Modality description as SR. Expand to object level and verify te attributes of object from file with the HL7 message that was sent to the archive.