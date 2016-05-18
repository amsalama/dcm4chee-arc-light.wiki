![leading-archive.puml](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/leading-archive.puml)

###Brief Description

This functionality is provided in archive so that updated patient/study objects are sent back to worklist station/viewers when they query DCM4CHEE archive which acts as a long term archive and there exists another 'Leading' archive which receives the regular DICOM/HL7 updates but doesn't forward the same to the long term archive.

###Configuration

1. On device level, add __*dcmLeadingCFindSCPQueryCacheStaleTimeout*__ 

          dcmLeadingCFindSCPQueryCacheStaleTimeout: PT5M

2. On device level, one can also add __*dcmLeadingCFindSCPQueryCacheSize*__ which defines the maximum number of cached Patient and Study attributes fetched from leading C-Find SCP. If it is absent, default value is 10. If __*dcmLeadingCFindSCPQueryCacheSize*__ attribute is set to 0, then one must set __*dcmLeadingCFindSCPQueryCacheStaleTimeout*__ to avoid out of memory issues.

3. Add a new dcmArchiveAttibuteCoercion objectClass as shown below

          dn: cn=Leading DCMQRSCP,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
          objectClass: dcmArchiveAttributeCoercion
          cn: Leading DCMQRSCP
          dcmDIMSE: C_STORE_RQ
          dicomTransferRole: SCP
          dcmAETitle: STORESCP
          dcmLeadingCFindSCP: DCMQRSCP

In the above configuration, DCMQRSCP is the AE Title of the Leading Archive and STORESCP is the AE Title of the Worklist Station or Viewers. Multiple __*dcmAETitle*__ attributes can be added depending upon the application.

### Testing using dcmTools

1. Start dcmqrscp tool to act as leading archive and feed the tool with a study using movescu

             dcmqrscp -b DCMQRSCP:11113 --dicomdir \tmp\DICOMDIR

2. Start storescp tool to act as viewer/worklist station, which should eventually receive updated patient/study object from dcmqrscp

             storescp -b STORESCP:11115

3. Modify patient/study attribute of original patient/study using archive UI (after it has been sent to the dcmqrscp tool). Now using movescu store the study/patient on STORESCP destination. The original study/patient should be received on STORESCP.

              movescu -c DCM4CHEE@localhost:11112 -m StudyInstanceUID=1.2.3.4.5 --dest STORESCP
