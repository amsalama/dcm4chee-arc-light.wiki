### Combined Use Case
This use case basically combines both of the above cases into one set of configuration. It specifies how one can enable 
pre-fetch of WADO objects' JPEG image data and metadata.  
- [Export Rule](#export-rule)
- [Exporter](#exporter)

#### Export Rule
Add an export rule by creating a LDIF file (e.g.):

         dn: cn=Forward to WADO,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
         dcmExporterID: WADO
         dcmDuration: PT1M
         dcmEntity: Series
         dcmProperty: SendingApplicationEntityTitle=WADO
         objectClass: dcmExportRule
         cn: Forward to WADO

and import it to the LDAP Server by using the _ldapmodify_ command line utility.

One may refer to [Export Rule](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exportRule.html#id1) to understand the description of attributes.

Refer [ISO-8601 Duration format](https://en.wikipedia.org/wiki/ISO_8601#Durations) for more know-how on Durations.

Reasons as to why the pre-fetch of WADO objects' JPEG image data is _**not**_ done on :
- STUDY level : When a new Series of the study is received, say after a day (for eg. Structured Reports), then for the whole study the pre-fetch is done again.
- INSTANCE level : To avoid costly database operations.

#### Exporter

Note : Properties `StorageID.1=wado-json`, `StorageID=wado-jpeg` and `KeycloakClientID=dcm4chee-arc-ui` are OPTIONAL. 
Refer [Storage](Pre-fetch-of-WADO-objects#storage) and [Keycloak Client](Pre-fetch-of-WADO-objects#keycloak-client) if the 
additional functionality provided by these properties are required by your application.

Add an exporter by creating a LDIF file (e.g.):
````
        dn: dcmExporterID=WADO,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        dcmExporterID: WADO
        dicomDescription: Export to WADO
        dcmQueueName: Export2
        dcmProperty: Accept.1=application/json
        dcmProperty: Cache-Control=no-cache
        dcmProperty: URL.1=http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/rs/studies/[0]/metadata
        dcmProperty: StorageID.1=wado-json
        dcmProperty: StorageID=wado-jpeg
        dcmProperty: KeycloakClientID=dcm4chee-arc-ui
        objectClass: dcmExporter
        dicomAETitle: DCM4CHEE
        dcmURI: wado:http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/wado?requestType=WADO&studyUID=[0]&seriesUID=[1]&objectUID=[2]&frameNumber=[3]
````
and import it to the LDAP Server by using the _ldapmodify_ command line utility.

One may refer to [Exporter Descriptor](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exporter.html#id1) to understand the description of attributes.

Go to the Control tab on Configuration page in archive UI and reload the configuration.

- Brief Overview & Short Description of [dcmURI](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exporter.html#dcmuri) parameters : To identify a DICOM Object, only one UID is required, because any UID is globally unique. However, the standard requires that the UID of the higher levels in the DICOM Information Model are specified (i.e., series and study), in order to support the use of DICOM devices that support only the baseline hierarchical (rather than extended relational) Query/Retrieve model, which requires the Study Instance UID and Series Instance UID to be defined when retrieving an SOP Instance.
 - studyUID - This parameter is REQUIRED. Should be the Study Instance UID.
 - seriesUID - This parameter is REQUIRED. Should be the Series Instance UID.
 - objectUID - This parameter is REQUIRED. Should be the SOP Instance UID.
 - frameNumber - This parameter is OPTIONAL. Specifies that the single frame with that number within a multi-frame image object shall be returned.
 - contentType - This parameter is OPTIONAL. Its value shall contain one or more media types.
- The HTTP header fields can be defined in [dcmProperty](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exporter.html#dcmproperty). _**Cache-Control=no-cache**_ indicates that whenever there is change in study, the cache will be invalidated and WADO data should be reloaded again from archive.
- One may optionally choose to return image heights and widths by using optional query parameters in the URL as 

        dcmURI: wado:http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/wado?requestType=WADO&studyUID=[0]&seriesUID=[1]&objectUID=[2]&frameNumber=[3]&rows=64&columns=64&contentType=image/jpeg

  wherein : 
   - rows : The value shall be expressed as an integer, representing the image height to be returned.
   - columns : The value shall be expressed as an integer, representing the image width to be returned.
- If `Storage ID` is configured 