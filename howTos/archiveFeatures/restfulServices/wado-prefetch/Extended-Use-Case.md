### Extended Use Case
This use case specifies how one can enable pre-fetch of WADO objects' metadata as well. One needs to configure export rule and exporter as described below :
- [Export Rule](#export-rule)
- [Exporter](#exporter)

#### Export Rule
Add an export rule by creating a LDIF file (e.g.):

         dn: cn=Cache WADO Metadata,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
         objectClass: dcmExportRule
         cn: Cache WADO Metadata
         dcmEntity: Study
         dcmExporterID: WADO-Metadata
         dcmDuration: PT1M

and import it to the LDAP Server by using the _ldapmodify_ command line utility.

One may refer to [Export Rule](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exportRule.html#id1) to understand the description of attributes.

Refer [ISO-8601 Duration format](https://en.wikipedia.org/wiki/ISO_8601#Durations) for more know-how on Durations.

- As it makes more sense to export the metadata of all objects of all series of study, the value is set to _**Study**_ in  [dcmEntity](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exportRule.html#dcmentity) LDAP attribute. 

#### Exporter

Note : Properties `StorageID.1=wado-json` and `KeycloakClientID=dcm4chee-arc-ui` are OPTIONAL. 
Refer [Storage](Pre-fetch-of-WADO-objects#storage) and [Keycloak Client](Pre-fetch-of-WADO-objects#keycloak-client) if the 
additional functionality provided by these properties are required by your application.

Add an exporter by creating a LDIF file (e.g.):
````
        dn: dcmExporterID=WADO-Metadata,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmExporter
        dcmExporterID: WADO-Metadata
        dcmQueueName: Export2
        dcmURI: wado:http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/rs/studies/[0]/metadata
        dcmProperty: Cache-Control=no-cache
        dcmProperty: Accept=application/json
        dcmProperty: StorageID=wado-json
        dcmProperty: KeycloakClientID=dcm4chee-arc-ui
        dicomAETitle: DCM4CHEE
        dicomDescription: Export to WADO
````
and import it to the LDAP Server by using the _ldapmodify_ command line utility.

One may refer to [Exporter Descriptor](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exporter.html#id1) to understand the description of attributes.

Go to the Control tab on Configuration page in archive UI and reload the configuration.

- The HTTP header fields can be defined in [dcmProperty](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exporter.html#dcmproperty). _**Cache-Control=no-cache**_ is as explained above in [Simple Use Case](#simple-use-case) Exporter section.
- _**Accept=application/json**_ indicates that the Accept header is set to application/json because the WADO RESTful service returns the metadata in json format.
