## Overview

One can retain studies/series for specified periods of time and expire them automatically once the retention period is over.

![study-retention-policy.puml](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/study-retention-policy.puml)

## Configuration

### Using Archive UI

1. Go to `Menu->Configuration`, then on `Devices` page, `Edit` the `dcm4chee-arc` device. `Edit Extension` of `Device Extension`,
then `Edit Extension` of `Archive Device`.
2. Configure values for mandatory fields `Reject Expired Studies Polling Interval`, `Reject Expired Studies Polling Start Time`, 
`Reject Expired Studies AE Title` _**(ensure that you have an Application Entity with Archive AE Extension created with this value, for  Rejection of expired study/Series to work)**_ 
and optional fields `Reject Expired Studies Fetch Size`, `Reject Expired Series Fetch Size` and `Expire Series Individually`
as needed. You may or may not change value of field `Allow Rejection For Data Retention Policy Expired` and `Save`. 
3. Next Go to `Child Objects` and create `Study Retention Policy` as required. See below for example values.


### Using LDAP
One may either
- create a LDIF file (e.g.):

        version: 1
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmRejectExpiredStudiesPollingInterval
        dcmRejectExpiredStudiesPollingInterval: P1D
        -
        
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmRejectExpiredStudiesPollingStartTime
        dcmRejectExpiredStudiesPollingStartTime: 00:00:00
        -
		
		dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmAllowRejectionForDataRetentionPolicyExpired
        dcmAllowRejectionForDataRetentionPolicyExpired: NEVER
        -
		
		dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmRejectExpiredStudiesFetchSize
        dcmRejectExpiredStudiesFetchSize: 10
        -
        
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmRejectExpiredSeriesFetchSize
        dcmRejectExpiredSeriesFetchSize: 10
        -
		
		dn: cn=THIN_SLICE,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: add
        objectClass: dcmStudyRetentionPolicy
        objectClass: top
        dcmRetentionPeriod: P2W
        cn: THIN_SLICE
		-
		
		dn: cn=THIN_SLICE,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmExpireSeriesIndividually
        dcmExpireSeriesIndividually: TRUE
		-
		
		dn: cn=THIN_SLICE,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmProperty
        dcmProperty: SendingApplicationEntityTitle=MODALITY1
		-
		
		dn: cn=THIN_SLICE,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmProperty
        dcmProperty: SliceThickness=0.75
		-

		dn: cn=THIN_SLICE,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmStartRetentionPeriodOnStudyDate
        dcmStartRetentionPeriodOnStudyDate: true
		-
		
		dn: cn=THIN_SLICE,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmRulePriority
        dcmRulePriority: 1
		-
		
    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) 
to add attributes on Device level (e.g.: `dicomDeviceName=dcm4chee-arc`) in the Archive Configuration. 

One may refer to [Archive Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveDevice.html#id1) 
and [Study Retention Policy](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/studyRetentionPolicy.html#id1) 
to understand the description of attributes.

Refer [ISO-8601 Duration format](https://en.wikipedia.org/wiki/ISO_8601#Durations) for more know-how on Durations.

Go to the Control tab on Configuration page in archive UI and reload the configuration.

## Testing

1. Store a study to archive whose objects have slice thickness as 0.75 (as shown above in configuration)

          storescu -c DCM4CHEE@localhost:11112  /path_to_study.dcm

2. Using the user interface of archive, see the expiration date set in the private attributes as shown below :

![study_retention_policy.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/study_retention_policy.png)