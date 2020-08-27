## Overview

Create a [Unified Procedure Step (UPS)](http://dicom.nema.org/medical/dicom/current/output/html/part03.html#sect_7.11.1) 
using a template. 

UPS records can be created using a template in one of the following two ways, for eg : 
- Using a UPS Template to create UPS records to Study Instance UIDs (and optionally HL7 CX format Patient IDs) contained in a CSV file.
- Applying a UPS Template to create UPS records for matching studies.

These templates can be used for studies available in local as well as in external remote archives.

## Configuration

A UPS template shall be configured on : 
- Archive Device level : Go to `Configuration page -> Devices tab -> dcm4chee-arc -> Device Extension -> Archive Device 
Extension -> Child Objects -> UPS Templates` and add one.  

- A `Procedure Step Label` is a mandatory field and must always have a value set to it.  This can act as a `Batch ID` 
normally (currently) used in scheduled Export / Retrieve tasks.
- To process workitems after a certain delay set `Scheduled Procedure Step Start DateTime Delay`. If 
no value is set, the created UPS is processed immediately once the `UPS Processing Polling Interval` is reached. 
(Pre-configured default value for `UPS Processing Polling Interval` is set to `PT1M`)
- To include Study Instance UID in the root dataset of the created UPS, set `Include Study Instance UID` to `true`.
- Other optional values may be set as required depending on the function this UPS template shall cater to.