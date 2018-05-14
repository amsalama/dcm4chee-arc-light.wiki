## Overview

An exporter is needed if one intends to `store` objects from archive to a remote destination using the `Export` queue. 
An `export` of objects can be done in two ways : 
- [Rule based](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Forwarding-of-received-instances) 
- [UI triggered DICOM export](https://github.com/dcm4che/dcm4chee-arc-light/wiki/UI-Triggered-DICOM-Export)

## Configuration

Ensure to create a [Remote AE](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Remote-Application-Entities) for destination 
(i.e. in the below explained case it is `STORESCP`).

### Using Archive UI

There are two ways to Create an `Exporter` using the `Configuration` page of Archive UI.

1. Create Exporter Wizard : Go to `Menu->Configuration`, then on `Devices` page click on `More Functions` and select 
`Create Exporter`. Select the archive device to which Exporter needs to be connected to. Next, by clicking on `Exporter` 
section, enter the values for `Exporter ID`, `URI` (eg. `dicom:STORESCP`. Note that `STORESCP` here is the Remote AE 
acting as destination.) and `Queue Name` and `Application Entity (AE) title` and one or more optional values and click `Apply`. 
If one wants to add more optional values to the `Exporter`, click on `Edit` of the `dcm4chee-arc` device. Go to `Extensions` 
and `Edit extension` of `Device Extension`. Again go to its `Extensions` and `Edit extension` of `Archive Device`. Go to 
its `Child objects` and select the `Exporter` you just created from the list of `Exporter Descriptor`. You may add values 
as needed for the optional properties.

2. Create Exporter via Configurator : Go to `Menu->Configuration`, then on `Devices` page click on `Edit` of the 
`dcm4chee-arc` device. Go to `Extensions` and `Edit extension` of `Device Extension`. Again go to its `Extensions` and 
`Edit extension` of `Archive Device`. Go to its `Child objects` and select `+ Add a new Exporter` against the field 
`Exporter Descriptor`. Enter the values for `Exporter ID`, `URI` (eg. `dicom:STORESCP`. Note that `STORESCP` here is the 
Remote AE acting as destination.), `Queue Name` and `Application Entity (AE) title` and one or more optional values and click `Save`.

### Using LDAP

One may either
- create a LDIF file (e.g.):


        version: 1
        # The Exporter object, specifies the type and destination of the export,
        # which local AE shall perform the forward, and which JMS Queue shall be used to queue Export
        # Tasks ready to be performed, and optionally to defer the export to specified times
        dn: dcmExporterID=STORESCP,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmExporter
        dcmExporterID: STORESCP
        dcmURI: dicom:STORESCP
        dicomAETitle: DCM4CHEE
        dcmQueueName: Export1
        dicomDescription: Generic DICOM Exporter (Unrejected Instances & Rejection Notes except Retention Expired)
        # defer export after business hours (between 6 pm and 6 am, or at any time on Saturday and Sunday)
        #dcmSchedule: hour=18-6 dayOfWeek=*
        #dcmSchedule: hour=* dayOfWeek=0,6
        
    
   and import it to the LDAP Server by using the _ldapadd_ command line utility or the _LDIF Import..._ function of
[Apache Directory Studio](https://directory.apache.org/studio/) 

- or directly use the _New Entry..._ function to create corresponding _Exporter_ entries.

Note that `STORESCP` mentioned in the `dcmURI` is acting as the destination of objects exported from the archive.

Note that some of the attributes in the above example have been commented out; these only show the possible configurations 
(one may choose to add them or set with different values based on one's application needs) related to schedules and properties.

One may refer to [Exporter Descriptor](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exporter.html#id1) 
to understand the description of attributes.

Go to the Control tab on Configuration page in archive UI and reload the configuration.