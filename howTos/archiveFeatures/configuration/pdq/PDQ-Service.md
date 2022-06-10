## Overview

[PDQ service descriptor](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/pdqService.html) configuration 
intended for verification of patients of archive with an external archive or with an external patient demographics query 
provider. 

Patient Verification using PDQ service descriptor can be executed as : 
- [Scheduler triggered](Patient-Verification-against-external-Patient-Demographics-Provider) 
- [User triggered Query](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/openapi.json#/PDQ-RS/queryPatientDemographics)
- [User triggered Update](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/openapi.json#/PDQ-RS/updatePatientDemographics)

using either 
- [[DICOM PDQ Service]]
- [[HL7 PDQ Service]]
- [[FHIR HL7 PDQ Service]]