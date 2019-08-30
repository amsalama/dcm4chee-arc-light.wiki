Refer [Forwarding for unsecured archive non TLS](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Unsecured-Archive-Non-TLS) 
for doing the basic configuration.

To enable TLS with Unsecured Archive, one would need to add `dcmTLSAllowAnyHostname` attribute in the `RS Forward Rule`. 
Also, `https` connection shall be configured on `Archive 2`, and the same shall be referenced in the `Web Application` 
configured on `Archive 2`.  

## Configuration

One may either
- create a LDIF file (e.g.):

        version: 1
        dn: cn=RS Forward,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmRSForwardRule
        cn: RS Forward
        dcmWebAppName: archive2WebApp
        dcmRSOperation: CreatePatient
        dcmRSOperation: UpdatePatient
        dcmRSOperation: DeletePatient
        dcmTLSAllowAnyHostname: true
        -
        
        dn: cn=https,dicomDeviceName=dcm4chee-arc2,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmNetworkConnection
        objectClass: dicomNetworkConnection
        dicomHostname: localhost
        cn: https
        dcmProtocol: HTTP
        dicomPort: 8743
        dicomTLSCipherSuite: TLS_RSA_WITH_AES_128_CBC_SHA
        dicomTLSCipherSuite: SSL_RSA_WITH_3DES_EDE_CBC_SHA
        - 
        
        dn: dcmWebAppName=archive2WebApp,dicomDeviceName=dcm4chee-arc2,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmWebApp
        dcmWebAppName: archive2WebApp
        dcmWebServiceClass: DCM4CHEE_ARC_AET
        dcmWebServicePath: /dcm4chee-arc/aets/DCM4CHEE/rs
        dicomNetworkConnectionReference: cn=http,dicomDeviceName=dcm4chee-arc2,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        dicomNetworkConnectionReference: cn=https,dicomDeviceName=dcm4chee-arc2,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        -
		
    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

One may refer to [RESTful Forward Rule](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/rsForwardRule.html#id1) 
and [Web Application](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/webApplication.html#id1) 
to understand the description of attributes and also has the complete list of supported RESTful operations supported by this feature in archive.

Note : 
- The `dicomHostname` and `dicomPort` shall be adapted to the values used in your Wildfly configuration for Archive 2.

Go to the Control tab on Configuration page in archive UI and reload the configuration.