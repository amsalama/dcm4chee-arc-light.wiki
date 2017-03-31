## Overview

This feature helps user decide whether the Patient Information (i.e Patient ID and Patient Name) sent out in System and/or Audit logs should be hashed or not. 

## Configuration

You may either
- create a LDIF file (e.g.):

        version: 1
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmShowPatientInfoInSystemLog
        dcmShowPatientInfoInSystemLog: HASH_NAME_AND_ID
        -
        
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmShowPatientInfoInAuditLog
        dcmShowPatientInfoInAuditLog: HASH_NAME
        -
		
    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) to add attributes on Device level (e.g.: `dicomDeviceName=dcm4chee-arc`) in the Archive Configuration. 

One may refer to [Archive Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveDevice.html#id1) to understand the description of attributes.

Go to the Control tab in archive UI and reload your Archive configuration.

You can verify your changes in the outgoing audit messages as described [here](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Audit-Messages-for-different-DICOM-and-proprietary-services) and/or your Wildfly system server logs.