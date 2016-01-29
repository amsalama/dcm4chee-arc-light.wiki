## Configuration

To configure access control based on Archive AEs, you have to add new attribute on Application Entity level _**dcmStoreAccessControlID**_  in your LDAP configuration using the New Attribute function (or Ctrl+Shift++) of [Apache Directory Studio](https://directory.apache.org/studio/)

````
dn: dicomAETitle=DCM4CHEE1,dicomDeviceName=dcm4chee,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
changetype: add
add: dcmStoreAccessControlID
dcmStoreAccessControlID: Customer1

dn: dicomAETitle=DCM4CHEE2,dicomDeviceName=dcm4chee,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
changetype: add
add: dcmStoreAccessControlID
dcmStoreAccessControlID: Customer2
````
Setting the above attribute indicates that Customer1 is allowed to store studies/series/objects only using DCM4CHEE1 AE title. Similarly Customer2 can store to the archive only using DCM4CHEE2 AE title

You may also add another attribute on Application Entity level, _**dcmAccessControlID**_ as shown below

````
dn: dicomAETitle=DCM4CHEE1,dicomDeviceName=dcm4chee,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
changetype: add
add: dcmAccessControlID
dcmAccessControlID: Customer1

dn: dicomAETitle=DCM4CHEE1,dicomDeviceName=dcm4chee,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
changetype: add
add: dcmAccessControlID
dcmAccessControlID: Customer2
````

This indicates that Customer1 is allowed to access the objects/studies only which he stored using DCM4CHEE1. Multiple values may be added to this attribute. As shown above Customer2 is also allowed to access objects/studies using DCM4CHEE1 AE title. If this attribute is not set, then anyone can access the studies/objects using DCM4CHEE1 AE title

Another attribute which may be added on Application Entity level is _**dcmAcceptedCallingAETitle**_. By doing so one achieves tighter control over which AE titles are opening the association requests with the archive while doing store/retrieve of objects/studies.
````
dn: dicomAETitle=DCM4CHEE1,dicomDeviceName=dcm4chee,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
changetype: add
add: dcmAcceptedCallingAETitle
dcmAcceptedCallingAETitle: Customer1RAD

dn: dicomAETitle=DCM4CHEE1,dicomDeviceName=dcm4chee,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
changetype: add
add: dcmAcceptedCallingAETitle
dcmAcceptedCallingAETitle: Customer1RADRIS
````
In the above example, Customer1 can do a store/retrieve of objects/studies on archive only using the Accepted Calling AE titles i.e. Customer1RAD and Customer1RADRIS. Multiple values can be added to this attribute as required for the application.