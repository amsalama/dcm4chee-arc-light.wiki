## Overview

Current implementation of queuing export tasks is done either when objects are stored to the archive or using RESTful 
services.  

Both of these are currently processed by Wildfly's Java Message Service API (JMS) subsystem, which is slated to be  
completely replaced by [Unified Worklist](http://dicom.nema.org/medical/dicom/current/output/html/part04.html#chapter_CC) 
as part of future archive development.

- [[Export received DICOM instances]]
- [[Export local studies using UPS Template]]