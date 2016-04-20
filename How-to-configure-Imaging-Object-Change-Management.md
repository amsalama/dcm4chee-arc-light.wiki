dcm4chee-arc 5 supports the _IHE Imaging Object Change Management Integration Profile_ as _Image Manager/Image Archive_ (s. [IHE Radiology Technical Framework, Volume 1](http://ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol1.pdf), p. 251ff).

## IOCM Configuration Basics

To understand the IOCM configuration, we explain configuration of two objects of dcm4chee-arc Device i.e. QueryRetrieveView and RejectionNote. Instances can be marked for deletion for reasons : Data Retention Policy Expired, Incorrect Modality Worklist Entry, Rejected for Patient Safety Reasons, Rejected for Quality Reasons. 

**QueryRetrieveView** 

dcmShowInstancesRejectedByCode 
````
Instances/objects which were rejected (for eg. (113001, DCM, "Rejected for Quality Reasons")) will be seen in this view. One can have multiple 'dcmShowInstancesRejectedByCode' attributes with different Rejection codes.
````
dcmHideRejectionNoteWithCode
````
Instances/objects which were rejected (for eg. (113039, DCM, "Data Retention Policy Expired")) will not be displayed in this view
````
dcmHideNotRejectedInstances
````
This is a boolean value. If set to TRUE, it means that the instances/objects which were not rejected is not shown in the view
````

Currently in the archive, for the view with AE Title as DCM4CHEE ,  
````
dcmHideRejectionNoteWithCode : (113039, DCM, "Data Retention Policy Expired")
````
For the view with AE Title as DCM4CHEE_ADMIN,
````
dcmHideRejectionNoteWithCode : (113039, DCM, "Data Retention Policy Expired")
dcmShowInstancesRejectedByCode : (113001, DCM, "Rejected for Quality Reasons")
````
For the view with AE Title as DCM4CHEE_TRASH,
````
dcmHideNotRejectedInstances : TRUE
dcmShowInstancesRejectedByCode : (113001, DCM, "Rejected for Quality Reasons")
dcmShowInstancesRejectedByCode : (113037, DCM, "Rejected for Patient Safety Reasons")
dcmShowInstancesRejectedByCode : (113038, DCM, "Incorrect Modality Worklist Entry")
dcmShowInstancesRejectedByCode : (113039, DCM, "Data Retention Policy Expired")
````

**RejectionNote**

dcmOverwritePreviousRejection 
````
 Instances/objects which were rejected (for eg. (113001, DCM, "Rejected for Quality Reasons")), will now be overwritten if same instance/object is rejected with 'Incorrect Modality Worklist Entry' (assuming that RejectionNote is being configured in ldap for Incorrect Modality Worklist Entry)
````
dcmAcceptPreviousRejectedInstance
````
This attribute can take any one of the 3 values
RESTORE : Archive restores back - the previously rejected instance/object if received again.
REJECT : Archive rejects - the previously rejected instance/object if received again.
IGNORE : Archive ignores - the previously rejected instance/object if received again.
````
dcmDeleteRejectedInstanceDelay
````
This attribute takes delay value in ISO-8601 duration format PnDTnHnMn.nS after which instances rejected by a particular rejection note are deleted. Infinite if absent.
````
dcmDeleteRejectionNoteDelay
````
This attribute takes delay value in ISO-8601 duration format PnDTnHnMn.nS after which particular rejection notes are deleted. Infinite if absent.
````

**Configuration for Auto Deletion of Rejected Instances or Rejection Notes**

On Device level (already present in archive ldap configuration)
````
dcmDeleteRejectedPollingInterval: PT5M
dcmDeleteRejectedFetchSize: 10
````
On RejectionNote object level (can be added as per user requirement)
````
dcmDeleteRejectedInstanceDelay : PT1M
dcmDeleteRejectionNoteDelay : PT1M
````
