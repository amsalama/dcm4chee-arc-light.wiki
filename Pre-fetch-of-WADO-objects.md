## Overview
By enabling this feature, user can configure the pre fetch of WADO objects by a proxy server. Proxy server caches the WADO responses and makes these objects available as and when required by the Viewer. 

![wado-cache.puml](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/wado-cache.puml)

## Use Cases with Configuration
- [Simple Use Case](#simple-use-case)
- [Extended Use Case](#extended-use-case)

### Simple Use Case
This use case specifies how one can enable pre-fetch of WADO objects' JPEG image data only. One needs to configure export rule and exporter as described below :
- [Export Rule](#export-rule)
- [Exporter](#exporter)

#### Export Rule
Add an export rule by creating a LDIF file (e.g.):

         dn: cn=Cache WADO JPEG,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
         objectClass: dcmExportRule
         cn: Cache WADO JPEG
         dcmEntity: Series
         dcmExporterID: WADO-JPEG
         dcmDuration: PT1M

and import it to the LDAP Server by using the _ldapmodify_ command line utility.

One may refer to [Export Rule](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exportRule.html#id1) to understand the description of attributes.

Refer [ISO-8601 Duration format](https://en.wikipedia.org/wiki/ISO_8601#Durations) for more know-how on Durations.

Reasons as to why the pre-fetch of WADO objects' JPEG image data is _**not**_ done on :
- STUDY level : When a new Series of the study is received, say after a day (for eg. Structured Reports), then for the whole study the pre-fetch is done again.
- INSTANCE level : To avoid costly database operations.

#### Exporter
Add an exporter by creating a LDIF file (e.g.):
````
        dn: dcmExporterID=WADO-JPEG,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmExporter
        dcmExporterID: WADO-JPEG
        dcmQueueName: Export2
        dcmURI: wado:http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/wado?requestType=WADO&studyUID=[0]&seriesUID=[1]&objectUID=[2]&frameNumber=[3]&contentType=image/jpeg
        dcmProperty: Cache-Control=no-cache
        dicomAETitle: DCM4CHEE
        dicomDescription: Export to WADO
````
and import it to the LDAP Server by using the _ldapmodify_ command line utility.

One may refer to [Exporter Descriptor](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exporter.html#id1) to understand the description of attributes.

Go to the Control tab in archive UI and reload your Archive configuration.

- Brief Overview & Short Description of [dcmURI](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exporter.html#dcmuri) parameters : To identify a DICOM Object, only one UID is required, because any UID is globally unique. However, the standard requires that the UID of the higher levels in the DICOM Information Model are specified (i.e., series and study), in order to support the use of DICOM devices that support only the baseline hierarchical (rather than extended relational) Query/Retrieve model, which requires the Study Instance UID and Series Instance UID to be defined when retrieving an SOP Instance.
 - studyUID - This parameter is REQUIRED. Should be the Study Instance UID.
 - seriesUID - This parameter is REQUIRED. Should be the Series Instance UID.
 - objectUID - This parameter is REQUIRED. Should be the SOP Instance UID.
 - frameNumber - This parameter is OPTIONAL. Specifies that the single frame with that number within a multi-frame image object shall be returned.
 - contentType - This parameter is OPTIONAL. Its value shall contain one or more media types.

- The HTTP header fields can be defined in [dcmProperty](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exporter.html#dcmproperty). _**Cache-Control=no-cache**_ indicates that whenever there is change in study, the cache will be invalidated and WADO data should be reloaded again from archive.

- One may extend the above defined _**Exporter**_ to export more than one URL as explained below. Add a new [dcmProperty](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exporter.html#dcmproperty) as shown below

        dcmProperty: URL.1=wado:http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/wado?requestType=WADO&studyUID=[0]&seriesUID=[1]&objectUID=[2]&frameNumber=[3]&rows=64&columns=64&contentType=image/jpeg

  The two extra URL parameters are briefly described below : 
   - rows - This parameter is OPTIONAL. The value shall be expressed as an integer, representing the image height to be returned.
   - columns - This parameter is OPTIONAL. The value shall be expressed as an integer, representing the image width to be returned.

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
Add an exporter by creating a LDIF file (e.g.):
````
        dn: dcmExporterID=WADO-Metadata,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmExporter
        dcmExporterID: WADO-Metadata
        dcmQueueName: Export2
        dcmURI: wado:http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/rs/studies/[0]/metadata
        dcmProperty: Cache-Control=no-cache
        dcmProperty: Accept=application/json
        dicomAETitle: DCM4CHEE
        dicomDescription: Export to WADO
````
and import it to the LDAP Server by using the _ldapmodify_ command line utility.

One may refer to [Exporter Descriptor](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exporter.html#id1) to understand the description of attributes.

Go to the Control tab in archive UI and reload your Archive configuration.

- The HTTP header fields can be defined in [dcmProperty](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exporter.html#dcmproperty). _**Cache-Control=no-cache**_ is as explained above in [Simple Use Case](#simple-use-case) Exporter section.
- _**Accept=application/json**_ indicates that the Accept header is set to application/json because the WADO RESTful service returns the metadata in json format.

## Storage 
This section is OPTIONAL and briefly explains Configuration of Storage of WADO objects' JPEG image data and/or metadata on a file system. _**(if required by one's application)**_

One may add [dcmProperty](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exporter.html#dcmproperty) in _**Exporter**_ (as defined in [Simple Use Case](#simple-use-case) and/or [Extended Use Case](extended-use-case)) as shown below : 

        dcmProperty: StorageID=wado-jpeg

and / or

        dcmProperty: StorageID=wado-metadata

If the storage ids are set (as shown above) then one must also configure the storage descriptors for these ids as explained in [How to configure Storage Directory](https://github.com/dcm4che/dcm4chee-arc-light/wiki/How-to-configure-the-Storage-Directory). Sample configurations for the _**wado-jpeg**_ and/or _**wado-metadata**_ storage directories are shown below : 

        dn: dcmStorageID=wado-jpeg,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmStorage
        dcmStorageID: wado-jpeg
        dcmURI: ${jboss.server.data.url}/wado/
        dcmProperty: pathFormat={0020000D}/{0020000E}/{00080018}/{00081160}.jpeg
        dcmProperty: checkMountFile=NO_MOUNT

and/or

        dn: dcmStorageID=wado-metadata,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmStorage
        dcmStorageID: wado-metadata
        dcmURI: ${jboss.server.data.url}/wado/
        dcmProperty: pathFormat={0020000D}.json
        dcmProperty: checkMountFile=NO_MOUNT

One may refer to [Storage Descriptor](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/storage.html#id1) to understand the description of attributes.

Go to the Control tab in archive UI and reload your Archive configuration.