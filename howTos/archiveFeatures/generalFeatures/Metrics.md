## Overview

Archive is pre-configured with certain metrics which may be beneficial for debugging or performance estimations. Currently 
these are for measuring the following : 
- Write data-rate to fs1
- Read data-rate from fs1
- Object delete time on fs1
- Send data-rate to STORESCP
- Number of concurrent associations to STORESCP
- DB update time on store
- Number of concurrent associations from STORESCU
- Read data-rate from STORESCU

The above metrics may be changed or extended / cloned as per one's requirements to measure the metrics on various 
configured storage descriptors, modalities storing objects to archive and / or retrieve destinations of objects sent 
from the archive.

As the metrics are not stored anywhere in the database, these are available only as long as the server is up and running. 
On any subsequent restarts of the archive, the metrics information is lost.

Also, by default the maximum retention period configured is 60 minutes. So if one wants to generate subsequent metrics 
information for a greater retention period, reconfigure the value in `Configuration -> Devices -> dcm4chee-arc -> 
Device Extension -> Archive Device Extension -> Child Objects -> Metrics`. Any metrics information done prior to the 
configuration changes are lost as well. 

Various metrics information is available in `Monitoring` page -> `Metrics` tab.  