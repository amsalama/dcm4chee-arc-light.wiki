This page gives an overview of tests that can be performed if archive uses several filesystems as cache storage and deletion 
of least recently accessed studies needs to be triggered for these filesystems. 

- For each of the 3 cases discussed below, it is presumed that objects of study are stored on several filesystems.
and deleter threshold has been set only for one of the filesystems. 
- Objects (of least recently accessed studies) present on different filesystems shall be deleted even when deleter 
threshold is not present on all filesystems but only one filesystem. 

## Basic Configuration

- Configure multiple [Object Storage](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Generic-Storage).
- For one of the Object Storage configured above, set a `Deleter Threshold`.
- Reference each of the object storage configured above on the `DCM4CHEE` Application Entity Archive Network AE Extension 
level (dcm4chee-arc device -> Child Objects -> DCM4CHEE -> Network AE Extension -> Archive Network AE Extension) against 
the field `Object Storage ID`.
- Set the `Object Storage Count` to the total number of object storages that one configured above.
- On archive device level (dcm4chee-arc device -> Device Extension -> Archive Device Extension), set the `Purge Storage Polling Interval`.

## Case 1 : Unconstrained Deletion

### Configuration

- The object storage for which `Deleter Threshold` has been configured, set `No Deletion Constraint` to `true`.

### Test

- Store objects of study in different associations to ensure that objects of one study are stored on different object 
storages. Use the [storescu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescu/README.md) tool.
- After waiting for the configured `Purge Storage Polling Interval`, one can see in the Wildfly server log that the study 
(which was distributed over several filesystems) has been deleted. 
- One can also verify directly from database records or also by verifying on individual filesystems that the objects of 
study have been deleted from all filesystems.

## Case 2 : Study available on Nearline Storage

### Brief Description

It is presumed that study is also available on nearline storage.

### Configuration

- Also configure a [Nearline Storage](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Nearline-Storage). On this nearline 
storage set `Retrieve Cache Storage ID` as the ID of one of the Object Storage (one which has `Deleter Threshold` 
configured). 
- For the Object Storage (one which has `Deleter Threshold` configured and which is also used as `Retrieve Cache Storage ID` for the nearline 
storage), set `Export Storage ID` to Storage ID of the nearline storage. 

### Test

- Store objects of study in different associations to ensure that objects of one study are stored on different object 
storages. Use the [storescu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescu/README.md) tool.
- Export objects to nearline storage using UI or by export rule.
- After waiting for the configured `Purge Storage Polling Interval`, one can see in the Wildfly server log that the study 
(which was distributed over several filesystems) has been deleted. 
- One can also verify on individual filesystems that the objects of study have been deleted from all filesystems.
- The study still remains accessible over UI (and also has records in database).

## Case 3 : Study available on External Long Term Archive

### Brief Description

It is presumed that study is also available on nearline storage.

### Configuration

Refer 

### Test

- Store objects of study in different associations to ensure that objects of one study are stored on different object 
storages. Use the [storescu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescu/README.md) tool.
- After waiting for the configured `Purge Storage Polling Interval`, one can see in the Wildfly server log that the study 
(which was distributed over several filesystems) has been deleted. 
- One can also verify on individual filesystems that the objects of study have been deleted from all filesystems.
- The study still remains accessible over UI (and also has records in database).