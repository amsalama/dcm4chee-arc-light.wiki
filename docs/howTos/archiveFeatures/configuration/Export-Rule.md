## Overview

An Export Rule is needed when one wants to export the objects to a destination, as they are received by the archive, without 
having the need to manually export the objects using UI and RESTful services. One may refer 
[Rule based export](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Forwarding-of-received-instances).

## Configuration

### Using Archive UI

An `Export Rule` may be created on : 
- Archive Device level - to forward instances received by **any** Application Entity of the Archive : 
    
    Go to `Menu->Configuration`, then on `Devices` page click on `Edit` of the `dcm4chee-arc` device. Go to `Extensions` 
and `Edit extension` of `Device Extension`. Again go to its `Extensions` and `Edit extension` of `Archive Device`. Go to 
its `Child objects` and select `+ Add a new Export Rule` against the field `Export Rule`. Enter the values for `Name`, 
`Attribute Entity`, `Exporter ID` and one or more optional values and click `Save`.

OR

- Application Entity level - to forward instances received by **this** Application Entity of the Archive

    Go to `Menu->Configuration`, then on `Devices` page click on `Edit` of the `dcm4chee-arc` device. Go to its `Child Objects` 
and select an `Application Entity` from the `Network AEs` dropdown. Go to `Extensions` and `Edit extension` of 
`Network AE Extension`. Again go to its `Extensions` and `Edit extension` of `Archive Network AE`. Go to its 
`Child objects` and select `+ Add a new Export Rule` against the field `Export Rule`. Enter the values for `Name`, 
`Attribute Entity`, `Exporter ID` and one or more optional values and click `Save`.

### Using LDAP

One may either create a LDIF file to add attributes either on : 
- Archive Device level (e.g.):


        version: 1
        # Sample configuration for forwarding of received instances
        
        # The Export Rule specifies on which entity level the export shall be triggered, how long the export shall be
        # delayed after the receive of the last instance of the entity, and optionally additional conditions which
        # have to be matched by the instance to trigger the export
        dn: cn=Forward to STORESCP,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmExportRule
        cn: Forward to STORESCP
        dcmEntity: Series
        dcmDuration: PT1M
        dcmExporterID: STORESCP
        # Only export CT and MR Series received by DCM4CHEE from FORWARD between Monday and Friday
        #dcmProperty: ReceivingApplicationEntityTitle=DCM4CHEE
        #dcmProperty: SendingApplicationEntityTitle=FORWARD
        #dcmProperty: Modality=CT|MR
        #dcmSchedule: dayOfWeek=1-5

OR

- Archive AE level (e.g.):


        version: 1
        # Sample configuration for forwarding of received instances
        
        # The Export Rule specifies on which entity level the export shall be triggered, how long the export shall be
        # delayed after the receive of the last instance of the entity, and optionally additional conditions which
        # have to be matched by the instance to trigger the export
        dn: cn=Forward to STORESCP,dicomAETitle=DCM4CHEE,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmExportRule
        cn: Forward to STORESCP
        dcmEntity: Series
        dcmDuration: PT1M
        dcmExporterID: STORESCP
        # Only export CT and MR Series received by DCM4CHEE from FORWARD between Monday and Friday
        #dcmProperty: ReceivingApplicationEntityTitle=DCM4CHEE
        #dcmProperty: SendingApplicationEntityTitle=FORWARD
        #dcmProperty: Modality=CT|MR
        #dcmSchedule: dayOfWeek=1-5


   and import it to the LDAP Server by using the _ldapadd_ command line utility or the _LDIF Import..._ function of
[Apache Directory Studio](https://directory.apache.org/studio/) 

- or directly use its _New Entry..._ function to create corresponding _Export Rule_ entries.
   OR directly use the _New Entry..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) 
to create corresponding _Export Rule_ entries on Device Level (e.g.: `dicomDeviceName=dcm4chee-arc`) or on 
Application Entity Level (e.g: `dicomAETitle=DCM4CHEE`) of the Archive Configuration. 

Note that some of the attributes in the above example have been commented out; these only show the possible configurations 
(one may choose to add them or set with different values based on one's application needs) related to schedules and properties.

One may refer to [Export Rule](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exportRule.html#id1) to 
understand the description of attributes.

Refer [ISO-8601 Duration format](https://en.wikipedia.org/wiki/ISO_8601#Durations) for more know-how on Durations.

Go to the Control tab on Configuration page in archive UI and reload the configuration.