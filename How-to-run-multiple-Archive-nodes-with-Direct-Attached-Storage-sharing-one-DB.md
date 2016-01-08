![shared-db-direct-attached-storage](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/shared-db-direct-attached-storage.puml)

## Configuration

To configure multiple archive nodes with direct attached storage sharing one DB, you have to configure the following
- on Device level - addition of dcmAltCMoveSCP attribute which acts as AE Title of alternative C-MOVE SCP to forward C-MOVE RQs if the requested Entities are not located on a local attached Storage

LDIF file needs to be adjusted as shown below
````
##In first archive configuration at Device level
dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=example,
 dc=com
changetype: modify
add: dcmAltCMoveSCP
dcmAltCMoveSCP: DCM4CHEE2

##In second archive configuration at Device level
dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=example,
 dc=com
changetype: modify
add: dcmAltCMoveSCP
dcmAltCMoveSCP: DCM4CHEE1
````
## Verification

### Required dcm4che Tools
- [storescu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescu/README.md)
  simulating the external object source (e.g. modality) STORESCU, from which objects are getting received
- [storescp](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescp/README.md)
  simulating the external object destination (e.g. workstation) STORESCP, to which received objects are forwarded
- [movescu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-movescu/README.md) implements both an SCU for the Query/Retrieve Service Class and an SCP for the Storage Service Class

### Procedure

- Remote application entity needs to be configured. Refer [[How to configure remote Application Entities]]
- STORESCU is respective to the node, but MOVESCU is not. This implies that since the archives are sharing one DB, the images can be retrieved from any of the nodes irrespective of where it was stored.

1) Store the images on archive1 using STORESCU tool as shown below                                                                               
   storescu -c DCM4CHEE1@hostname:port1 /image1.dcm                                                
   (image1.dcm StudyInstanceUID=1.2.3.4)                                                                               
Below is a snippet of Request - Response logs
````
14:35:03,442 INFO  - STORESCU->DCM4CHEE1(1) << 1:C-STORE-RQ[pcid=7, prior=0
  cuid=1.2.840.10008.5.1.4.1.1.1 - Computed Radiography Image Storage
  iuid=1.3.51.0.7.1265535119.17104.33870.32953.8838.26602.20894 - ?
  tsuid=1.2.840.10008.1.2.4.80 - JPEG-LS Lossless Image Compression

14:35:03,705 INFO  - STORESCU->DCM4CHEE1(1) >> 1:C-STORE-RSP[pcid=7, status=0H
  cuid=1.2.840.10008.5.1.4.1.1.1 - Computed Radiography Image Storage
  iuid=1.3.51.0.7.1265535119.17104.33870.32953.8838.26602.20894 - ?
  tsuid=1.2.840.10008.1.2.4.80 - JPEG-LS Lossless Image Compression
````
2) Store the images on archive2 using STORESCU tool as shown below                                                     
   storescu -c DCM4CHEE2@hostname:port2 /image2.dcm                                                              
   (image2.dcm StudyInstanceUID=1.2.3.5)                                                                                     
Below is a snippet of Request - Response logs
````
14:36:25,965 INFO  - STORESCU->DCM4CHEE2(1) << 197:C-STORE-RQ[pcid=7, prior=0
  cuid=1.2.840.10008.5.1.4.1.1.2 - CT Image Storage
  iuid=1.3.12.2.1107.5.8.2.485251.834849.68674954.2000021711431873 - ?
  tsuid=1.2.840.10008.1.2.4.80 - JPEG-LS Lossless Image Compression

.14:36:27,146 INFO  - STORESCU->DCM4CHEE2(1) >> 197:C-STORE-RSP[pcid=7, status=0H
  cuid=1.2.840.10008.5.1.4.1.1.2 - CT Image Storage
  iuid=1.3.12.2.1107.5.8.2.485251.834849.68674954.2000021711431873 - ?
  tsuid=1.2.840.10008.1.2.4.80 - JPEG-LS Lossless Image Compression
````

3) Start storescp using STORESCP tool as shown below                                             
   storescp -b STORESCP:port                                   
Below is a snippet for the same
````
14:38:58,005 INFO  - Start TCP Listener on 0.0.0.0/0.0.0.0:104
````

4) Retrieve the images stored on Archive1 using either of the AE titles                             
   movescu -c DCM4CHEE1@hostname:port1 -m StudyInstanceUID=1.2.3.4 --dest STORESCP                        
   OR                                         
   movescu -c DCM4CHEE2@hostname:port2 -m StudyInstanceUID=1.2.3.4 --dest STORESCP                           
Below is a snippet of Request - Response logs
````
14:48:27,686 INFO  - MOVESCU->DCM4CHEE1(1) << 1:C-MOVE-RQ[pcid=1, prior=0
  cuid=1.2.840.10008.5.1.4.1.1.1 - Study Root Query/Retrieve Information Model - MOVE
  tsuid=1.2.840.10008.1.2.4.80 - Implicit VR Little Endian

14:48:27,747 INFO  - MOVESCU->DCM4CHEE1(1) >> 1:C-MOVE-RSP[pcid=1, completed=1, failed=0, warning=0, status=0H
  cuid=1.2.840.10008.5.1.4.1.1.1 - Study Root Query/Retrieve Information Model - MOVE
  tsuid=1.2.840.10008.1.2.4.80 - Implicit VR Little Endian
````

5) Snippet of Request - Response logs on storescp side
````
14:48:47,730 INFO  - STORESCP<-DCMQRSCP(2) >> 1:C-STORE-RQ[pcid=1, prior=0
  orig=MOVESCU >> 1:C-MOVE-RQ
  cuid=1.2.840.10008.5.1.4.1.1.1 - Computed Radiography Image Storage
  iuid=1.3.51.0.7.1265535119.17104.33870.32953.8838.26602.20894 - ?
  tsuid=1.2.840.10008.1.2.4.80 - JPEG-LS Lossless Image Compression

14:48:47,730 INFO  - STORESCP<-DCMQRSCP(2) << 1:C-STORE-RSP[pcid=1, status=0H
  cuid=1.2.840.10008.5.1.4.1.1.1 - Computed Radiography Image Storage
  iuid=1.3.51.0.7.1265535119.17104.33870.32953.8838.26602.20894 - ?
  tsuid=1.2.840.10008.1.2.4.80 - JPEG-LS Lossless Image Compression
````

6) movescu -c DCM4CHEE2@hostname:port2 -m StudyInstanceUID=1.2.3.5 --dest STORESCP                         
   OR                                        
   movescu -c DCM4CHEE1@hostname:port1 -m StudyInstanceUID=1.2.3.5 --dest STORESCP             
Below is a snippet of Request - Response logs
````
14:58:27,686 INFO  - MOVESCU->DCM4CHEE2(1) << 1:C-MOVE-RQ[pcid=1, prior=0
  cuid=1.2.840.10008.5.1.4.1.1.2 - Study Root Query/Retrieve Information Model - MOVE
  tsuid=1.2.840.10008.1.2.4.80 - Implicit VR Little Endian

14:58:27,747 INFO  - MOVESCU->DCM4CHEE2(1) >> 1:C-MOVE-RSP[pcid=1, completed=1, failed=0, warning=0, status=0H
  cuid=1.2.840.10008.5.1.4.1.1.2 - Study Root Query/Retrieve Information Model - MOVE
  tsuid=1.2.840.10008.1.2.4.80 - Implicit VR Little Endian
````

7) Snippet of Request - Response logs on storescp side
````
14:58:47,730 INFO  - STORESCP<-DCMQRSCP(2) >> 1:C-STORE-RQ[pcid=1, prior=0
  orig=MOVESCU >> 1:C-MOVE-RQ
  cuid=1.2.840.10008.5.1.4.1.1.2 - CT Image Storage
  iuid=1.3.12.2.1107.5.8.2.485251.834849.68674954.2000021711431873 - ?
  tsuid=1.2.840.10008.1.2.4.80 - JPEG-LS Lossless Image Compression

14:58:47,730 INFO  - STORESCP<-DCMQRSCP(2) << 1:C-STORE-RSP[pcid=1, status=0H
  cuid=1.2.840.10008.5.1.4.1.1.2 - CT Image Storage
  iuid=1.3.12.2.1107.5.8.2.485251.834849.68674954.2000021711431873 - ?
  tsuid=1.2.840.10008.1.2.4.80 - JPEG-LS Lossless Image Compression
````