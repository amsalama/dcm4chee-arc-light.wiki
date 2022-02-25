## Overview

DICOM Objects in the archive may be rejected for 
- Data Retention Expiry
- Incorrect Modality Worklist
- Patient Safety
- Quality

reasons. These rejections may be triggered either by [Rejection Note Stored [RAD-66]](https://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#page=455)
transaction or by invocation any one of the [Imaging Object Change Management - rejection](https://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/openapi.json#/IOCM-RS) services. 

Each query retrieve view is capable of either showing or hiding instances which are not rejected or rejected. 
Additionally, these views are also capable of showing or hiding rejection notes created in the archive on rejection of 
instances.

Archive consists of following Query Retrieve Views by default :

|**Query Retrieve View**|**Meaning**|
|---|---|
|dataRetentionPolicyExpired|- Shows instances [rejected for Data Retention Expiry reasons](https://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#page=461) <br> - Hides instances not rejected for any reason|
|incorrectModalityWorklistEntry|- Shows instances [rejected for Incorrect Modality Worklist reasons](https://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#page=460) <br> - Hides instances not rejected for any reason|
|rejectedForPatientSafetyReasons|- Shows instances [rejected for Patient Safety Reasons reasons](https://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#page=459) <br> - Hides instances not rejected for any reason|
|rejectedForQualityReasons|- Shows instances [rejected for Quality reasons](https://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#page=457) <br> - Hides instances not rejected for any reason|
|hideRejected|- Shows instances not rejected for any reason <br> - Hides instances rejected for : <br> &nbsp;&nbsp; - [Incorrect Modality Worklist](https://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#page=460) <br> &nbsp;&nbsp; - [Patient Safety](https://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#page=459) <br> &nbsp;&nbsp; - [Quality](https://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#page=457) <br> &nbsp;&nbsp; - [Data Retention Expiry](https://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#page=461) <br> &nbsp;&nbsp; reasons. <br> - Hides rejection notes created on rejection of instances for [Data Retention Expiry](https://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#page=461) reasons <br> - Shows rejection notes created on rejection of instances for : <br> &nbsp;&nbsp; - [Incorrect Modality Worklist](https://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#page=460) <br> &nbsp;&nbsp; - [Patient Safety](https://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#page=459) <br> &nbsp;&nbsp; - [Quality](https://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#page=457) <br> &nbsp;&nbsp; reasons.|
|regularUse|- Shows instances not rejected for any reason <br> - Hides instances rejected for : <br> &nbsp;&nbsp; - [Incorrect Modality Worklist](https://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#page=460) <br> &nbsp;&nbsp; - [Patient Safety](https://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#page=459) <br> &nbsp;&nbsp; - [Quality](https://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#page=457) <br> &nbsp;&nbsp; - [Data Retention Expiry](https://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#page=461) <br> &nbsp;&nbsp; reasons. <br> - Shows rejection notes created on rejection of instances for : <br> &nbsp;&nbsp; - [Incorrect Modality Worklist](https://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#page=460) <br> &nbsp;&nbsp; - [Patient Safety](https://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#page=459) <br> &nbsp;&nbsp; - [Quality](https://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#page=457) <br> &nbsp;&nbsp; - [Data Retention Expiry](https://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#page=461) <br> &nbsp;&nbsp; reasons.|

These query retrieve views are essential in configuration of [[AE Title(s) of the Archive]]