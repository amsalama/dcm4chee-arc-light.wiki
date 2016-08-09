## Configuration for Deletion

To configure deletion of least recently accessed studies, you have to add new attribute _**dcmDeleterThreshold**_ in the Storage Descriptor object of Device in your LDAP configuration using the New Attribute function (or Ctrl+Shift++) of [Apache Directory Studio](https://directory.apache.org/studio/)

````
dn: dcmStorageID=dcm4chee_store,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=example,dc=com
changetype: modify
add: dcmDeleterThreshold
dcmDeleterThreshold: 500MB
````
Below is log snippet for the same 
````
2016-01-26 15:04:49,021 INFO  [org.dcm4chee.arc.delete.impl.PurgeStorageScheduler] (EE-ManagedScheduledExecutorService-default-Thread-2) Successfully delete Study[pk=7919, uid=2.16.124.113543.6004.101.103.20021117.192613.1, id=2K-ANATM] on file:///srv/retrievecache from database
2016-01-26 15:04:49,034 INFO  [org.dcm4chee.arc.delete.impl.PurgeStorageScheduler] (EE-ManagedScheduledExecutorService-default-Thread-2) Successfully delete Location[pk=1271475, systemID=dcm4chee_store, path=2016/01/26/B4E078D8/EBDDF01B/F54E1477, tsuid=1.2.840.10008.1.2.4.80, size=4150696, status=TO_DELETE] from file:///srv/retrievecache
2016-01-26 15:04:49,040 INFO  [org.dcm4chee.arc.delete.impl.PurgeStorageScheduler] (EE-ManagedScheduledExecutorService-default-Thread-2) Successfully delete Location[pk=1271418, systemID=dcm4chee_store, path=2016/01/26/B4E078D8/EBDDF01C/B5322463, tsuid=1.2.840.10008.1.2.4.80, size=3371384, status=TO_DELETE] from file:///srv/retrievecache
2016-01-26 15:04:49,045 INFO  [org.dcm4chee.arc.delete.impl.PurgeStorageScheduler] (EE-ManagedScheduledExecutorService-default-Thread-2) Successfully delete Location[pk=1271398, systemID=dcm4chee_store, path=2016/01/26/B4E078D8/EBDDF01D/98A7DAE6, tsuid=1.2.840.10008.1.2.4.80, size=3406152, status=TO_DELETE] from file:///srv/retrievecache
2016-01-26 15:04:49,050 INFO  [org.dcm4chee.arc.delete.impl.PurgeStorageScheduler] (EE-ManagedScheduledExecutorService-default-Thread-2) Successfully delete Location[pk=1271478, systemID=dcm4chee_store, path=2016/01/26/B4E078D8/EBDDF01D/07A6CE9D, tsuid=1.2.840.10008.1.2.4.80, size=2734182, status=TO_DELETE] from file:///srv/retrievecache
````

You can also define more than one value for the attribute _**dcmDeleterThreshold**_ using New Value function (or Ctrl++) wherein you may specify a schedule alongwith priority. In the below example, the new value added to dcmDeleterThreshold has 
   - priority = 1
   - size = 100MB 
   - schedule = timings between 10a.m. to 11a.m. any day of the week 
````
dn: dcmStorageID=dcm4chee_store,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=example,dc=com
changetype: modify
add: dcmDeleterThreshold
dcmDeleterThreshold: 1[hour=10-11 dayOfWeek=*]100MB
````

On Device level, the default value of attribute _**dcmPurgeStoragePollingInterval**_ is PT5M (=5 minutes). It means that the deleter thread checks every 5 minutes if the threshold has reached and accordingly frees space.
The value of this attribute may be modified as required for your application. 

On Device level, one may also add attribute _**dcmPurgeStorageFetchSize**_ which specifies the maximal number of objects to delete in one task. The value should be an integer. If the property is absent, then default is 100.

On Device level, another attribute _**dcmDeleteStudyBatchSize**_ may be added. Its default value is 10. It means that when the deleter threshold is reached, the deleter thread queries the database for 10 studies at a time against the storageID and deletes them. The value of this attribute can be modified as required for your application.

## Configuration for updation of Access time in Study table

To configure access control based on Archive AEs, you have to add new attribute on device level  _**dcmMaxAccessTimeStaleness**_ in your LDAP configuration using the New Attribute function (or Ctrl+Shift++) of [Apache Directory Studio](https://directory.apache.org/studio/)

````
dn: dicomDeviceName=dcm4chee,cn=Devices,cn=DICOM Configuration,dc=example,dc=com
changetype: modify
add: dcmMaxAccessTimeStaleness
dcmMaxAccessTimeStaleness: PT5H
````
By setting this property system checks the difference between the current accessed time and this value (in above example set to 5 hours). If the difference is larger than the last study access time only then the access time in study table is updated. The benefit of setting this property is that, for eg. if a study has 10000 instances then the access time in study table is updated only once instead of 10000 times, which also saves the expensive db operations.
The value of this property can be set as required by your application.
