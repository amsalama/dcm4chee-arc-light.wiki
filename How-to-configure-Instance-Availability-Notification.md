## Configuration

As per IHE, Instance Availability Notification is sent for all the stored instances of a study which are referenced in MPPS. For configuring IAN to be sent, below attribute may be added on Device level or Application Entity level
````
dcmIanDestination: IANSCP
````

## Use Cases

**MPPS Supported**

![ian-mpps-supported.puml](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/ian-mpps-supported.puml)

````
1. All Instances of a study referenced in MPPS, are not yet received by the archive
2. Only some out of all stored instances of a study are referenced in MPPS
````
then the following attributes may be set on Device level or Application Entity level
````
dcmIanTimeout : Timeout in ISO-8601 duration format PnDTnHnMn.nS for waiting on receive of instances referenced in MPPS; if absent then checks for completeness forever.
dcmIanOnTimeout : Boolean value which specifies if the IAN is sent or not, if the timeout for waiting on receive of instances referenced is exceeded; if absent then just stop check for completeness on timeout.
````

**MPPS Not Supported by Modality**

![ian-mpps-notSupported.puml](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/ian-mpps-notSupported.puml)

````
dcmIanDelay : Delay in ISO-8601 duration format PnDTnHnMn.nS after which an IAN for a received study is sent to configured IAN destinations. If absent, IANs are triggered by received MPPS.
````

Note : Current archive ldap configuration already has the IANSCU queue object under dcm4chee-arc device and also dicomDevice 'ianscp' is configured to act as a destination of MPPS requests.

## Testing

1. Store a study on archive

          storescu -c DCM4CHEE@localhost:11112 /pathToStudy


2. Start IANSCP 

          ianscp -b IANSCP:11117


3. Send MPPS request (do this step if MPPS is supported by modality)

          mppsscu -c DCM4CHEE@localhost:11112 /pathToStudy
