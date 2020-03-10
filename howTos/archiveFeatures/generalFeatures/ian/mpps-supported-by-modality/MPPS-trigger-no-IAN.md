

## Configuration

- Using Archive UI - Can be configured either on :  
    - Archive Device level (Send IAN for instances received by **any** Application Entity of the Archive) : 
    
        Go upto archive device extension level `Configuration page -> Devices tab -> dcm4chee-arc -> Device Extension 
    -> Archive Device Extension`. Configure `IAN Timeout` and set `IAN On Timeout` to `False` and `Save`.

    - Archive Application Extension level (Send IAN for instances received by **this** Application Entity of the Archive) : 
    
        Go upto archive AE extension level `Configuration page -> Devices tab -> dcm4chee-arc -> Child Objects Network AEs
    -> Network AE Extension -> Archive Network AE Extension`. Configure `IAN Timeout` and set `IAN On Timeout` to `False` 
    and `Save`.    

OR
- Using LDAP - One may either create a LDIF file to add attributes either on : 
    - Archive Device level (e.g.):

            version: 1
            dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
            changetype: modify
            add: dcmIanTimeout
            dcmIanTimeout: PT5M
        
            dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
            changetype: modify
            add: dcmIanOnTimeout
            dcmIanOnTimeout: FALSE        

    OR
    
    - Archive AE level (e.g.):

            version: 1        
            dn: dicomAETitle=DCM4CHEE,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
            changetype: modify
            add: dcmIanTimeout
            dcmIanTimeout: PT5M
        
            dn: dicomAETitle=DCM4CHEE,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
            changetype: modify
            add: dcmIanOnTimeout
            dcmIanOnTimeout: FALSE
            		
    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

   OR use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) 
to add attributes on Device Level (e.g.: `dicomDeviceName=dcm4chee-arc`) or on Application Entity Level (e.g: `dicomAETitle=DCM4CHEE`) 
of the Archive Configuration. 

One may refer to [Archive Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveDevice.html#id1) 
or [Archive Network AE](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveNetworkAE.html#id1)
to understand the description of attributes.

Refer [ISO-8601 Duration format](https://en.wikipedia.org/wiki/ISO_8601#Durations) for more know-how on Durations.

Go to the Control tab on Configuration page in archive UI and reload the configuration.

## Testing

### Required dcm4che Tools

- [storescu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescu/README.md)
  simulating the external object source (e.g. modality) STORESCU, from which objects are being received.
- [mppsscu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-mppsscu/README.md)
  simulating Service Class User (SCU) for the Modality Performed Procedure Step (MPPS) SOP Class and for the Verification SOP Class.

### Verification

1. Start IANSCP 

          ianscp -b IANSCP:11117

2. Send MPPS request for a study

          mppsscu -c DCM4CHEE@localhost:11112 /pathToStudy

3. Wait for IAN Timeout to expire

````
12:16:05,605 INFO  [org.dcm4chee.arc.ian.scu.IANScheduler] (EE-ManagedScheduledExecutorService-default-Thread-6) start 
IANScheduler.execute()
12:16:05,620 INFO  [org.dcm4chee.arc.ian.scu.IANScheduler] (EE-ManagedScheduledExecutorService-default-Thread-6) Check 
availability of MPPS[pk=43, uid=2.25.146054553936111902780201436649105519904, studyInstanceUID=1.2.840.113674.1335.106.200, 
status=COMPLETED]
12:16:05,630 INFO  [org.dcm4chee.arc.ian.scu.IANScheduler] (EE-ManagedScheduledExecutorService-default-Thread-6) finished 
IANScheduler.execute()
..........
..........
12:17:05,631 INFO  [org.dcm4chee.arc.ian.scu.IANScheduler] (EE-ManagedScheduledExecutorService-default-Thread-12) start 
IANScheduler.execute()
12:17:05,742 INFO  [org.dcm4chee.arc.ian.scu.IANScheduler] (EE-ManagedScheduledExecutorService-default-Thread-12) Check 
availability of MPPS[pk=43, uid=2.25.146054553936111902780201436649105519904, studyInstanceUID=1.2.840.113674.1335.106.200, 
status=COMPLETED]
12:17:05,750 WARN  [org.dcm4chee.arc.ian.scu.IANScheduler] (EE-ManagedScheduledExecutorService-default-Thread-12) Timeout 
for IanTask[pk=13, deviceName=dcm4chee-arc, mppsInstanceUID=2.25.146054553936111902780201436649105519904, 
scheduledTime=2020-03-10 12:16:55.765] exceeded - no IAN
12:17:05,788 INFO  [org.dcm4chee.arc.ian.scu.IANScheduler] (EE-ManagedScheduledExecutorService-default-Thread-12) finished 
IANScheduler.execute()
````

4. Store all objects of that study on archive

          storescu -c DCM4CHEE@localhost:11112 /pathToStudy
