Overview
--------
This feature can be enabled to store the text reports in incoming HL7 ORU^R01 messages as DICOM SRs in the archive.

Configuration
-------------
You may either
- create LDIF file

            version: 1
            dn: hl7ApplicationName=*,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
	    changetype: modify
	    add: dicomAETitle
	    dicomAETitle: DCM4CHEE

            dn: hl7ApplicationName=*,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
	    changetype: modify
	    add: hl7ImportReportTemplateURI
	    hl7ImportReportTemplateURI: ${jboss.server.temp.url}/dcm4chee-arc/hl7-oru2dsr.xsl

            dn: hl7ApplicationName=*,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
	    changetype: modify
	    add: hl7AcceptedMessageType
	    hl7AcceptedMessageType: ORU^R01

     and import it to the LDAP Server by using the ldapmodify command line utility.

- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) to add attributes on Archive Device level (e.g.: `dicomDeviceName=dcm4chee-arc`) or Archive HL7 Application level (eg.: `hl7ApplicationName=*`) in the Archive Configuration.

One may refer to [Archive Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveDevice.html#id1) and [Archive HL7 Application](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveHL7Application.html#id1) to understand the description of attributes.

Note : If dicomAETitle is not set in the Archive HL7 Application, HL7 Exception will be thrown with Acknowledge status as _**AE**_. Also pull the latest dcm4chee-arc-light code to get the updated stylesheets and  build your project. Then re-import the `dcm4chee-arc-conf-data-5.x.zip` in the `dicomVendorData` attribute on `dcm4chee-arc` device level.

Go to the Control tab in archive UI and reload your Archive configuration.

Testing
-------
We shall test this feature using dcm4che tools and archive UI.

1. Send a HL7 ORU^R01 message to archive

         hl7snd -c localhost:2575  /path_to_msg.hl7

2. Query for studies from Archive UI, and in the results you will find it with Modality description as SR. You can expand to object level and verify te attributes of object from file with the HL7 message that you sent to the archive.