One may change the default AE Title(s) of the Archive: `DCM4CHEE`, `DCM4CHEE_ADMIN`, `DCM4CHEE_TRASH` by either:

Using Archive UI
----------------
1. Go to `Menu -> Configuration`, then on `Devices` page, click on the `Edit device` icon for the `dcm4chee-arc` device.
2. Go to `Child Objects` and select the application entity whose AE Title is to be changed. 
3. Change the value in the `AE Title` field and click on Save.

Using LDAP
----------
One may 
- create a LDIF file (e.g.):

        version: 1
        # LDIF for modifying the AE Title of the Archive
        # Adjust Base DN (dc=dc=dcm4che,dc=org), Device name (dcm4chee-arc), previous AE Title (DCM4CHEE),
        # new AE Title (MY_AE) before import it into the LDAP server
        dn: dicomAETitle=DCM4CHEE,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        newrdn: dicomAETitle=MY_AE
        deleteoldrdn: 1
        newsuperior: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org

    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

- or use the _Rename Entry..._ function of [Apache Directory Studio](https://directory.apache.org/studio/).

One should also rename the corresponding entry in the Unique AE Titles Registry (e.g.):

        dn: dicomAETitle=DCM4CHEE,cn=Unique AE Titles Registry,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: moddn
        newrdn: dicomAETitle=MY_AE
        deleteoldrdn: 1
        newsuperior: cn=Unique AE Titles Registry,cn=DICOM Configuration,dc=dcm4che,dc=org

Go to the Control tab in archive UI and reload the Archive configuration.
