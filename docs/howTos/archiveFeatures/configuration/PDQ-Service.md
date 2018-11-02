## Overview

An PDQ service is needed if one intends to verify patients of archive with an external archive or with an external 
patient demographics query provider.
 
Patient Verification using PDQ service can be done in two ways : 
- [Scheduler triggered](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Patient-Verification-against-external-Patient-Demographics-Provider) 
- [User triggered Query](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/swagger.json#/PDQ-RS/queryPatientDemographics)
- [User triggered Update](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/swagger.json#/PDQ-RS/verifyPatientDemographics)

## Configuration

Ensure to create a [Remote AE](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Remote-Application-Entities) for 
external archive. (i.e. in the below explained case it is `EXTERNAL_ARCHIVE_AET`).

### Using Archive UI

- Go to `Menu->Configuration`, then on `Devices` page click on `Edit` of the `dcm4chee-arc` device. Go to `Extensions` 
and `Edit extension` of `Device Extension`. Again go to its `Extensions` and `Edit extension` of `Archive Device`. Go to 
its `Child objects` and select `+ Add a new PDQ Service` against the field 
`PDQ Service`. Enter the values for `PDQ Service ID`, `PDQ Service URI` (eg. `pdq-dicom:EXTERNAL_ARCHIVE_AET`. Note that 
`EXTERNAL_ARCHIVE_AET` here is the Remote AE acting as FINDSCP.), `PDQ Service Description`, `Patient Attributes` and 
`PDQ Service Property` (as shown in the example) and `Save`.

### Using LDAP

One may either
- create a LDIF file (e.g.):


        version: 1       
        dn: dcmPDQServiceID=Test PDQ,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmPDQService
        dcmPDQServiceID: Test PDQ
        dcmURI: pdq-dicom:EXTERNAL_ARCHIVE_AET
        dicomDescription: Test PDQ with External Archive
        dcmTag: 00100010
        dcmTag: 00100030
        dcmTag: 00100040
        dcmProperty: LocalAET=DCM4CHEE 
        -
        
    
   and import it to the LDAP Server by using the _ldapadd_ command line utility or the _LDIF Import..._ function of
[Apache Directory Studio](https://directory.apache.org/studio/) 

- or directly use the _New Entry..._ function to create corresponding _Exporter_ entries.

One may refer to [PDQ Service](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/pdqService.html) 
to understand the description of attributes.

Go to the Control tab on Configuration page in archive UI and reload the configuration.