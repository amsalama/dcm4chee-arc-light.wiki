Overview
--------
User has the choice to configure one or more storage directories as per his application needs.
In cases where the disks may be full or where one wants to store parallely when there are multiple concurrent or sequential associations to the archive,
then one may add more than one storage directory.  

The storage directories can be referenced on Archive device level for : 
 
- Series Metadata Storage
 
The storage directories can be referenced on Application Entity level for one or both of the below purposes : 
 
- Object Storage
- Metadata Storage
 
User has the option to reference the same storage descriptor for all three purposes or may choose to create different storage descriptors and 
reference one for each type of storage purpose. This can be seen in sample configuration file provided by the archive.

Using Archive UI
----------------

1. Go to `Menu -> Configuration`, you will see the `Devices` page. Click on `Edit Device` symbol of `dcm4chee-arc` device.
2. Go to `Extensions` and click on `Edit Extension` of `Archive Device`.
3. Then next go to its `Child Objects` and click on `+ (Add)` of the `Storage Descriptor` field.
4. Enter values for mandatory fields `Storage ID` and `Storage URI`. You may choose to add values in other fields as well as required. Click on Save.
5. Depending on your application needs, you may choose to reference this storage directory on Archive device level for storing series metadata
and/or reference this storage directory on Application Entity level for storing metadata and/or object storage.
6. To reference the storage directory on Archive device level for `Series Metadata Storage` purpose, go back to the `Device` page
and click on `Edit Device` symbol of `dcm4chee-arc` device. Go to `Extensions` and click on `Edit Extension` of `Archive Device`.
Click on `+ (Add)` of the `Series Metadata Storage ID` field. Enter the value of Storage ID that you used while creating the Storage Descriptor
in Step 4.
7. To reference the storage directory on Application Entity level for `Object Storage` and/or `Metadata Storage` purpose, go back to `dcm4chee-arc` device level 
and click on `Child Objects`. Select the `AE` which should reference this storage directory from `Network AEs`. Go to its `Extensions` and 
click on `Edit Extension` of `Archive Network AE` field. Click on `+ (Add)` of `Object Storage ID` and/or `Metadata Storage ID` fields
Enter the value of Storage ID that you used while creating the Storage Descriptor in Step 4.


Using LDAP
----------

In default configuration, there is one File System Storage configured with

Attribute | Value
--- | ---
dcmStorageID | fs1
dcmURI | ${jboss.server.data.url}/fs1/
dcmProperty | pathFormat={now,date,yyyy/MM/dd}/{0020000D,hash}/{0020000E,hash}/{00080018,hash}
dcmProperty | checkMountFile=NO_MOUNT
dcmInstanceAvailability | ONLINE
dcmDigestAlgorithm | MD5

and referenced on Device level.

You may modify the Storage Directory Path by
- either create a LDIF file (e.g.):

        version: 1
        dn: dcmStorageID=fs1,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        dcmInstanceAvailability: ONLINE
        dcmProperty: pathFormat={now,date,yyyy/MM/dd}/{0020000D,hash}/{0020000E,hash}/{00080018,hash}
        dcmProperty: checkMountFile=NO_MOUNT
        dcmDigestAlgorithm: MD5
        objectClass: dcmStorage
        dcmStorageID: fs1
        dcmURI: ${jboss.server.data.url}/fs1/

    and import it to the LDAP Server by using the _ldapmodify_ command line utility

- or use the _Edit Value_ function of [Apache Directory Studio](https://directory.apache.org/studio/).

You may reference this storage directory on Archive Device level (for Series Metadata Storage purpose) and/or
on Application Entity level (for Object Storage and/or Metadata Storage purpose)

You may modify the Storage Directory Path by
- either create a LDIF file (e.g.):

        version: 1
        dn: dicomAETitle=DCM4CHEE,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmObjectStorageID
        dcmObjectStorageID: fs1

        dn: dicomAETitle=DCM4CHEE,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmMetadataStorageID
        dcmMetadataStorageID: fs1
        
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmSeriesMetadataStorageID
        dcmSeriesMetadataStorageID: fs1
        
    and import it to the LDAP Server by using the _ldapmodify_ command line utility

- or use the _Add Value_ function of [Apache Directory Studio](https://directory.apache.org/studio/).


Go to the Control tab in archive UI and reload your Archive configuration.