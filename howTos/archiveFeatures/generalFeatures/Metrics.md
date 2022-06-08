## Overview

Archive is pre-configured with following [Metrics](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/metrics.html) 
beneficial for debugging or performance estimations. 
- Write data-rate to _fs1_ storage
- Read data-rate from _fs1_ storage
- Object delete time on _fs1_ storage
- Send data-rate to _STORESCP_ remote destination
- Number of concurrent associations to _STORESCP_ remote destination
- DB update time on store
- Number of concurrent associations from _STORESCU_ equipment / modality
- Read data-rate from _STORESCU_ equipment / modality

As the metrics are not stored anywhere in the database, these are available only as long as the server is up and running. 
On any subsequent restarts of the archive, the metrics information is lost.

Also, by default the maximum retention period configured is 60 minutes. So if one wants to generate subsequent metrics 
information for a greater retention period, reconfigure the value in `Configuration -> Devices -> dcm4chee-arc -> 
Device Extension -> Archive Device Extension -> Child Objects -> Metrics`. Any metrics information done prior to the 
configuration changes are lost as well. 

Various metrics information is available in `Monitoring` page -> `Metrics` tab.  

## Metrics Replications

The above metrics may be changed or extended / cloned as per one's requirements to measure the metrics on various
configured storage descriptors, modalities storing objects to archive and / or retrieve destinations of objects sent
from the archive.

Below 3 examples are shown simulating metrics replications for
- Remote workstation : Destination of images retrieved from archive
- Remote modalities : Storing studies to archive
- User defined storage

### Clone _Send data-rate to **STORESCP** remote destination_ to have similar metrics for Siemens Workstation

- Ensure Siemens workstation is configured as [[Remote Application Entity]] 
- Clone _Send data-rate to **STORESCP** remote destination_ and replace the AET with Siemens workstation AET (eg. WS_SIEMENS01)

![send-data-rate_clone.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/metrics/send-data-rate_clone.png)

![send-data-rate_remote_ws.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/metrics/send-data-rate_remote_ws.png)

### Clone _Read data-rate from **STORESCU** equipment / modality_ to have similar metrics for GE CT equipment

- Clone _Read data-rate from **STORESCU** equipment / modality_ and replace the AET with GE CT equipment AET (eg. MOD_GECT01)

![read-data-rate_clone.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/metrics/read-data-rate_clone.png)

![read-data-rate_remote_mod.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/metrics/read-data-rate_remote_mod.png)

### Clone _Write data-rate to **fs1** storage_ to have similar metrics for user defined storage 

- Ensure user defined storage is configured as one of [Storages](https://github.com/dcm4che/dcm4chee-arc-light/wiki/HowTos#storages)
- Clone _Write data-rate to **fs1** storage_ and replace the Storage ID values with configured value for user defined storage (eg. user-defined-storage)

![write-data-rate_clone.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/metrics/write-data-rate_clone.png)

![write-data-rate_storage.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/metrics/write-data-rate_storage.png)