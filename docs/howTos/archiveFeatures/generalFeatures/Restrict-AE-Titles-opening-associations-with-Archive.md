## Overview
This feature can be used when one needs to limit the AE titles opening associations with the archive.
Enabling this feature ensures that not every AE title has access to store/retrieve the studies to/from the archive,
but only the ones configured have the access to do so.


## Configuration

### Using Archive UI
1. Go to `Menu->Configuration`. You will see the Devices page. Click on `Edit` of `dcm4chee-arc` device. Go to `Child objects` and select
`DCM4CHEE` from the dropdown of `Network AEs`.
2. Go to `Extensions` and click on `+` of `dcm4che Network AE Attributes` and add value in `Accepted Calling AE Title` field
and click `Save`. 

### Using LDAP
You may either
- create a LDIF file (e.g.):

        version: 1		
		dn: dicomAETitle=DCM4CHEE1,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
		changetype: add
		add: dcmAcceptedCallingAETitle
		dcmAcceptedCallingAETitle: Customer1RAD
		-
		
    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) to add attributes on Application Entity Level (e.g: `dicomAETitle=DCM4CHEE`) in the Archive Configuration. 

One may refer to [Network AE](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/dcmNetworkAE.html#id1) to understand the description of attributes.

Go to the Control tab in archive UI and reload your Archive configuration.

## Testing

1. Store objects to archive using storescu dcm4che tool as shown below

        storescu -b Customer1RAD -c DCM4CHEE@localhost:11112 /path_to_study.dcm
        
If you try storing objects without `-b` option you will notice that errors are thrown saying that
`rejected-permanent, source: 1 - service-user, reason: 3 - calling-AE-title-not-recognized`
        
2. For the study stored, try to retrieve it on similar lines using the storescp and movescu dcm4che tools as explained below
    a. Start the storescp tool as shown below 
        
        storescp -b STORESCP:11115 
        
    b. Retrieve object using movescu tool as shown below
        
        movescu -b Customer1RAD -c DCM4CHEE@localhost:11112 -m StudyInstanceUID=<StudyUID> --dest STORESCP

If you try retrieving objects without `-b` option you will notice that errors are thrown saying that
`rejected-permanent, source: 1 - service-user, reason: 3 - calling-AE-title-not-recognized`