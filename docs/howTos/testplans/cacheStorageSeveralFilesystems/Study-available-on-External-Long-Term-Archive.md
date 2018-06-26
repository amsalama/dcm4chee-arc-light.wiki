## Brief Description

It is presumed that study is also available on long term archive. Refer 
[Forward to Long Term Archive](https://github.com/dcm4che/dcm4chee-arc-light/wiki/External-DICOM-Archive-for-long-term-storage#forward-to-long-term-archive--delete-from-current-archive) 
for understanding the flow diagram, configuration and testing.

## Configuration

- Refer [Forward to Long Term Archive](https://github.com/dcm4che/dcm4chee-arc-light/wiki/External-DICOM-Archive-for-long-term-storage#forward-to-long-term-archive--delete-from-current-archive-1) 
configuration.

## Test

- Start the [dcmqrscp](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-dcmqrscp/README.md) tool 
which shall be acting as a long term archive, since this tool can also simulate storage commitment SCP.
- Store objects of study in different associations to ensure that objects of one study are stored on different object 
storages. Use the [storescu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescu/README.md) tool.
- Verify that export rule triggers the forwarding of objects of study to dcmqrscp.
- Also verify the storage commitment request and responses between DCM4CHEE and DCMQRSCP.
- After waiting for the configured `Purge Storage Polling Interval`, one can see in the Wildfly server log that the study 
(which was distributed over several filesystems) has been deleted. 
- One can also verify on individual filesystems that the objects of study have been deleted from all filesystems.
- The study still remains accessible over UI (and also has records in database).