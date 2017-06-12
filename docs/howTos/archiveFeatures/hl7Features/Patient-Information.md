## Overview

This feature allows the user to synchronize other systems (capable of receiving HL7 messages) whenever below RESTful trigger events are 
received by the archive : 

- Create Patient by [system generated data](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui/src/main/webapp/schema/swagger.json#!/IOCM45RS/CreatePatient) or [user entered data](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui/src/main/webapp/schema/swagger.json#!/IOCM45RS/UpdatePatient)
- [Update Patient](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui/src/main/webapp/schema/swagger.json#!/IOCM45RS/UpdatePatient)
- Change Patient ID using [Update Patient](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui/src/main/webapp/schema/swagger.json#!/IOCM45RS/UpdatePatient) or [Change Patient ID](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui/src/main/webapp/schema/swagger.json#!/IOCM45RS/ChangePatientID)
- [Merge multiple Patients](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui/src/main/webapp/schema/swagger.json#!/IOCM45RS/MergePatients), [Merge single Patient](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui/src/main/webapp/schema/swagger.json#!/IOCM45RS/MergePatient)


## Configuration

### Using Archive UI

1. Go to `Menu->Configuration`, then on `Devices` page, click on `Edit` of `dcm4chee-arc` device. Go to `Extensions` and click on `Edit extension` 
of `Archive Device`.
2. Enter values in fields `HL7 ADT Sending Application` and `HL7 ADT Receiving Application` as shown below. Click `Save`.

### Using LDAP

One may either
- create LDIF file

           version: 1
           dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
           changetype: modify
           add: hl7ADTSendingApplication
           hl7ADTSendingApplication: *|*

           dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
           changetype: modify
           add: hl7ADTReceivingApplication
           hl7ADTReceivingApplication: HL7RCV|DCM4CHEE

     and import it to the LDAP Server by using the ldapmodify command line utility.

- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) to add attributes on Archive Device level (e.g.: `dicomDeviceName=dcm4chee-arc`) in the Archive Configuration.

One may refer to [Archive Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveDevice.html#id1) to understand the description of attributes.

## Testing

1. Start the hl7rcv tool

        hl7rcv -b 2576

2. Trigger any of the above RESTful services to the archive and check in the hl7rcv tool window. It can be seen that corresponding ADT messages 
have been received.
