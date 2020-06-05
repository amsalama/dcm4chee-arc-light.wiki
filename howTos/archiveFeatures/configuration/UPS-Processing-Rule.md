## Overview

A created [Unified Procedure Step (UPS)](http://dicom.nema.org/medical/dicom/current/output/html/part03.html#sect_7.11.1) 
may be processed using a UPS Processing rule. Default configuration of archive is already pre-configured with an UPS 
processing rule for `DICOM_EXPORT` which exports the DICOM objects received by archive if also an [[UPS on Store]] is 
configured. 

## Configuration

A rule for processing UPS may be configured either on : 
- Archive Device level : Go to `Configuration page -> Devices tab -> dcm4chee-arc -> Device Extension -> Archive Device 
Extension -> Child Objects -> UPS Processing Rules` and add one. This rule shall be applied on DICOM objects received by 
**any** AE. 
- Archive Network AE level : Go to `Configuration page -> Devices tab -> dcm4chee-arc -> Child Objects -> Network AEs -> 
DCM4CHEE -> Network AE Extension -> Archive Network AE Extension -> Child Objects -> UPS Processing Rules` and add one. 
This rule shall be applied on DICOM objects received by **this** AE. 

