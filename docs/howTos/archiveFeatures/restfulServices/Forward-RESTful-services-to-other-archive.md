### Overview

This feature provides the user to synchronize the archives. The local changes done on site archive by IOCM-RS services or 
by MWL-RS services can be forwarded to central archive and vice-versa. By doing so both the archives will remain updated 
with the changes done on either side.

### Configuration

One may either
- create a LDIF file (e.g.):

        version: 1
        dn: cn=RS Forward,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmRSForwardRule
        cn: RS Forward
        dcmURI: http://central-archive:8080/dcm4chee-arc/aets/DCM4CHEE/rs/
        dcmRSOperation: CreatePatient
        dcmRSOperation: UpdatePatient
        dcmRSOperation: DeletePatient
        -
		
    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

- or use the _New Entry..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) to add rule on Device Level (e.g.: `dicomDeviceName=dcm4chee-arc`) or on Application Entity Level (e.g: `dicomAETitle=DCM4CHEE`) of the Archive Configuration. Subsequently one may use _Add Attribute..._ and _Add Value..._ functions of [Apache Directory Studio](https://directory.apache.org/studio/) to add attributes on the rule level

Note : 
- In the above example of LDAP configuration for this feature, only 3 of the RESTful services are included. One may add multiple services as per one's application needs. For the other options which can be added one may refer to the link given below.
- In case one needs to synchronize the RESTful _**Move Instances**_ service, then one **should** also add the _**UpdateStudy**_ service in the rule, since it is needed in the application.

One may refer to [RESTful Forward Rule](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/rsForwardRule.html#id1) 
to understand the description of attributes and also has the complete list of supported RESTful operations supported by this feature in archive.

Go to the Control tab on Monitoring page in archive UI and reload the configuration.