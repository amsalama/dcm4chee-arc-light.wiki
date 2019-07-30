## Overview

DCM4CHEE Archive implements the [Imaging Object Change Management](https://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol1.pdf#page=30) 
profile for the following : 
- [Rejection Note Stored (for Quality Reasons)](http://ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol3.pdf#page=159)
- [Rejection Note Stored (for Patient Safety Reasons)](http://ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol3.pdf#page=161)
- [Rejection Note Stored (for Incorrect Modality Worklist)](http://ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol3.pdf#page=162)
- [Rejection Note Stored (for Data Retention Expiry)](http://ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol3.pdf#page=163)

The rejection note may be stored before (using C-Store) or after (using C-Store or Archive UI) the objects have been stored to the archive.

## Configuration

By [default configuration](https://github.com/dcm4che/dcm4chee-arc-light/blob/master/dcm4chee-arc-assembly/src/main/resources/ldap/default-config.ldif), 
archive is already configured to receive above mentioned 4 rejection notes. 

One may also view the configuration by going  to `Menu -> Configuration -> Devices -> dcm4chee-arc -> Device Extension -> 
Archive device Extension -> Child Objects -> Rejection Note`.

To enable storing rejection note before objects to archive are stored, configure [Accept Rejection before Storage](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/rejectionNote.html#dcmacceptrejectionbeforestorage)

## Tests

The below mentioned tests may also be performed with [[Purge instance records from DB]] enabled.

### Instances Received Before Rejection Note

#### Patient Safety

The instances are accepted by the archive on C-Store. On receive of rejection note after the objects have been received, 
the rejected instances are hidden. The rejected instances can be viewed using IOCM_PAT_SAFETY Application Entity.

#### Incorrect MWL

The instances are accepted by the archive on C-Store. On receive of rejection note after the objects have been received, 
the rejected instances are hidden. The rejected instances can be viewed using IOCM_WRONG_MWL Application Entity.

#### Quality

The instances are accepted by the archive on C-Store. On receive of rejection note after the objects have been received, 
the rejected instances are hidden. The rejected instances can be viewed using IOCM_QUALITY Application Entity.

#### Retention Expired

The instances are accepted by the archive on C-Store. On receive of rejection note after the objects have been received, 
the rejected instances are marked for deletion. The rejected instances can be viewed using IOCM_EXPIRED Application Entity. 
By default configuration, the rejected instances and rejection notes are deleted by scheduler configured for [[Deletion of Rejected Instances]]  
after 1 day. The only reason to not immediately delete the rejected instances is to provide the user with opportunity 
to revoke the rejection of instances, if required. 

### Instances Received After Rejection Note Within Accept Rejection Note Before Storage Time Interval

#### Patient Safety

Rejection Note is accepted by the archive. If instances are received within the configured [Accept Rejection before Storage](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/rejectionNote.html#dcmacceptrejectionbeforestorage) 
time interval, these are accepted and hidden from the main view. The rejected instances can be viewed using IOCM_PAT_SAFETY Application Entity.

#### Incorrect MWL

Rejection Note is accepted by the archive. If instances are received within the configured [Accept Rejection before Storage](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/rejectionNote.html#dcmacceptrejectionbeforestorage) 
time interval, these are accepted and hidden from the main view. The rejected instances can be viewed using IOCM_WRONG_MWL Application Entity.

#### Quality

Rejection Note is accepted by the archive. If instances are received within the configured [Accept Rejection before Storage](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/rejectionNote.html#dcmacceptrejectionbeforestorage) 
time interval, these are accepted and hidden from the main view. The rejected instances can be viewed using IOCM_QUALITY Application Entity.

#### Retention Expired

Rejection Note is accepted by the archive. If instances are received within the configured [Accept Rejection before Storage](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/rejectionNote.html#dcmacceptrejectionbeforestorage) 
time interval, these are accepted, rejected and marked for deletion. The rejected instances can be viewed using IOCM_EXPIRED Application Entity.
By default configuration, the rejected instances and rejection notes are deleted by scheduler configured for [[Deletion of Rejected Instances]]  
after 1 day. The only reason to not immediately delete the rejected instances is to provide the user with opportunity 
to revoke the rejection of instances, if required. 

### Instances Received After Rejection Note After Accept Rejection Note Before Storage Time Interval

#### Patient Safety

Rejection Note is accepted by the archive. If instances are received after the configured [Accept Rejection before Storage](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/rejectionNote.html#dcmacceptrejectionbeforestorage) 
time interval, these are rejected with the reason `A771 - Subsequent occurrence of rejected Object`. The rejected 
instances can be viewed using IOCM_PAT_SAFETY Application Entity.

#### Incorrect MWL

Rejection Note is accepted by the archive. If instances are received after the configured [Accept Rejection before Storage](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/rejectionNote.html#dcmacceptrejectionbeforestorage) 
time interval, these are rejected with the reason `A771 - Subsequent occurrence of rejected Object`. The rejected 
instances can be viewed using IOCM_WRONG_MWL Application Entity.

#### Quality

Rejection Note is accepted by the archive. If instances are received after the configured [Accept Rejection before Storage](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/rejectionNote.html#dcmacceptrejectionbeforestorage) 
time interval, these are accepted and hidden from the main view. The rejected instances can be viewed using IOCM_QUALITY Application Entity.

#### Retention Expired

Rejection Note is accepted by the archive. If instances are received after the configured [Accept Rejection before Storage](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/rejectionNote.html#dcmacceptrejectionbeforestorage) 
time interval, these are accepted and are accessable in the main view. The effect is same as if the rejection note was 
not received. [The archive chooses to decide that the Data Retention Policy Expired rejection is no longer in force](http://ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol3.pdf#page=164).

