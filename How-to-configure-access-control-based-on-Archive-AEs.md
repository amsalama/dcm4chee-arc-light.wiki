## Configuration

To configure access control based on Archive AEs, you have to add new attribute on device level  _**dcmMaxAccessTimeStaleness**_ in your LDAP configuration using the New Attribute function (or Ctrl+Shift++) of [Apache Directory Studio](https://directory.apache.org/studio/)

````
dn: dicomDeviceName=dcm4chee,cn=Devices,cn=DICOM Configuration,dc=example,dc=com
changetype: modify
add: dcmMaxAccessTimeStaleness
dcmMaxAccessTimeStaleness: PT5H
````
By setting this property system checks the difference between the current accessed time and this value (in above example set to 5 hours). If the difference is larger than the last study access time only then the access time in study table is updated. The benefit of setting this property is that, for eg. if a study has 10000 instances then the access time in study table is updated only once instead of 10000 times, which also saves the expensive db operations.
The value of this property can be set as required by your application.

