## Configuration

One may either
- create a LDIF file (e.g.):

        version: 1
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmPurgeQueueMessagePollingInterval
        dcmPurgeQueueMessagePollingInterval: PT1H
        -
        
        dn: dcmQueueName=Export1,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmPurgeQueueMessageCompletedDelay
        dcmPurgeQueueMessageCompletedDelay: P1D
        -
		
    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) to add attributes on Device Level (e.g.: `dicomDeviceName=dcm4chee-arc`) and on Queue Descriptor level (e.g.: `dcmQueueName=Export1`) in the Archive Configuration. 

One may refer to [Archive Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveDevice.html#id1) and [Queue Descriptor](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/queue.html#id1) to understand the description of attributes.

Refer [ISO-8601 Duration format](https://en.wikipedia.org/wiki/ISO_8601#Durations) for more know-how on Durations.

Go to the Control tab on Configuration page in archive UI and reload the configuration.

Note : The _**dcmPurgeQueueMessageCompletedDelay**_ attribute may be set for one or more queues as per user requirement.