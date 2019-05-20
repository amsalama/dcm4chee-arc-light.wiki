## Overview

This feature allows scheduler triggered or user triggered patient(s) verification against external Patient Demographics 
Provider(s). It also provides an option to verify the patient(s) once or keep verifying it periodically.

The [user triggered services](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/swagger.json#/PDQ-RS) may also be used to trigger patient verification.

## Configuration

Configure one or more [PDQ Service](https://github.com/dcm4che/dcm4chee-arc-light/wiki/PDQ-Service)

### Using Archive UI

1. Go to `Menu->Configuration`, then on `Devices` page, `Edit` the `dcm4chee-arc` device. Go to `Extensions` and 
`Edit extension` of `Device Extension`. Again go to its `Extensions` and `Edit extension` of `Archive device`.
2. Add values for fields `Patient Verification PDQ Service ID` (this value shall be same as the PDQ Service ID used while 
configuring the PDQ Service above) and `Patient Verification Polling Interval` and `Save`.

Doing so, will trigger patient verification of patient(s) _**only once**_.

### Use Cases

1. Patient Verification in Regular Periods.
- Add `Patient Verification Period` and `Save`. 

  This ensures that patient(s) will be verified based on the period that is set. For eg. if you set period 
to `1 day (P1D)`, patient verification will take place every day for the patient(s).

2. Patient Verification Period for patient(s) that were not found.
- Add `Patient Verification Period Not Found` and `Save`. 

  This ensures that Patient Demographic query/update will be retried for Patients which were not found by the configured 
PDQ Service on last attempt.

3. Patient Verification Retry
- Add `Patient Verification Retry Interval` and `Patient Verification Maximum Number of Retries` and `Save`.

  This ensures that failed attempts to verify Patient Demographics query/update against the PDQ Service configured by 
Patient Verification PDQ Service ID will be retried until the maximal number of retries specified by Patient Verification 
Max Retries is reached.

4. Patient Verification Maximum Staleness
- Add `Patient Verification Maximum Staleness` and `Save`.

  This indicates to renew the verification of Patient Demographics on receive of objects for a patient, if previous 
verification is longer ago as the specified Interval.

5. Adjust Issuer of Patient ID
- Set `Patient Verification Adjust Issuer of Patient ID` to true and `Save`.
- Add `00100021` (Issuer of Patient ID) as one of the `Patient Attributes` in [PDQ Service](https://github.com/dcm4che/dcm4chee-arc-light/wiki/PDQ-Service)

This indicates if the Issuer Of Patient ID shall be adjusted to the value returned by the PDQ Service. 

### Additional Optional Configurations

`Patient Verification Fetch Size` by default is set to `100`, it can be changed/added based on one's requirements.

### Using LDAP

One may either
- create a LDIF file (e.g.):

        version: 1        
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmPatientVerificationPDQServiceID
        dcmPatientVerificationPDQServiceID: Test PDQ
        -
        
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmPatientVerificationPollingInterval
        dcmPatientVerificationPollingInterval: PT2M
        -
        
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmPatientVerificationPeriod
        dcmPatientVerificationPeriod: P1D
        -
        
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmPatientVerificationFetchSize
        dcmPatientVerificationFetchSize: 200
        -

        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmPatientVerificationPeriodOnNotFound
        dcmPatientVerificationPeriodOnNotFound: P1W
        -

        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmPatientVerificationRetryInterval
        dcmPatientVerificationRetryInterval: PT1H
        -
        
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmPatientVerificationMaxRetries
        dcmPatientVerificationMaxRetries: 10
        -        

        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmPatientVerificationMaxStaleness
        dcmPatientVerificationMaxStaleness: PT2H
        -
        
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmPatientVerificationAdjustIssuerOfPatientID
        dcmPatientVerificationAdjustIssuerOfPatientID: TRUE
        -
		
   and import it to the LDAP Server by using the _ldapmodify_ command line utility.

- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) 
to add attributes on Device level (e.g.: `dicomDeviceName=dcm4chee-arc`) in the Archive Configuration. 

One may refer to [Archive Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveDevice.html#id1) 
to understand the description of attributes.

Go to the Control tab on Configuration page in archive UI and reload the configuration.

## Testing

Once the feature is enabled and after the configured interval is lapsed, one can see in the Wildfly logs as below : 

````
2018-10-31 14:18:22,095 INFO  [org.dcm4chee.arc.pdq.scheduler.PatientVerificationScheduler] 
(EE-ManagedScheduledExecutorService-default-Thread-2) Verified Patient[pk=1910, id=P-00000002] against 
PDQService{id=Test PDQ, uri=pdq-dicom:TEST}
````

If the patient in your archive was not found at the external archive, then no verification is done as seen in logs below : 

````
2018-10-31 13:58:56,125 INFO  [org.dcm4chee.arc.pdq.scheduler.PatientVerificationScheduler] 
(EE-ManagedScheduledExecutorService-default-Thread-13) Patient[pk=1902, id=MEE4-54798^^^MEE4&1.3.6.1.4.1.12559.11.1.4.1.2&ISO] 
not found at PDQService{id=testPDQ, uri=pdq-dicom:TEST} - no verification
````