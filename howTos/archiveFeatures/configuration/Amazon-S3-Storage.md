# Overview and Configuration

[[S3 Storage]] may be used as an alternative to filesystems as storage systems for DICOM objects stored to archive. This 
page explains how an Amazon S3 can be configured as an ONLINE or NEARLINE storage backend. 

## Amazon S3 

- Login to [Amazon S3 console for your region](https://s3.console.aws.amazon.com/s3/home?region=eu-central-1)
- Create a bucket
  
  ![create-bucket.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/aws-s3/create-bucket.png)

- By default `Block Public Access settings for this bucket` is enabled. You may or may not choose to turn off this setting.
  `Bucket versioning` is disabled by default, optionally choose to enable it
  
  ![block-public-access.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/aws-s3/block-public-access.png)
  
  ![unblock-public-access.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/aws-s3/unblock-public-access.png)

- Keep other parameters unchanged and save the bucket settings.

  ![other-parameters.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/aws-s3/other-parameters.png)

  ![bucket-saved-success.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/aws-s3/bucket-saved-success.png)

- Next create an [Access Key](https://console.aws.amazon.com/iam/home?ref_=pe_3594660_521512610&sc_campaign=wlcm&sc_category=mult&sc_channel=em&sc_content=other&sc_country=global&sc_detail=wlcm_2d&sc_geo=global&sc_medium=em_wlcm_2d&sc_publisher=aws#/security_credentials)
  and download it. This file contains the values required `aws-s3` storage configurations in archive for `<access-key>` 
  and `<secret-key>`.

  ![access-key.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/aws-s3/access-key.png)

## Archive

Refer [[Generic Storage]] for general information on storage configuration.

To configure Amazon S3 as a storage, configure using one of the following two ways. Replace `<bucket-name>`, 
`<secret-key>`, `<access-key>` and `eu-central-1` with values corresponding to your Amazon S3 bucket and related 
configurations.

### Using Archive UI

- Go to Storage Descriptors of archive device (`Menu -> Configuration -> Devices -> dcm4chee-arc -> 
  Device Extension -> Archive Device Extension -> Child Objects`)
- Add a new Storage Descriptor as : 
    ````
    Storage ID : amazon-s3
    Storage URI : jclouds:aws-s3:https://<bucket-name>.s3.eu-central-1.amazonaws.com
    Storage Property : container=<bucket-name>
    Storage Property : jclouds.s3.virtual-host-buckets=true
    Storage Property : credential=<secret-key>
    Storage Property : identity=<access-key>
    Storage Property : jclouds.strip-expect-header=true
    Storage Property : containerExists=true
    Storage Property : jclouds.relax-hostname=true
    Storage Property : jclouds.trust-all-certs=true
    ````

### Using LDAP

- Either create an LDIF file (e.g.):
    ````
    version: 1
    dn: dcmStorageID=amazon-s3,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
    objectClass: dcmStorage
    dcmStorageID: amazon-s3
    dcmURI: jclouds:aws-s3:https://<bucket-name>.s3.eu-central-1.amazonaws.com
    dcmDigestAlgorithm: MD5
    dcmProperty: container=<bucket-name>
    dcmProperty: jclouds.s3.virtual-host-buckets=true
    dcmProperty: credential=<secret-key>
    dcmProperty: identity=<access-key>
    dcmProperty: jclouds.strip-expect-header=true
    dcmProperty: containerExists=true
    dcmProperty: jclouds.relax-hostname=true
    dcmProperty: jclouds.trust-all-certs=true
    ````

and import it to the LDAP Server by using the _ldapadd_ command line utility or the _LDIF Import..._ function of
[Apache Directory Studio](https://directory.apache.org/studio/)

- or directly use the _New Entry..._ function to create corresponding _Exporter_ entries.

Refer [Storage Descriptor](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/storage.html#id1)
to understand the description of attributes.

For debugging HTTP requests to the S3 provider, configure additional Loggers `org.jclouds` and `jclouds.headers` with 
level `DEBUG`.

# Tests & Verification

Choose to configure and test either or both of the following two use cases :

### Use Amazon S3 as ONLINE storage for studies received by archive

- Configured `amazon-s3` as `Object Storage ID` for `DCM4CHEE` archive AE

  ![aws-s3-object-storage.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/aws-s3/aws-s3-object-storage.png)

- Stored study to archive. Verify `Storage IDs of Study` in study's attributes using Archive UI and corresponding objects 
  in Amazon S3 console.

  ![study-storage-ids.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/aws-s3/study-storage-ids.png)

  ![aws-s3-objects-stored.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/aws-s3/aws-s3-objects-stored.png)

### Use Amazon S3 for exporting studies from archive

- Create an `Exporter Descriptor` in archive (`Menu -> Configuration -> Devices -> dcm4chee-arc -> Device Extension -> 
  Archive Device Extension -> Child Objects`)
  
  ````
  version: 1
  dn: dcmExporterID=StoreToS3,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOMConfiguration,dc=dcm4che,dc=org
  objectClass: dcmExporter
  dcmExporterID: StoreToS3
  dcmQueueName: Export6
  dcmURI: storage:amazon-s3
  dicomAETitle: DCM4CHEE
  ````
  
- Export any study (`Navigation -> Studies`) using `Queued Exporter` option to S3 Storage by selecting the above created
  `Exporter Descriptor`.

  ![export-to-s3.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/aws-s3/export-to-s3.png)

- Verify in `Monitoring -> Export` that the export task to store objects in `amazon-s3` storage is `COMPLETED`.

  ![monitoring-export.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/aws-s3/monitoring-export.png)

- Verify stored objects in Amazon S3 console

  ![exported-objects-aws-s3.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/aws-s3/exported-objects-aws-s3.png)