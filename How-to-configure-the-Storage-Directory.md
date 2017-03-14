At default configuration, there is one File System Storage configured with

Attribute | Value
--- | ---
dcmStorageID | fs1
dcmURI | file:///var/local/dcm4chee-arc/fs1/
dcmProperty | pathFormat={now,date,yyyy/MM/dd}/{0020000D,hash}/{0020000E,hash}/{00080018,hash}
dcmRetrieveAET | DCM4CHEE
dcmRetrieveAET | DCM4CHEE_ADMIN

and referenced on Device level.

You may modify the Storage Directory Path by
- either create a LDIF file (e.g.):

        version: 1
        dn: dcmStorageID=fs1,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        replace: dcmURI
        dcmURI: file:///E:/dcm4chee-arc/fs1/

    and import it to the LDAP Server by using the _ldapmodify_ command line utility

- or use the _Edit Value_ function of [Apache Directory Studio](https://directory.apache.org/studio/).

Go to the Control tab in archive UI and reload your Archive configuration.

Configure multiple storage directories
--------------------------------------
In cases where the disks may be full, one may add more than one storage directory. An example ldif file indicating the storage id as fs2 is shown below which may be imported in one's LDAP configuration. 

You may modify the Storage Directory Path by
- either create a LDIF file (e.g.):

        version: 1
        dn: dcmStorageID=fs2,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmStorage
        dcmStorageID: fs2
        dcmURI: file:///E:/dcm4chee-arc/fs2/
        dcmProperty: pathFormat={now,date,yyyy/MM/dd}/{0020000D,hash}/{0020000E,hash}/{00080018,hash}
        dcmRetrieveAET: DCM4CHEE
        dcmRetrieveAET: DCM4CHEE_ADMIN

    and import it to the LDAP Server by using the _ldapmodify_ command line utility

- or use the _Edit Value_ function of [Apache Directory Studio](https://directory.apache.org/studio/).

Also on the archive device level / application entity level, one should change the value of _**dcmStorageID**_ from fs1 to fs2 pointing to the new storage directory configured.

You may either
- create a LDIF file (e.g.):

         version: 1
         dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
         changetype: modify
         replace: dcmStorageID
         dcmStorageID: fs2

    and import it to the LDAP Server by using the _ldapmodify_ command line utility

- or use the _Edit Value_ function of [Apache Directory Studio](https://directory.apache.org/studio/).

One may refer to [Storage Descriptor](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/storage.html#id1) to understand the description of attributes.

Go to the Control tab in archive UI and reload your Archive configuration.