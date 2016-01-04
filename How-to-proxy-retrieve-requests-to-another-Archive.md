![retrieve-proxy.puml](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/retrieve-proxy.puml)
![retrieve-cache.puml](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/retrieve-cache.puml)



## Verification

### Required dcm4che Tools
- [storescu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescu/README.md)
  simulating the external object source (e.g. modality) STORESCU, from which objects are getting received
- [storescp](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescp/README.md)
  simulating the external object destination (e.g. workstation) STORESCP, to which received objects are forwarded
- [dcmqrscp](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-dcmqrscp/README.md) implements a simple image archive
- [movescu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-movescu/README.md) implements both an SCU for the Query/Retrieve Service Class and an SCP for the Storage Service Class

### Procedure

Remote application entity needs to be configured. Refer [[How to configure remote Application Entities]]

1. storescu -c DCMQRSCP@localhost:11112 /image.dcm
2. storescp -b STORESCP:port
3. dcmqrscp -b DCMQRSCP:11112 --dicomdir /media/cdrom/DICOMDIR
4. movescu -c DCMQRSCP@localhost:11112 -m StudyInstanceUID=1.2.3.4 --dest STORESCP