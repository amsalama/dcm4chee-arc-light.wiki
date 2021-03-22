## Overview

This feature can be enabled to auto forward the DICOM objects as they are received in the DCM4CHEE archive. It is useful 
when one wants to either : 
- Use [[External DICOM Archive for long term storage]]
- Send copies of received studies to remote destinations or remote web servers
   - [[Forward received instances to remote AE]]
   - [[Forward received instances to remote STOW-RS server]]

Alternatively, choose [[UI triggered DICOM export]] to store studies to a destination using archive's user interface 
instead of forwarding based on rules.

## Queued Export Triggered Additional Features :

With Queued Export one can also send out :
- Instance Availability Notification : After study/series/objects are exported to a destination, send an
  Instance Availability Notification to one or more system(s). Refer [Export Triggered IAN](Export-Triggered#ui-based-export-triggered-ian)
- Storage Commitment request : After study/series/objects are exported to a destination, send a [[Storage Commitment]]
  request to system. See [[Export Triggered Storage Commitment]]

## Monitoring Export Tasks for Queued Export

- Go to the `Monitoring` page -> `Export` tab.
- Set the filters and query for the Export tasks. Export tasks count may be obtained as well or use `Download CSV` to
  get the results in a csv file.
- Optionally choose to `reschedule/cancel/delete` a single Export Task (icons available against each task, hover for info) .
- From the `All actions` dropdown, optionally choose to :
   - `Reschedule all matching tasks` by selecting a appropriate `Status`.
   - `Cancel all matching tasks` by selecting either `SCHEDULED` or `IN PROCESS` as `Status`.
   - `Delete all matching tasks`.