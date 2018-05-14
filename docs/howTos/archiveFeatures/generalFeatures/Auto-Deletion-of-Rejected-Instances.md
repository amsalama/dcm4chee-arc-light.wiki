## Overview

This page explains how one can configure a scheduler to delete rejected instances (seen in `DCM4CHEE_TRASH` view) permanently.
The instances may have been rejected by user over UI or [Study Retention Policy](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Study-Retention-Policy) 
trigger.

## Configuration

### Using Archive UI
1. Go to `Menu->Configuration`, then on `Devices` page, `Edit` the `dcm4chee-arc` device. `Edit Extension` of `Device Extension`,
then `Edit Extension` of `Archive Device`.
2. Configure value for `Delete Rejected Polling Interval` as needed and `Save`.
3. Next got to `Child Objects` and select one or more `Rejection Note` for which you want this feature to be enabled.
In the attributes, configure value for `Delete Rejected Instance Delay` as needed. You may choose to also configure value 
for `Delete Rejected Note Delay` if you want to auto-delete the rejection note(s) as well. `Save` the configuration. 

### Using LDAP
One may either
- create a LDIF file (e.g.):

        version: 1
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: add
        add: dcmDeleteRejectedPollingInterval
        dcmDeleteRejectedPollingInterval: PT1M
        
        dn: dcmRejectionNoteLabel=Retention Expired,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: add
        add: dcmDeleteRejectedInstanceDelay
        dcmDeleteRejectedInstanceDelay: PT1M
        
        dn: dcmRejectionNoteLabel=Retention Expired,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: add
        add: dcmDeleteRejectionNoteDelay
        dcmDeleteRejectionNoteDelay: PT1M

        dn: dcmRejectionNoteLabel=Quality,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: add
        add: dcmDeleteRejectedInstanceDelay
        dcmDeleteRejectedInstanceDelay: PT1M
        
        dn: dcmRejectionNoteLabel=Quality,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: add
        add: dcmDeleteRejectionNoteDelay
        dcmDeleteRejectionNoteDelay: PT1M

        dn: dcmRejectionNoteLabel=Patient Safety,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: add
        add: dcmDeleteRejectedInstanceDelay
        dcmDeleteRejectedInstanceDelay: PT1M
        
        dn: dcmRejectionNoteLabel=Patient Safety,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: add
        add: dcmDeleteRejectionNoteDelay
        dcmDeleteRejectionNoteDelay: PT1M
        
        dn: dcmRejectionNoteLabel=Incorrect MWL Entry,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: add
        add: dcmDeleteRejectedInstanceDelay
        dcmDeleteRejectedInstanceDelay: PT1M
        
        dn: dcmRejectionNoteLabel=Incorrect MWL Entry,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: add
        add: dcmDeleteRejectionNoteDelay
        dcmDeleteRejectionNoteDelay: PT1M
        
    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) to add attributes on Application Entity Level (e.g: `dicomAETitle=DCM4CHEE`) in the Archive Configuration. 
 

Note : Above configuration only deletes the records from database. To actually delete the object(s) located on filesystem, 
`Purge Storage Polling Interval` (or `dcmPurgeStoragePollingInterval`, if using LDAP) should be configured on archive device level.  


One may refer to [Archive Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveDevice.html#id1) 
and [RejectionNote](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/rejectionNote.html#id1)
to understand the description of attributes.

Go to the Control tab on Configuration page in archive UI and reload the configuration.
