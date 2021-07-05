## Overview

An PDQ service is needed if one intends to verify patients of archive with an external archive or with an external 
patient demographics query provider.
 
Patient Verification using PDQ service can be done as : 
- [Scheduler triggered](Patient-Verification-against-external-Patient-Demographics-Provider) 
- [User triggered Query](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/openapi.json#/PDQ-RS/queryPatientDemographics)
- [User triggered Update](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/openapi.json#/PDQ-RS/updatePatientDemographics)

using either 
- [[DICOM PDQ Service]]
- [[HL7 PDQ Service]]