## Configuration

You may either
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
		
		dn: dicomAETitle=DCM4CHEE1,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
		changetype: add
		add: dcmAcceptedCallingAETitle
		dcmAcceptedCallingAETitle: Customer1RAD
		-
		
		dn: dicomAETitle=DCM4CHEE1,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
		changetype: add
		add: dcmAcceptedCallingAETitle
		dcmAcceptedCallingAETitle: Customer1RADRIS
		-
		
    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) to add attributes on Application Entity Level (e.g: `dicomAETitle=DCM4CHEE`) in the Archive Configuration. 

One may refer to [Network AE](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/networkAE.html#id1) and [Archive Network AE](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveNetworkAE.html#id1) to understand the description of attributes.

Go to the Control tab in archive UI and reload your Archive configuration.