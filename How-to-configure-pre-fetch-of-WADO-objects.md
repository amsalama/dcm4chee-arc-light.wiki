###Overview
By enabling this feature, user can configure the pre fetch of WADO objects by a proxy server. Proxy server caches the WADO responses and makes these objects available as and when required by the Viewer. 

![wado-cache.puml](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/wado-cache.puml)

### Use Cases with Configuration

####Configure Export rule to forward to WADO

Add an export rule
- by creating a LDIF file (e.g.):

         dn: cn=Forward to WADO,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
         objectClass: dcmExportRule
         cn: Forward to WADO
         dcmEntity: Series
         dcmExporterID: WADO
         dcmDuration: PT1M
         dcmProperty: SendingApplicationEntityTitle=WADO

    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

The above configuration indicates that the export is done on SERIES level for the objects stored in the archive with WADO as the Sending Application Entity Title

####Configure WADO Exporter

a. _**Simple Use Case : Enable pre-fetch of WADO objects' JPEG image data only**_ - One can enable pre-fetch of just the JPEG image data of the WADO objects.

Add an exporter
- by creating a LDIF file (e.g.):

        dn: dcmExporterID=WADO,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmExporter
        dcmExporterID: WADO
        dcmQueueName: Export2
        dcmURI: wado:http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/wado?requestType=WADO&studyUID=[0]&seriesUID=[1]&objectUID=[2]&frameNumber=[3]
        dcmProperty: Cache-Control=no-cache
        dicomAETitle: DCM4CHEE
        dicomDescription: Export to WADO

    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

Attributes defined above are explained as follows :

1. _**dcmURI**_ : The value set against this attribute (as shown above) enables the pre-fetch of each frame of each object of series.

2. _**Cache-Control=no-cache**_ set in dcmProperty indicates that whenever there is change in study, the cache will be invalidated and WADO data should be reloaded again from archive.

b. _**Extended Use case : Enable pre-fetch of WADO objects' metadata as well**_ : Along with the simple use case configuration explained above, one can enable pre-fetch of metadata of the WADO objects as well.

Using the _New Attribute..._ function of [Apache Directory Studio](https://directory.apache.org/studio/), add below attributes to the exporter `dcmExporterID=WADO`

        dcmProperty: Accept.1=application/json
        dcmProperty: URL.1=http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/rs/studies/[0]/metadata

Attributes defined above are explained as follows :

1. _**Accept.1=application/json**_ set in dcmProperty indicates that the Accept header is set to application/json because the WADO RESTful service returns the data in json format.

2. _**URL.1=http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/rs/studies/[0]/metadata**_ set in dcmProperty enables the pre-fetch of metadata of WADO object. Suffixing of the number after `URL.` indicates that one may set more than one WADO URLs to be pre-fetched by the proxy server.

####Configure storage of WADO objects' JPEG image data and metadata
While using this feature, if one needs to store the WADO objects' JPEG image data and/or metadata on file system, then one can configure it as explained below : 

Using the _New Attribute..._ function of [Apache Directory Studio](https://directory.apache.org/studio/), add below attributes to the exporter `dcmExporterID=WADO`

        dcmProperty: StorageID=wado-jpeg
        dcmProperty: StorageID.1=wado-json

If the storage ids are set (as shown above) then one must also configure the storage descriptors for these ids as explained in [How to configure Storage Directory](https://github.com/dcm4che/dcm4chee-arc-light/wiki/How-to-configure-the-Storage-Directory)