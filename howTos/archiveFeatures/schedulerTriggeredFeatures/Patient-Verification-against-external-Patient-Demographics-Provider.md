## Overview

This feature allows scheduler triggered or user triggered patient(s) verification against external Patient Demographics 
Provider(s). It also provides an option to verify the patient(s) once or keep verifying it periodically.

The [user triggered services](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/openapi.json#/PDQ-RS) may also be used to trigger patient verification.

## Configuration

Configure one or more [[PDQ Service]]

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
- Add `00100021` (Issuer of Patient ID) as one of the `Patient Attributes` in [[PDQ Service]]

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

### DICOM PDQ Service

Verify patient verification in Wildfly logs, after the configured `Patient Verification Polling Interval` is lapsed 

````
2018-10-31 14:18:22,090 INFO  [org.dcm4chee.arc.pdq.scheduler.PatientVerificationScheduler] (EE-ManagedScheduledExecutorService-default-Thread-10) start PatientVerificationScheduler.execute()
2018-10-31 14:18:22,095 INFO  [org.dcm4chee.arc.pdq.scheduler.PatientVerificationScheduler] 
(EE-ManagedScheduledExecutorService-default-Thread-2) Verified Patient[pk=1910, id=P-00000002] against 
PDQService{id=Test PDQ, uri=pdq-dicom:TEST}
2018-10-31 14:18:22,295 INFO  [org.dcm4chee.arc.pdq.scheduler.PatientVerificationScheduler] (EE-ManagedScheduledExecutorService-default-Thread-10) finished PatientVerificationScheduler.execute()
````

Patient verification is not done if the patient in local archive is not present at the external archive 

````
2018-10-31 13:58:56,125 INFO  [org.dcm4chee.arc.pdq.scheduler.PatientVerificationScheduler] 
(EE-ManagedScheduledExecutorService-default-Thread-13) Patient[pk=1902, id=MEE4-54798^^^MEE4&1.3.6.1.4.1.12559.11.1.4.1.2&ISO] 
not found at PDQService{id=testPDQ, uri=pdq-dicom:TEST} - no verification
````

### HL7 PDQ Service

Start [hl7rcv tool](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-hl7rcv/README.md) with `-x` 
option (specifying stylesheet) to generate response by applying specified stylesheet.

````
hl7rcv -x ~/dcm4che/etc/hl7rcv/rsp_k22.xsl -b 2576 --ignore
````

Verify patient verification in Wildfly logs, after the configured `Patient Verification Polling Interval` is lapsed

````
2021-07-05 10:43:47,804 INFO  [org.dcm4chee.arc.pdq.scheduler.PatientVerificationScheduler] (EE-ManagedScheduledExecutorService-default-Thread-10) start PatientVerificationScheduler.execute()
2021-07-05 10:43:47,870 INFO  [org.dcm4che3.hl7.MLLPConnection] (EE-ManagedScheduledExecutorService-default-Thread-10) Socket[addr=localhost/127.0.0.1,port=2576,localport=38415] << MSH|^~\&|HL7SND|DCM4CHEE|HL7RCV|DCM4CHEE|20210705104347.865||QBP^Q22^QBP_Q21|2126109594|P|2.5||||||8859/1|||
2021-07-05 10:43:48,003 INFO  [org.dcm4che3.hl7.MLLPConnection] (EE-ManagedScheduledExecutorService-default-Thread-10) Socket[addr=localhost/127.0.0.1,port=2576,localport=38415] >> MSH|^~\&|HL7RCV|DCM4CHEE|HL7SND|DCM4CHEE|20210705104347.952||RSP^K22^RSP_K21|222004739|P|2.5||||||8859/1
2021-07-05 10:43:48,166 INFO  [org.dcm4chee.arc.pdq.scheduler.PatientVerificationScheduler] (EE-ManagedScheduledExecutorService-default-Thread-10) Verified Patient[pk=182903, id=PDQ-4711e^^^DCM4CHE-TEST&1.2.40.0.13.1.1.999&ISO] against PDQService{id=testhl7pdq, uri=pdq-hl7:HL7SND/DCM4CHEE:HL7RCV/DCM4CHEE}
2021-07-05 10:43:48,166 INFO  [org.dcm4chee.arc.pdq.scheduler.PatientVerificationScheduler] (EE-ManagedScheduledExecutorService-default-Thread-10) finished PatientVerificationScheduler.execute()
````

Verify receive of QBP^Q22 query message in hl7rcv tool window and the corresponding response sent back to the archive

````
10:36:51,035 INFO  - Start TCP Listener on 0.0.0.0/0.0.0.0:2576
10:43:47,867 INFO  - Accept connection Socket[addr=/127.0.0.1,port=38415,localport=2576]
10:43:47,881 INFO  - Socket[addr=/127.0.0.1,port=38415,localport=2576] >> MSH|^~\&|HL7SND|DCM4CHEE|HL7RCV|DCM4CHEE|20210705104347.865||QBP^Q22^QBP_Q21|2126109594|P|2.5||||||8859/1|||
10:43:47,884 DEBUG - Socket[addr=/127.0.0.1,port=38415,localport=2576] >> MSH|^~\&|HL7SND|DCM4CHEE|HL7RCV|DCM4CHEE|20210705104347.865||QBP^Q22^QBP_Q21|2126109594|P|2.5||||||8859/1|||
QPD|IHE PDQ Query|QRY2126109594|@PID.3.1^PDQ-4711e~@PID.3.4.1^DCM4CHE-TEST~@PID.3.4.2^1.2.40.0.13.1.1.999~@PID.3.4.3^ISO|
RCP|I||||||

10:43:48,001 INFO  - Socket[addr=/127.0.0.1,port=38415,localport=2576] << MSH|^~\&|HL7RCV|DCM4CHEE|HL7SND|DCM4CHEE|20210705104347.952||RSP^K22^RSP_K21|222004739|P|2.5||||||8859/1
10:43:48,001 DEBUG - Socket[addr=/127.0.0.1,port=38415,localport=2576] << MSH|^~\&|HL7RCV|DCM4CHEE|HL7SND|DCM4CHEE|20210705104347.952||RSP^K22^RSP_K21|222004739|P|2.5||||||8859/1
MSA|AA|2126109594|
QAK|QRY2126109594|OK
QPD|IHE PDQ Query|QRY2126109594|@PID.3.1^PDQ-4711e~@PID.3.4.1^DCM4CHE-TEST~@PID.3.4.2^1.2.40.0.13.1.1.999~@PID.3.4.3^ISO|
PID|||PDQ-4711^^^DCM4CHE-TEST&1.2.40.0.13.1.1.999&ISO||DOE^JOHN||19471111|M|||STREET^^CITY^^4711|||||||ACC-4711^^^DCM4CHE-TEST&1.2.40.0.13.1.1.999&ISO

10:43:48,006 INFO  - Close connection Socket[addr=/127.0.0.1,port=38415,localport=2576]
````