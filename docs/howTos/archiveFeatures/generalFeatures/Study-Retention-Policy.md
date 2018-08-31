## Overview

One can retain studies/series for specified periods of time and [reject the expired studies/series automatically once 
the retention period is over](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Rejection-of-Expired-Studies).

![study-retention-policy.puml](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/study-retention-policy.puml)

## Configuration

### Using Archive UI

1. Go to `Menu->Configuration`, then on `Devices` page, `Edit` the `dcm4chee-arc` device. `Edit Extension` of `Device Extension`,
then `Edit Extension` of `Archive Device`.
2. In the `Child Objects`, create `Study Retention Policy` as required. See below for example values.


### Using LDAP
One may either
- create a LDIF file (e.g.):

        version: 1		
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

One may refer to [Study Retention Policy](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/studyRetentionPolicy.html#id1) 
to understand the description of attributes.

Go to the Control tab on Configuration page in archive UI and reload the configuration.

## Testing

1. Store a study to archive whose objects have slice thickness as 0.75 (as shown above in configuration)

          storescu -c DCM4CHEE@localhost:11112  /path_to_study.dcm

2. Using the user interface of archive, see the expiration date set in the private attributes as shown below :

![study_retention_policy.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/study_retention_policy.png)