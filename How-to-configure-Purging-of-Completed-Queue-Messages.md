## Configuration

On Device level below 2 attributes can be added

````
dcmPurgeQueueMessagePollingInterval : Polling Interval for purging queue messages in ISO-8601 duration format PnDTnHnMn.nS. If absent, there is no deletion.
dcmPurgeQueueMessageFetchSize : Integer value which indicates the number of completed queue messages to be purged. If absent default value set in archive is 100
````

On Queue object level of Device, the below attribute can be set
````
dcmPurgeQueueMessageCompletedDelay : Delay in ISO-8601 duration format PnDTnHnMn.nS after which completed queue messages are purged. If absent, there is no deletion for that particular queue
````

Note : The 'dcmPurgeQueueMessageCompletedDelay' attribute may be set for one or more queues as per user requirement.