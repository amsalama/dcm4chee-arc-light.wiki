## Overview 

Enable this feature to set expiration date to studies of a patient on receive of HL7 messages referencing the patient.

## Configuration

### Using Archive UI

- HL7 Study Retention Policy can be configured on : 
    - Archive device level : Set expiration date to studies on receive of HL7 messages by **any** HL7 Application of Archive
     
      Go to `Menu->Configuration`, then on `Devices` page, `Edit` the 
    `dcm4chee-arc` device. Go to `Extensions` and `Edit extension` of `Device Extension`. Again go to its `Extensions` 
    and `Edit extension` of `Archive device`. 
    - Archive HL7 application extension level : Set expiration date to studies on receive of HL7 messages by **this** 
    HL7 Application of Archive
      
      Go to `Menu->Configuration`, then on `Devices` page and  
    `Edit` the `dcm4chee-arc` device. Go to `Extensions` and `Edit extension` of `Device Extension`. Go to `Child Objects` 
    and select the HL7 application for which this feature needs to be configured. Go to `Extensions` and `Edit extension` 
    of `Archive HL7 Application`. 
- In its `Child Objects` add `HL7 Study Retention Policy`. Specify `Name`, `Application Entity (AE) title` and either 
`Minimal Study Retention Period` **or** `Maximal Study Retention Period` and one or more optional fields `Rule Priority`, 
`Conditions` and `Start Retention Period on Study Date` and `Save`.

Doing so will trigger setting expiration date to studies of patient for which _**any processed**_ HL7 Message referencing 
this patient is received by archive. 

### Using LDAP

One may either create a LDIF file (e.g.):

- To configure on Archive device level,


        version: 1
        dn: cn=Increase Retention Period,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: hl7StudyRetentionPolicy
        cn: Increase Retention Period
        dicomAETitle: DCM4CHEE
        dcmRetentionPeriod: P1Y
		
- To configure on Archive HL7 application level,


        version: 1
        dn: cn=Increase Retention Period,hl7ApplicationName=DCM4CHEE|HL7APP,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: hl7StudyRetentionPolicy
        cn: Increase Retention Period
        dicomAETitle: DCM4CHEE
        dcmRetentionPeriod: P1Y
        

   and import it to the LDAP Server by using the _ldapmodify_ command line utility.

- or directly use its _New Entry..._ function to create corresponding _HL7 Study Retention Policy_ entries of 
[Apache Directory Studio](https://directory.apache.org/studio/) on Device Level (e.g.: `dicomDeviceName=dcm4chee-arc`) or on 
Archive HL7 Application Level (e.g: `hl7ApplicationName=DCM4CHEE|HL7APP`) of the Archive Configuration. 

One may refer to [HL7 Study Retention Policy](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/hl7StudyRetentionPolicy.html#id1) 
to understand the description of attributes.

Refer [ISO-8601 Duration format](https://en.wikipedia.org/wiki/ISO_8601#Durations) for more know-how on Durations.

Go to the Control tab on Configuration page in archive UI and reload the configuration.

## Use Cases

- If study does not have expiration date, then on receive of HL7 messages referencing the patient of this study, the 
configured value i.e. `Minimal Study Retention Period` **or** `Maximal Study Retention Period` shall get applied.
- If retention period should be started on Study Date, then set `Start Retention Period on Study Date` to `True` else 
current date shall be considered.
- If expiration date of study is 
    
    - _before minimal retention period_, the resultant expiration date of studies will be _increased_.
    - _after maximal retention period_, the resultant expiration date of studies will be _decreased_.
    - _between minimal and maximal retention periods_, the resultant expiration date of studies will remain _unchanged_.

## Testing

### Required dcm4che Tools

- [hl7snd](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-hl7snd/README.md)
  simulating the HL7 Sender (e.g. DSS/Order Filler), which sends the HL7 messages to archive.

### Verification

- Select a study which already has an expiration date set to it. Else refer [Study Retention Policy](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Study-Retention-Policy) 
to set expiration date to studies on receive of studies in the archive. One may even use UI to set the expiration date. 
(See the `Set/Change expired date` icon against each study). For test purpose, set the expiration date which less than 
1 year from now. (See configuration above, eg taken is `1Y` for `Minimal Study Retention Period`)
- Verify in Private Attributes `Study Expiration Date` if the expiration date was set (using UI or by Study Retention Policy)
- Send HL7 message (referencing patient of this study) to archive using hl7snd tool
    
        hl7snd -c <host>:<port> /path-to-hl7-msg
- Refresh or Search Studies again to verify new value against Private Attributes `Study Expiration Date` field (picked 
from value configured for `Minimal Study Retention Period` in `HL7 Study Retention Policy`) 