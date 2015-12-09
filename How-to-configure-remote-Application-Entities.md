Add a new Device providing one Application Entity available on one Network connection by adjusting following [LDIF file](https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-assembly/src/main/resources/ldap/sample-device.ldif):

    version: 1
    # LDIF for adding a Device providing one Application Entity available on one Network connection
    # Adjust Base DN (dc=example,dc=com), Device name (SAMPLE_DEVICE), AE Title (SAMPLE_AET),
    # Hostname (sample.host.name) and Port number before import it into the LDAP server
    
    # Unique AE Title
    # (will fail if there is already an object for the same AE Title)
    dn: dicomAETitle=SAMPLE_AET,cn=Unique AE Titles Registry,cn=DICOM Configuration,dc=example,dc=com
    objectClass: dicomUniqueAETitle
    dicomAETitle: SAMPLE_AET
    
    # Device
    dn: dicomDeviceName=SAMPLE_DEVICE,cn=Devices,cn=DICOM Configuration,dc=example,dc=com
    objectClass: dicomDevice
    dicomDeviceName: SAMPLE_DEVICE
    dicomInstalled: TRUE
    
    # Network Connection
    dn: cn=dicom,dicomDeviceName=SAMPLE_DEVICE,cn=Devices,cn=DICOM Configuration,dc=example,dc=com
    objectClass: dicomNetworkConnection
    cn: dicom
    dicomHostname: sample.host.name
    dicomPort: 12345
    
    # Network Connection (secure)
    # dn: cn=dicom-tls,dicomDeviceName=SAMPLE_DEVICE,cn=Devices,cn=DICOM Configuration,dc=example,dc=com
    # cn: dicom-tls
    # objectClass: dicomNetworkConnection
    # dicomHostname: sample.host.name
    # dicomPort: 23456
    # dicomTLSCipherSuite: TLS_RSA_WITH_AES_128_CBC_SHA
    # dicomTLSCipherSuite: SSL_RSA_WITH_3DES_EDE_CBC_SHA
    
    # Network Application Entity
    dn: dicomAETitle=SAMPLE_AET,dicomDeviceName=SAMPLE_DEVICE,cn=Devices,cn=DICOM Configuration,dc=example,dc=com
    objectClass: dicomNetworkAE
    dicomAETitle: SAMPLE_AET
    dicomNetworkConnectionReference: cn=dicom,dicomDeviceName=SAMPLE_DEVICE,cn=Devices,cn=DICOM Configuration,dc=example,dc=com
    # dicomNetworkConnectionReference: cn=dicom-tls,dicomDeviceName=SAMPLE_DEVICE,cn=Devices,cn=DICOM Configuration,dc=example,dc=com
    dicomAssociationInitiator: TRUE
    dicomAssociationAcceptor: TRUE

and importing it to the LDAP Server by using the _ldapadd_ command line utility, e.g.:

    > ldapadd -xWD "cn=Manager,dc=example,dc=com" -f sample-device.ldif 
    Enter LDAP Password: 
    adding new entry "dicomAETitle=SAMPLE_AET,cn=Unique AE Titles Registry,cn=DICOM Configuration,dc=example,dc=com"
    
    adding new entry "dicomDeviceName=SAMPLE_DEVICE,cn=Devices,cn=DICOM Configuration,dc=example,dc=com"
    
    adding new entry "cn=dicom,dicomDeviceName=SAMPLE_DEVICE,cn=Devices,cn=DICOM Configuration,dc=example,dc=com"
    
    adding new entry "dicomAETitle=SAMPLE_AET,dicomDeviceName=SAMPLE_DEVICE,cn=Devices,cn=DICOM Configuration,dc=example,dc=com"

or the _LDIF Import..._ function of [Apache Directory Studio](https://directory.apache.org/studio/).

Another option is to create a JSON file specifying the Device (e.g.):

````json
{
  "dicomDeviceName": "SAMPLE_DEVICE",
  "dicomInstalled": true,
  "dicomNetworkConnection": [
    {
      "dicomHostname": "sample.host.name",
      "dicomPort": 12345
    }
  ],
  "dicomNetworkAE": [
    {
      "dicomAETitle": "SAMPLE_AET",
      "dicomAssociationInitiator": true,
      "dicomAssociationAcceptor": true,
      "dicomNetworkConnectionReference": [
        "/dicomNetworkConnection/0"
      ]
    }
  ]
}
````
and import it using a RESTfull service of the archive:

    $ curl -H "Content-Type:application/json" -http://localhost:8080/dcm4chee-arc/devices/SAMPLE_DEVICE -T path/to/json/file

See also [DICOM Part 15: Data Modelcomponent Objects](http://dicom.nema.org/medical/dicom/current/output/html/part15.html#sect_H.1.1)