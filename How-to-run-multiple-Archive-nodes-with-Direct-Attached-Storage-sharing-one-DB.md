![shared-db-direct-attached-storage](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/shared-db-direct-attached-storage.puml)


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

1. storescu -c DCM4CHEE1@hostname:port1 /image1.dcm              
   (image1.dcm StudyInstanceUID=1.2.3.4)
2. storescu -c DCM4CHEE2@hostname:port2 /image2.dcm                           
   (image2.dcm StudyInstanceUID=1.2.3.5)
3. storescp -b STORESCP:port
4. movescu -c DCM4CHEE1@hostname:port1 -m StudyInstanceUID=1.2.3.4 --dest STORESCP                        
   OR                                         
   movescu -c DCM4CHEE2@hostname:port2 -m StudyInstanceUID=1.2.3.4 --dest STORESCP
5. movescu -c DCM4CHEE2@hostname:port2 -m StudyInstanceUID=1.2.3.5 --dest STORESCP                         
   OR                                        
   movescu -c DCM4CHEE1@hostname:port1 -m StudyInstanceUID=1.2.3.5 --dest STORESCP
