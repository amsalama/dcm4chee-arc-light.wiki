###Overview

This new feature when configured would query an external RESTful service for storage permission before objects are stored on archive. Objects would be stored only if regular expression configured matches with the response received back from the Store Permission Provider.

![authorize-storage.puml](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/authorize-storage.puml)

###Configuration

Below attributes may be added on device or application entity level : 

````
dcmStorePermissionServiceURL: This is the URL of Store Permission Service which will be invoked on receive of the first object of a study. 
````
eg. http://host.name/storage-permission/study/{0020000D}?patientId={00100020}&patientIdIssuer={00100021}&studyDescription={00081030}

Note : {dicomTag} will be replaced by the value of the attribute in the object


````
dcmStorePermissionServiceResponsePattern : Regular Expression applied to responses received from Store Permission Service to determine agreement for storage.
````
eg. `"validation"\s*:\s*"true"`

If above attribute absent, every successful response will be treated as agreement for storage.

````
dcmStorePermissionServiceExpirationDatePattern : Regular Expression applied to responses from Store Permission Service to extract the initial Study Expiration Date. 
````
e.g. `"expirationdate"\s*:\s*"([0-9]{8})"`

If above attribute is absent, locally configured Study Retention Policy Rules will be applied.

````
dcmStorePermissionServiceErrorCodePattern : Regular Expression applied to (deny) responses from Store Permission Service to extract Error Code. 
````
e.g. `"errorcode"\s*:\s*"(\p{XDigit}{4})"`

If above attribute is absent, the Error Code will be 0x0124 (Not Authorized).

````
dcmStorePermissionServiceErrorCommentPattern : Regular Expression applied to (deny) responses from Store Permission Service to extract Error Comment. 
````
e.g. `"errorcomment"\s*:\s*"(.*)"`

If above attribute is absent, the Error Comment will be "Storage denied".  


Following two attributes need to be added on device level : 
````
dcmStorePermissionCacheStaleTimeout : This indicates the maximal staleness of cached responses from Storage Permission Service. It should be configured in ISO-8601 duration format PnDTnHnMn.nS for eg. PT5M indicating 5 minutes
````

If above attribute is absent, cached responses are only removed on reaching the maximal cache size.

````
dcmStorePermissionCacheSize : This is the maximum number of cached responses from Storage Permission Service.
````

If above attribute is absent then archive uses 10 as default cache size.

