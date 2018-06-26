## Configuration

- The object storage for which `Deleter Threshold` has been configured, set `No Deletion Constraint` to `true`.

## Test

- Store objects of study in different associations to ensure that objects of one study are stored on different object 
storages. Use the [storescu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescu/README.md) tool.
- After waiting for the configured `Purge Storage Polling Interval`, one can see in the Wildfly server log that the study 
(which was distributed over several filesystems) has been deleted. 
- One can also verify directly from database records or also by verifying on individual filesystems that the objects of 
study have been deleted from all filesystems.