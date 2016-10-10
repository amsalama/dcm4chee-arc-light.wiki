##Overview
By enabling this feature, user can configure the pre fetch of WADO objects by a proxy server. Proxy server caches the WADO responses and makes these objects available as and when required by the Viewer. 

![wado-cache.puml](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/wado-cache.puml)

##Use Cases with Configuration
- [Simple Use Case](#simple-use-case)
- [Extended Use Case](#extended-use-case)
- [Storage](#storage)

###Simple Use Case
This use case specifies how one can enable pre-fetch of WADO objects' JPEG image data only. One needs to configure export rule and exporter as described below :
- [Export Rule](#export-rule)
- [Exporter](#exporter)

####Export Rule
    Add an export rule by creating a LDIF file (e.g.):

         dn: cn=Forward to WADO,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
         objectClass: dcmExportRule
         cn: Forward to WADO
         dcmEntity: Series
         dcmExporterID: WADO
         dcmDuration: PT1M

    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

One may refer to [Export Rule](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exportRule.html#id1) to understand the description of LDAP attributes.

Reasons as to why the pre-fetch of WADO objects' JPEG image data is _**not**_ done on :
- STUDY level : When a new Series of the study is received, say after a day (for eg. Structured Reports), then for the whole study the pre-fetch is done again.
- INSTANCE level : To avoid costly database operations.

####Exporter
Add an exporter by creating a LDIF file (e.g.):
````
        dn: dcmExporterID=WADO,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmExporter
        dcmExporterID: WADO
        dcmQueueName: Export2
        dcmURI: wado:http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/wado?requestType=WADO&studyUID=[0]&seriesUID=[1]&objectUID=[2]&frameNumber=[3]&contentType=image/jpeg
        dcmProperty: Cache-Control=no-cache
        dicomAETitle: DCM4CHEE
        dicomDescription: Export to WADO
````
and import it to the LDAP Server by using the _ldapmodify_ command line utility.

One may refer to [Exporter](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exporter.html#id1) to understand the description of LDAP attributes.

- Brief Overview & Short Description of [dcmURI](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exporter.html#dcmuri) parameters : To identify a DICOM Object, only one UID is required, because any UID is globally unique. However, the standard requires that the UID of the higher levels in the DICOM Information Model are specified (i.e., series and study), in order to support the use of DICOM devices that support only the baseline hierarchical (rather than extended relational) Query/Retrieve model, which requires the Study Instance UID and Series Instance UID to be defined when retrieving an SOP Instance.
 - studyUID - This parameter is REQUIRED. Should be the Study Instance UID.
 - seriesUID - This parameter is REQUIRED. Should be the Series Instance UID.
 - objectUID - This parameter is REQUIRED. Should be the SOP Instance UID.
 - frameNumber - This parameter is OPTIONAL. Specifies that the single frame with that number within a multi-frame image object shall be returned.
 - contentType - This parameter is OPTIONAL. Its value shall contain one or more media types.

- The HTTP header fields can be defined in [dcmProperty](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exporter.html#dcmproperty). _**no-cache**_ indicates that whenever there is change in study, the cache will be invalidated and WADO data should be reloaded again from archive.

- One may extend the above defined _**Exporter**_ to export more than one URL as explained below. Add a new [dcmProperty](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exporter.html#dcmproperty) as shown below

        dcmProperty: URL.1=wado:http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/wado?requestType=WADO&studyUID=[0]&seriesUID=[1]&objectUID=[2]&frameNumber=[3]&rows=64&columns=64&contentType=image/jpeg

  The two extra URL parameters are briefly described below : 
   - rows - This parameter is OPTIONAL. The value shall be expressed as an integer, representing the image height to be returned.
   - columns - This parameter is OPTIONAL. The value shall be expressed as an integer, representing the image width to be returned.

###Extended Use Case
This use case specifies how one can enable pre-fetch of WADO objects' metadata as well.

###Storage 
This section is OPTIONAL and briefly explains Configuration storage of WADO objects' JPEG image data and metadata. (if required by one's application)

While using this feature, _**if**_ one needs to store the WADO objects' JPEG image data and/or metadata on file system, then one can configure it as explained below : 

Using the _New Attribute..._ function of [Apache Directory Studio](https://directory.apache.org/studio/), add below attributes to the exporter `dcmExporterID=WADO`

        dcmProperty: StorageID=wado-jpeg
        dcmProperty: StorageID.1=wado-json

If the storage ids are set (as shown above) then one must also configure the storage descriptors for these ids as explained in [How to configure Storage Directory](https://github.com/dcm4che/dcm4chee-arc-light/wiki/How-to-configure-the-Storage-Directory)