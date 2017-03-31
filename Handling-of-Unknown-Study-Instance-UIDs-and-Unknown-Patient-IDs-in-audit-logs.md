## Overview

Enabling this feature allows user to handle the scenarios/cases in emitted audit logs when there are unknown patient IDs and/or study instance UIDs in the archive. 

## Configuration

You may either
- create a LDIF file (e.g.):

        version: 1
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmAuditUnknownPatientID
        dcmAuditUnknownPatientID: <none>
        -
        
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmAuditUnknownStudyInstanceUID
        dcmAuditUnknownStudyInstanceUID: 1.2.40.0.13.1.15.110.3.165.1
        -
		
    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) to add attributes on Device level (e.g.: `dicomDeviceName=dcm4chee-arc`) in the Archive Configuration. 

One may refer to [Archive Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveDevice.html#id1) to understand the description of attributes.

Go to the Control tab in archive UI and reload your Archive configuration.

## Testing

You may store objects in the archive for example which do not have Patient IDs. Ensure that before you store the objects you add LDAP attribute `dcmAcceptMissingPatientID` and set its value to `YES`. Follow the rest of the configurations as explained [here](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Audit-Messages-for-different-DICOM-and-proprietary-services) to enable Audit logging feature and verify your above changes.