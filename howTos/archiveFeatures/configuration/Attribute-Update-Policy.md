Below values and their descriptions indicate the behaviour of update policy for already extracted attributes (into the DB), applicable  
- On receive of subsequent DICOM objects of existing Series/Study/Patient. Related configuration [Attribute Update Policy on respective Attribute Filters](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/attributeFilter.html) for each of the specified [Series](https://github.com/dcm4che/dcm4chee-arc-light/blob/master/dcm4chee-arc-assembly/src/main/resources/ldap/default-config.ldif#L2657-L2687) / [Study](https://github.com/dcm4che/dcm4chee-arc-light/blob/master/dcm4chee-arc-assembly/src/main/resources/ldap/default-config.ldif#L2614-L2655) / [Patient](https://github.com/dcm4che/dcm4chee-arc-light/blob/master/dcm4chee-arc-assembly/src/main/resources/ldap/default-config.ldif#L2697-L2761) Attribute Entity
- On receive of further updates of existing modality worklist items or modality performed procedure steps or unified worklist items. Related configuration [Attribute Update Policy on respective Attribute Filters](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/attributeFilter.html) for [MWL](https://github.com/dcm4che/dcm4chee-arc-light/blob/master/dcm4chee-arc-assembly/src/main/resources/ldap/default-config.ldif#L2398-L2484) / [MPPS](https://github.com/dcm4che/dcm4chee-arc-light/blob/master/dcm4chee-arc-assembly/src/main/resources/ldap/default-config.ldif#L2560-L2603) / [UPS](https://github.com/dcm4che/dcm4chee-arc-light/blob/master/dcm4chee-arc-assembly/src/main/resources/ldap/default-config.ldif#L2486-L2558)
- On receive of [Link Instances with MWL entry](https://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/openapi.json#/IOCM-RS/LinkInstancesWithMWLEntry) service requests triggered by REST clients or archive UI. Effective on configuration of [Link MWL Entry Update Policy](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveNetworkAE.html#dcmlinkmwlentryupdatepolicy).
- On receive of [Copy Instances to Study](https://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/openapi.json#/IOCM-RS/CopyInstances) or [Move Instances to Study](https://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/openapi.json#/IOCM-RS/MoveInstances) service requests triggered by REST clients or archive UI. Effective on configuration of [Copy Move Update Policy](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveNetworkAE.html#dcmcopymoveupdatepolicy).

Enumerated values : 

- SUPPLEMENT : The attributes will be overwritten. _**Any extra attributes with not null values will be added**_.

- MERGE : The attributes will be overwritten. _**Any attributes with not null values, shall not be overwritten by 
attributes with null values**_.

- OVERWRITE : The attributes will be overwritten. _**Any attributes with not null values, shall be overwritten by 
attributes with null values**_.

- REPLACE : The attributes will be _**completely**_ overwritten.

- PRESERVE : The attributes will be preserved. _**Any extra attributes will be nullified**_.
