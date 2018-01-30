## Overview

An Export Rule is needed when one wants to export the objects to a destination, as they are received by the archive, without 
having the need to manually export the objects using UI and RESTful services. One may refer 
[Rule based export](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Forwarding-of-received-instances).

## Configuration

### Using Archive UI

- To create an `Export Rule`, Go to `Menu->Configuration`, then on `Devices` page click on `Edit` of the 
`dcm4chee-arc` device. Go to `Extensions` and `Edit extension` of `Device Extension`. Again go to its `Extensions` and 
`Edit extension` of `Archive Device`. Go to its `Child objects` and select `+ Add a new Export Rule` against the field 
`Export Rule`. Enter the values for `Name`, `Attribute Entity`, `Exporter ID` and one or more optional values and click `Save`.

### Using LDAP

One may either
- create a LDIF file (e.g.):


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

   and import it to the LDAP Server by using the _ldapadd_ command line utility or the _LDIF Import..._ function of
[Apache Directory Studio](https://directory.apache.org/studio/) 

- or directly use its _New Entry..._ function to create corresponding _Export Rule_ entries.

Note that some of the attributes in the above example have been commented out; these only show the possible configurations 
(one may choose to add them or set with different values based on one's application needs) related to schedules and properties.

One may refer to [Export Rule](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exportRule.html#id1) to 
understand the description of attributes.

Go to the Control tab in archive UI and reload the configuration.