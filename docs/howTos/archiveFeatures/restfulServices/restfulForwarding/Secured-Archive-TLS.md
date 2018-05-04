Refer [Forwarding for unsecured archive non TLS](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Unsecured-Archive-Non-TLS) 
for doing the basic configuration.
Ensure [Secured Archive](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Installation-and-Configuration) configurations are done.

Note :
- One would need to change the value of `dcmURI` and add `dcmTLSAllowAnyHostname` and `dcmKeycloakServerID` attributes 
to the `RS Forward Rule` as shown below. 
- One would need to create a new `Child Object` on `Archive Device level` and reference it on `RS Forward Rule` as shown below. 
Also note that the values of `dcmKeycloakClientID` and `dcmKeycloakClientSecret` should match with the values of the client one creates in the `dcm4che` realm.

## Configuration

### Keycloak Configuration

- Create a new Client 'dcm4chee-arc-ui' in 'dcm4che' realm. This configuration will only secure the archive UI.
  

              Client Id : test  (This will be required for dcmKeycloakClientID in LDAP Configuration)
              Access Type : Confidential
              Service Accounts Enabled : ON
              Standard Flow Enabled : OFF
              Direct Access Grants Enabled : OFF
              Note down its Secret-Key under the Credentials tab (This will be required for dcmKeycloakClientSecret in LDAP Configuration)
              
### Wildfly Configuration

- Install `keycloak-admin-client` library as JBoss modules:

        > cd  $WILDFLY_HOME
        > unzip $DCM4CHEE_ARC/jboss-modules/dcm4che-jboss-modules-5.x.x.zip
        
The `keycloak-admin-client` is part of the `dcm4che-jboss-modules-5.x.x.zip`. Ensure you have `keycloak-admin-client` folder 
within `$DCM4CHEE_ARC/modules/org` location.

### LDAP Configuration
One may either
- create a LDIF file (e.g.):

        version: 1
        dn: cn=RS Forward,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmRSForwardRule
        cn: RS Forward
        dcmURI: https://central-archive:8443/dcm4chee-arc/aets/DCM4CHEE/rs/
        dcmKeycloakServerID: centralArchive Keycloak
        dcmTLSAllowAnyHostname: TRUE
        
        dn: dcmKeycloakServerID=centralArchive Keycloak,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmKeycloakServer
        dcmKeycloakClientID: test
        dcmKeycloakRealm: dcm4che
        dcmKeycloakServerID: centralArchive Keycloak
        dcmURI: https://centralArchive:8843/auth
        dcmKeycloakClientSecret: 2f4c6468-3522-4e01-9d62-831eb31f5cd4
        dcmKeycloakGrantType: client_credentials
        dcmTLSAllowAnyHostname: TRUE
        -
		
    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

One may refer to [RESTful Forward Rule](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/rsForwardRule.html#id1) 
and [Keycloak Server](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/keycloakServer.html#id1) 
to understand the description of attributes and also has the complete list of supported RESTful operations supported by this feature in archive.

Go to the Control tab on Monitoring page in archive UI and reload the configuration.