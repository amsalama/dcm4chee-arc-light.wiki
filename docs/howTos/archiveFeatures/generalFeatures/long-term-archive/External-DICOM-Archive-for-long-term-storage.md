## Overview

This feature enables configuration of an external DICOM archive for long term storage of studies. The feature can be 
divided in two parts :  

- [[Forward to Long Term Archive]]
- [[Retrieve from Long Term Archive]]

One may also refer [Backup of Nearline storage](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Backup-of-Nearline-Storage-System) 
if the requirement is such that your archive has a nearline storage system, but eventually you also want to backup data  
from this nearline storage system (which may have storage space limitations after some time) to an external long term 
archive, sooner or later for retrieval purposes. 