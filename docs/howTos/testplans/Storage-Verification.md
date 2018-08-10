## Overview

This feature enables user to do storage verifications of all new incoming studies using a scheduler. User does not need 
to trigger storage commitment using DIMSE or RESTful services. The feature is also useful when the requirement is that 
the archive should keep verifying the integrity of objects of studies. One can also set a period to have this storage 
verification in regular intervals.

## Configuration

To trigger storage verification by scheduler, two basic attributes need to be configured (and are required for all other 
use cases explained below)
- Go to `Configuration` page of Archive UI, `Devices` tab and edit `dcm4chee-arc` device. `Edit extension` of `Device Extension`, 
next `Edit extension` of `Archive Device` and then to `Attributes` section.
- Enter values against fields `Storage Verification Initial Delay` and `Storage Verification Polling Interval` and `Save`. 

Doing so, will trigger storage verification for new incoming studies _**only once**_.

### Use Cases

1. Storage Verification in Regular Intervals.
- Add `Storage Verification Period` and `Save`. 

  This ensures that new tasks will get created in the database based on the period that is set. For eg. if you set period 
to `1 day (P1D)`, storage verification will take place every day for the studies you send today after doing the basic 
configuration explained above.

2. Storage Verification at Predefined Schedule(s)
- Add one or more `Storage Verification Schedule` and `Save`. 

  This is useful when one wants to postpone the scheduler triggered storage verification to off busy hours. 
For eg. `hour=23-24` (Everyday between 11pm and midnight) or `hour=23-24 dayOfWeek=6-0` (Only on Saturday and Sunday 
between 11pm and midnight)

3. Distribute storage verification tasks over several archives in a clustered archive network.
- Add `Maximal scheduled Storage Verifications` and `Save`.

### Additional Optional Configurations

Below attributes can be changed/added based on one's requirements. Below values show defaults.
- `Storage Verification Fetch Size` is set to 100. 
- `Storage Verification Batch ID` by default has no value, but one may add a value if one wants to associate the storage 
verification tasks with a batch.
- `Storage Verification AE Title` is set to DCM4CHEE. 

## Tests

Currently the Storage Verification Tasks can be accessed only with RESTful services, as it is not yet available in 
archive UI. After doing the above configuration, one may directly check in the database (`stgver_task` and `series` tables) 
or use [RESTful services](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/swagger.json#/STGVER-RS) 
to view the tasks. 