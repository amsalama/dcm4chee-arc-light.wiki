![wado-cache.puml](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/wado-cache.puml)
###Overview
By enabling this feature, user can configure the pre fetch of WADO objects by a proxy server. Proxy server caches the WADO responses and makes these objects available as and when required by the Viewer. 

###Configuration
One needs to configure a WADO Exporter and an export rule to forward to WADO for using this feature

Add an exporter
- by creating a LDIF file (e.g.):

        dn: dcmExporterID=WADO,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmExporter
        dcmExporterID: WADO
        dcmQueueName: Export2
        dcmURI: wado:http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/wado?requestType=WADO&studyUID=[0]&seriesUID=[1]&objectUID=[2]&frameNumber=[3]
        dcmProperty: Accept.1=application/json
        dcmProperty: Cache-Control=no-cache
        dcmProperty: StorageID.1=wado-json
        dcmProperty: StorageID=wado-jpeg
        dcmProperty: URL.1=http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/rs/studies/[0]/metadata
        dicomAETitle: DCM4CHEE
        dicomDescription: Export to WADO

    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

Attributes defined above are explained as follows :

1. _**Accept.1=application/json**_ set in dcmProperty indicates that the Accept header is set to application/json because the WADO RESTful service returns the data in json format.

2. _**Cache-Control=no-cache**_ set in dcmProperty indicates that whenever there is change in study, the cache will be invalidated and wado should be reloaded again from archive.

3. Storage ids may or may not be set in dcmProperty as shown above. One may set these to store the metadata and JPEG image data  WADO responses. If the storage ids are set then one must also configure the storage descriptors for these ids as explained in [How to configure Storage Directory](https://github.com/dcm4che/dcm4chee-arc-light/wiki/How-to-configure-the-Storage-Directory)

4. _**URL.1=\<url\>**_ set in dcmProperty indicates that one may set more than one WADO URLs to be exported by suffixing the number. In the above example the metadata of objects _(set in dcmProperty: URL.1=\<url\>)_ as well as the JPEG image data _(set in dcmURI)_ are exported to the proxy server.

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