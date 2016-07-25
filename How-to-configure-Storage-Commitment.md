![stgcmt.puml](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/stgcmt.puml)

For the Storage Commitment test remote application entity STORESCU needs to be configured because it starts accepting association requests with STORESCU as called AE Title for receiving the storage commitment results. Refer [[How to configure remote Application Entities]]

You may modify the default configuration for retries of failed attempts to return Storage Commitment Results by changing values of attributes of the Queue Entry `dcmQueueName=StgCmtSCP`
- by creating a LDIF file (e.g.):

        dn: dcmQueueName=StgCmtSCP,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=example,dc=com
        changetype: modify
        # Specifies initial interval between retries in ISO-8601 Duration format PnDTnHnMn.nS
        replace: dcmRetryDelay
        dcmRetryDelay: PT30S
        -
        # Specifies multiplier of interval between retries from retry to retry in procent
        replace: dcmRetryDelayMultiplier
        dcmRetryDelayMultiplier: 200
        -
        # Specifies maximal interval between retries in ISO-8601 Duration format PnDTnHnMn.nS
        replace: dcmMaxRetryDelay
        dcmMaxRetryDelay: PT10M
        -
        # Specifies maximal number of retries
        replace: dcmMaxRetries
        dcmMaxRetries: 10
        -

    and import it to the LDAP Server by using the _ldapmodify_ command line utility

- or use the _Edit Entry..._ function of [Apache Directory Studio](https://directory.apache.org/studio/).

[ISO-8601 Duration format](https://en.wikipedia.org/wiki/ISO_8601#Durations)


## Verification

### Required dcm4che Tools
- [storescu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescu/README.md)
  simulating the external object source (e.g. modality) STORESCU, from which objects are getting received
- [stgcmtscu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-stgcmtscu/README.md) implements a Service Class User (SCU) for the Storage Commitment Push Model SOP Class.

### Procedure

1. Store the image in archive using the STORESCU tool as shown below                                              
   storescu -c DCM4CHEE@localhost:11112 /image.dcm                                      
   Below is the snippet of Request - Response logs

           15:55:03,442 INFO  - STORESCU->DCM4CHEE(1) << 1:C-STORE-RQ[pcid=7, prior=0
             cuid=1.2.840.10008.1.20.1 - Computed Radiography Image Storage
             iuid=1.2.840.10008.1.20.1.1 - ?
             tsuid=1.2.840.10008.1.2 - JPEG-LS Lossless Image Compression

           15:55:03,705 INFO  - STORESCU->DCM4CHEE(1) >> 1:C-STORE-RSP[pcid=7, status=0H
             cuid=1.2.840.10008.5.1.4.1.1.1 - Computed Radiography Image Storage
             iuid=1.2.840.10008.1.20.1.1 - ?
             tsuid=1.2.840.10008.1.2  - JPEG-LS Lossless Image Compression


2. Run the Storage Commitment test using the STGCMTSCU tool as shown below                                    
   stgcmtscu -b STGCMTSCU:11114 -c DCM4CHEE@localhost:11112 /image.dcm                                            
   Below is the snippet of Request - Response logs

           15:59:30,171 INFO  - STGCMTSCU<-DCM4CHEE(2) >> 1:N-EVENT-REPORT-RQ[pcid=1, eventID=1
             cuid=1.2.840.10008.1.20.1 - Storage Commitment Push Model SOP Class
             iuid=1.2.840.10008.1.20.1.1 - Storage Commitment Push Model SOP Instance
             tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian

           15:59:30,172 INFO  - STGCMTSCU<-DCM4CHEE(2) << 1:N-EVENT-REPORT-RSP[pcid=1, status=0H
             cuid=1.2.840.10008.1.20.1 - Storage Commitment Push Model SOP Class
             iuid=1.2.840.10008.1.20.1.1 - Storage Commitment Push Model SOP Instance
             tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian


3. Once the Storage Commitment is complete, it can be checked in the Queues tab in the StgCmtSCP queue with status as Completed as shown below

[[images/storage_commitment.png]]