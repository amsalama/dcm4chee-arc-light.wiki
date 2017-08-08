## Overview
This feature can be used when the use case is such that there are multiple Application Entities which
need to store objects to a central archive, but one Application Entity should not be able to see the studies 
sent by the other Application Entities. 

## Configuration

### Using Archive UI
1. Go to `Menu->Configuration`, then on `Devices` page, `Edit` the `dcm4chee-arc` device. Go to `Child objects` and select
`DCM4CHEE` from the dropdown of `Network AEs`.
2. Next go to `Extensions` and `Edit extension` of `Network AE Extension`, then go to `Extensions` and `Edit Extension` 
of `Archive Network AE`. As per one's application needs, enter values in fields `Store Access Control ID`
and `Access Control ID` and `Save`.

### Using LDAP
One may either
- create a LDIF file (e.g.):

        version: 1
		dn: dicomAETitle=DCM4CHEE1,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
		changetype: add
		add: dcmStoreAccessControlID
		dcmStoreAccessControlID: Customer1
		-
		
		dn: dicomAETitle=DCM4CHEE2,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
		changetype: add
		add: dcmStoreAccessControlID
		dcmStoreAccessControlID: Customer2
		-

		dn: dicomAETitle=DCM4CHEE1,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
		changetype: add
		add: dcmAccessControlID
		dcmAccessControlID: Customer1
		-
		
		dn: dicomAETitle=DCM4CHEE2,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
		changetype: add
		add: dcmAccessControlID
		dcmAccessControlID: Customer2
		-
		
    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) to add attributes on Application Entity Level (e.g: `dicomAETitle=DCM4CHEE`) in the Archive Configuration. 

One may refer to [Archive Network AE](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveNetworkAE.html#id1) to understand the description of attributes.

Go to the Control tab in archive UI and reload the configuration.

## Testing

1. Store study1 to archive using `storescu` tool as shown below 

        storescu -c DCM4CHEE1@localhost:11112 /path_to_study1.dcm

2. Store study1 to archive using `storescu` tool as shown below 

        storescu -c DCM4CHEE2@localhost:11112 /path_to_study2.dcm

3. Go to archive UI and select `DCM4CHEE1` in the AE dropdown and query studies, one will notice that only `study1` is seen, but not `study2`.
Similarly, select `DCM4CHEE2` in the AE dropdown and query studies, one will notice that only `study2` is seen, but not `study1`.