You may modify the default configuration for retries of failed attempts to return Storage Commitment Results by changing values of attributes of the Queue Entry `dcmQueueName=StgCmtSCP` 
- by creating a LDIF file (e.g.):

        dn: dcmQueueName=StgCmtSCP,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=example,dc=com
        changetype: modify
        # Specifies initial interval between retries in ISO-8601 Duration format PnDTnHnMn.nS
        replace: dcmRetryDelay
        dcmRetryDelay: PT30S
        -
        # Specifies multiplier of interval between retries from retry to retry in procent
        replace: dcmRetryDelayMultiplier
        dcmRetryDelayMultiplier: 200
        -
        # Specifies maximal interval between retries in ISO-8601 Duration format PnDTnHnMn.nS
        replace: dcmMaxRetryDelay
        dcmMaxRetryDelay: PT10M
        -
        # Specifies maximal number of retries
        replace: dcmMaxRetries
        dcmMaxRetries: 10
        -

    and import it to the LDAP Server by using the _ldapmodify_ command line utility

- or use the _Edit Entry..._ function of [Apache Directory Studio](https://directory.apache.org/studio/).

[ISO-8601 Duration format](https://en.wikipedia.org/wiki/ISO_8601#Durations)