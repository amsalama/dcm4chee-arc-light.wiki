## Overview

One can use this feature when there is need to notify the configured HL7 receivers whenever below RESTful services of the 
archive are used : 

- Create Patient by [system generated data](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/swagger.json#/IOCM-RS/CreatePatient) or [user entered data](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/swagger.json#/IOCM-RS/UpdatePatient)
- [Update Patient attributes](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/swagger.json#/IOCM-RS/UpdatePatient)
- Change Patient ID using [Update Patient](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/swagger.json#/IOCM-RS/UpdatePatient) or [Change Patient ID](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/swagger.json#/IOCM-RS/ChangePatientID)
- Merge [one](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/swagger.json#/IOCM-RS/MergePatient) or [more](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/swagger.json#/IOCM-RS/MergePatients) patients.

## Configuration

Add a [HL7 Receiver](https://github.com/dcm4che/dcm4chee-arc-light/wiki/HL7-Receiver) if not configured already.
Upload [Vendor Data](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Vendor-Data) if not already uploaded.

### Using Archive UI

1. Go to `Menu->Configuration`, then on `Devices` page, `Edit` the `dcm4chee-arc` device. Go to `Extensions` and 
`Edit extension` of `Device Extension`. Again go to its `Extensions` and `Edit extension` of `Archive Device`.
2. Enter values in fields `HL7 ADT Sending Application` and `HL7 ADT Receiving Application` as shown below and `Save`.

### Using LDAP

One may create a LDIF file and import it to the LDAP Server by using the _ldapmodify_ command line utility.

           version: 1
           dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
           changetype: modify
           add: hl7ADTSendingApplication
           hl7ADTSendingApplication: *|*

           dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
           changetype: modify
           add: hl7ADTReceivingApplication
           hl7ADTReceivingApplication: HL7RCV|DCM4CHEE

- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) to add attributes on Archive Device level (e.g.: `dicomDeviceName=dcm4chee-arc`) in the Archive Configuration.

One may refer to [Archive Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveDevice.html#id1) to understand the description of attributes.

## Testing

1. Start the hl7rcv tool

        hl7rcv -b 2576

2. Trigger any of the above RESTful services to the archive and check in the hl7rcv tool window. It can be seen that corresponding ADT messages 
have been received.
