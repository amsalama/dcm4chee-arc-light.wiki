## Basic Configuration

### Using Archive UI

- Go to `Configuration` page, `Devices` tab and edit `dcm4chee-arc` device. `Edit extension` of `Device Extension`, next `Edit extension` of 
`Archive Device`. Create a new `Child Object` for `Storage Descriptor` with values as shown below.

### Using LDAP

One may 
- create a LDIF file (e.g.):

        
        version: 1
        dn: dcmStorageID=nearline,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        dcmInstanceAvailability: NEARLINE
        dcmProperty: pathFormat={now,date,yyyy/MM/dd}/{0020000D,hash}/{0020000E,hash}/{00080018,hash}
        dcmProperty: checkMountFile=NO_MOUNT
        objectClass: dcmStorage
        dcmStorageID: nearline
        dcmURI: ${jboss.server.data.url}/nearline/

   and import it to the LDAP Server by using the _ldapmodify_ command line utility.
   
One may refer to [Storage Descriptor](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/storage.html#id1), 
to understand the description of attributes.

Go to the Control tab on Configuration page in archive UI and reload the configuration.

## Additional Configuration

To be able to `export` or `store` objects to nearline storage (manually using UI or triggered by export rule), one needs 
to do the following additional configuration.

### Wildfly

- Create `Export 5` JMS Queue using JBoss CLI:


        [standalone@localhost:9990 /] jms-queue add --queue-address=Export5 --entries=java:/jms/queue/Export5


### Using Archive UI

- Go to `Configuration` page, `Devices` tab and edit `dcm4chee-arc` device. `Edit extension` of `Device Extension`, next `Edit extension` of 
`Archive Device`. Create a new `Child Object` each for `Queue`, `Exporter Descriptor` with values as shown below. 
- If one wants rule triggered Export, then also configure `Export Rule` as shown below.

### Using LDAP

One may 
- create a LDIF file (e.g.):

        
        version: 1
        dn: dcmExporterID=CopyToNearlineStorage,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        dcmExporterID: CopyToNearlineStorage
        dicomDescription: Copy to NEARLINE Storage
        dcmQueueName: Export5
        objectClass: dcmExporter
        dicomAETitle: DCM4CHEE
        dcmURI: storage:nearline
        
        dn: dcmStorageID=nearline,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        dcmInstanceAvailability: NEARLINE
        dcmProperty: pathFormat={now,date,yyyy/MM/dd}/{0020000D,hash}/{0020000E,hash}/{00080018,hash}
        dcmProperty: checkMountFile=NO_MOUNT
        objectClass: dcmStorage
        dcmStorageID: nearline
        dcmURI: ${jboss.server.data.url}/nearline/
        
        dn: cn=Copy to NEARLINE Storage,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        dcmExporterID: CopyToNearlineStorage
        dcmDuration: PT1M
        dcmEntity: Series
        dcmProperty: SendingApplicationEntityTitle=NEARLINE
        objectClass: dcmExportRule
        cn: Copy to NEARLINE Storage
        
        dn: dcmQueueName=Export5,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        dicomDescription: Nearline Storage Export Tasks
        dcmQueueName: Export5
        dcmMaxRetries: 10
        dcmRetryDelayMultiplier: 200
        dcmRetryDelay: PT30S
        objectClass: dcmQueue
        dcmMaxRetryDelay: PT10M
        dcmPurgeQueueMessageCompletedDelay: P1D
        dcmJndiName: jms/queue/Export5

   and import it to the LDAP Server by using the _ldapmodify_ command line utility.
   
One may refer to [Export Rule](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exportRule.html#id1), 
[Exporter Descriptor](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exporter.html#id1) and 
[Queue](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/queue.html#id1) 
to understand the description of attributes.

Refer [ISO-8601 Duration format](https://en.wikipedia.org/wiki/ISO_8601#Durations) for more know-how on Durations.
Go to the Control tab on Configuration page in archive UI and reload the configuration.