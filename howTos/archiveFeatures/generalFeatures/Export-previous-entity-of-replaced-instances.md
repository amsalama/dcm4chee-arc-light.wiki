### Overview
Users of dcm4chee archive can use this feature when they export objects from archive to systems that do not support IOCM (Imaging object change management). The need for implementation of this feature is that; an object with same SOP UID is being stored in archive with a different Study/Series UID and this information has to be be communicated to other systems (not having IOCM feature implemented in them). 
By enabling this feature, the user exports previous entities (eg. previous Series or previous Study) of replaced instances. This informs the other system that the object belonging to previous Study/previous Series now belongs to new Study/new Series.

### Configuration

#### Using Archive UI

1. Go to `Menu->Configuration`, then on `Devices` page, `Edit` the `dcm4chee-arc` device. Go to `Extensions` and  
`Edit extension` of `Device Extension`. Again go to its `Extensions` and `Edit extension` of `Archive Device`. Go to the 
archive device extension's `Child Objects` and select an export rule from `Export Rule` dropdown on which this feature 
needs to be enabled.
2. Set value for field `Export Previous Entity` as `True` and `Save`.

#### Using LDAP

One may either
- create LDIF file

            version: 1
            dn: cn=Forward to STORESCP,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
            objectClass: dcmExportRule
            cn: Forward to STORESCP
            dcmEntity: Series
            dcmExporterID: STORESCP
            dcmDuration: PT1M
            dcmExportPreviousEntity: TRUE

     and import it to the LDAP Server by using the ldapmodify command line utility.

- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) to add attributes on Export Rule level (e.g.: `cn=Forward to STORESCP`) in the Archive Configuration.

One may refer to [Export Rule](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exportRule.html#id1) to understand the description of attributes.

Refer [ISO-8601 Duration format](https://en.wikipedia.org/wiki/ISO_8601#Durations) for more know-how on Durations.

Go to the Control tab on Configuration page in archive UI and reload the configuration.

### Testing
One can test this feature using Archive UI and dcm4che tools.

1.  Store an object to archive 

         storescu -c DCM4CHEE@localhost:11112  /path_to_original_object.dcm

2. Store the same object again to archive. This time ensure either Series Instance UID or Study Instance UID is changed in the object.

         storescu -c DCM4CHEE@localhost:11112  /path_to_changed_object.dcm

3. Using archive UI, on `Monitoring` page in the `Queues` tab, check that the previous entity has been exported as well 
as shown below :

![export_previos_entity.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/export_previos_entity.png)