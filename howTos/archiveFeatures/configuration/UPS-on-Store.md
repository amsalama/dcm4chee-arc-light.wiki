## Overview

Create a [Unified Procedure Step (UPS)](http://dicom.nema.org/medical/dicom/current/output/html/part03.html#sect_7.11.1) 
on receive of DICOM objects using UPS on Store rule.

## Configuration 

A rule for UPS on store may be configured either on : 
- Archive Device level : Go to `Configuration page -> Devices tab -> dcm4chee-arc -> Device Extension -> Archive Device 
Extension -> Child Objects -> UPS on Store Rules` and add one. This rule shall be applied on DICOM objects received by 
**any** AE. 
- Archive Network AE level : Go to `Configuration page -> Devices tab -> dcm4chee-arc -> Child Objects -> Network AEs -> 
DCM4CHEE -> Network AE Extension -> Archive Network AE Extension -> Child Objects -> UPS on Store Rules` and add one. 
This rule shall be applied on DICOM objects received by **this** AE. 

A `Procedure Step Label` is a mandatory field and must always have a value set to it. For [[Export received DICOM instances]] 
feature, configure the value of this field to be same as value of `Procedure Step Label` in [[UPS Processing Rule]]. 