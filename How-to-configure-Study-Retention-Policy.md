One can retain studies/series for specified periods and expire them automatically once the retention period is over.

![study-retention-policy.puml](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/study-retention-policy.puml)

##Configuration

On device level one needs to add below new attributes for the __*specific scheduler which polls for expired Studies and Series and rejects them for for Data Retention Expiry*__ to work 

            dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
            changetype: modify
            add: dcmRejectExpiredStudiesPollingInterval
            dcmRejectExpiredStudiesPollingInterval: P1D

Similarly add below attributes as well on device level :

dcmRejectExpiredStudiesPollingStartTime in LocalTime format as hh:mm:ss

            add: dcmRejectExpiredStudiesPollingStartTime
            dcmRejectExpiredStudiesPollingStartTime: 00:00:00

dcmRejectExpiredStudiesFetchSize and dcmRejectExpiredSeriesFetchSize (add series fetch size attribute only if one needs to expire series individually as explained below)

            add: dcmRejectExpiredStudiesFetchSize
            dcmRejectExpiredStudiesFetchSize: 10

            add: dcmRejectExpiredSeriesFetchSize
            dcmRejectExpiredSeriesFetchSize: 10

Next, one has to create new entry on device level and select ObjectClass as __*dcmStudyRetentionPolicy*__. In further steps one needs to configure a __*cn*__ (common name) and __*dcmRetentionPeriod*__ in the Period format __PnYnMnD__ or __PnW__.

            dn: commonName=SHORT_TERM,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
            changetype: add
            objectClass: dcmStudyRetentionPolicy
            objectClass: top
            dcmRetentionPeriod: P2W
            cn: SHORT_TERM

Optionally in this new feature, one can mention if a series needs to be expired individually or not by setting the __*dcmExpireSeriesIndividually*__ attribute in __*dcmStudyRetentionPolicy*__ as shown below

            dn: cn=SHORT_TERM,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
            changetype: modify
            add: dcmExpireSeriesIndividually
            dcmExpireSeriesIndividually: TRUE

By setting this attribute to TRUE, on receive of first instance of the series, expiration date is set on series level along with study level. 

Another optional attribute is the __*dcmRulePriority*__ in __*dcmStudyRetentionPolicy*__ in which one can set priorities based on the study retention policy and prioritize the expiration of studies/series

            add: dcmRulePriority
            dcmRulePriority: 1

One can add multiple __*dcmProperty*__ attributes in __*dcmStudyRetentionPolicy*__ to specify the conditions. If these are not added then the study retention policy would get applied to store of all instances in archive.

            add: dcmProperty
            dcmProperty: SendingApplicationEntityTitle=STORESCU

            add: dcmProperty
            dcmProperty: SliceThickness=0.75


###Configuration for Disallowing Manual Rejection of Instances with type Data Retention Policy Expired and having Expiration Date in future.

You may set __**dcmAllowRejectionForDataRetentionPolicyExpired**__ attribute on Device or Application Entity level to one of the 3 values :- NEVER, ALWAYS or STUDY_RETENTION_POLICY.

````
dn: dicomAETitle=DCM4CHEE_USER,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
changetype: modify
add: dcmAllowRejectionForDataRetentionPolicyExpired
dcmAllowRejectionForDataRetentionPolicyExpired: NEVER
````

If this attribute is absent, then the default value is STUDY_RETENTION_POLICY, which implies that rejection of instances received with type Data Retention Policy Expired will not be allowed if they have an expiration date in future.

