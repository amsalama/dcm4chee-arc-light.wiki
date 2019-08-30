## Overview

As per IHE, in the [Instance Availability Notification transaction (RAD-49)](http://ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol3.pdf#page=102),
an archive sends message to relevant actors informing them of availability status of newly stored DICOM objects.

For more information, one may also refer Instance Availability Notification [Information Object Definition](http://dicom.nema.org/medical/dicom/current/output/html/part03.html#sect_B.24) 
and [Service Class](http://dicom.nema.org/medical/dicom/current/output/html/part04.html#chapter_R).

Currently the archive supports sending of Instance Availability Notification for following cases : 

- [[MPPS Supported by Modality]]
- [[MPPS Not Supported by Modality]]
- [[Export Triggered IAN]]