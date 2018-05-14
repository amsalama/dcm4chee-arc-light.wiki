Refer [Forwarding for unsecured archive non TLS](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Unsecured-Archive-Non-TLS) 
for doing the basic configuration.

Note : One would need to change the value of `dcmURI` and add `dcmTLSAllowAnyHostname` attribute as shown below.

## Configuration

One may either
- create a LDIF file (e.g.):

        version: 1
        dn: cn=RS Forward,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmRSForwardRule
        cn: RS Forward
        dcmURI: https://central-archive:8443/dcm4chee-arc/aets/DCM4CHEE/rs/
        dcmTLSAllowAnyHostname: true
        -
		
    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

One may refer to [RESTful Forward Rule](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/rsForwardRule.html#id1) 
to understand the description of attributes and also has the complete list of supported RESTful operations supported by this feature in archive.

Go to the Control tab on Configuration page in archive UI and reload the configuration.