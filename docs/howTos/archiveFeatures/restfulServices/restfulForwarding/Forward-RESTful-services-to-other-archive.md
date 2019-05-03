## Overview

This feature provides the user to synchronize the archives. The local changes done on one archive by IOCM-RS services or 
by MWL-RS services can be forwarded to second archive and vice-versa. By doing so both the archives will remain updated 
with the changes done on either side. Refer [Remote Application Entity](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Remote-Application-Entities)
to configure the second archive.

RESTful services forwarding is supported for following :  

- [[Unsecured Archive Non TLS]]
- [[Unsecured Archive TLS]]
- [[Secured Archive Non TLS]]
- [[Secured Archive TLS]]

Trigger any RESTful service, for eg. `Create Patient` (ensure this option is configured in RS Forward rule); go to 
`Monitoring page` -> `Queues Tab` -> select Queue `RESTful Forward Tasks` and `Submit` to see the results.