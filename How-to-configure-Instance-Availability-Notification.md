## Configuration

As per IHE, Instance Availability Notification is sent for all the stored instances of a study which are referenced in MPPS. For configuring IAN to be sent, below attribute may be added on Device level or Application Entity level
````
dcmIanDestination: IANSCP
````

For use cases when one needs to send IAN, for below 2 cases
````
1. All Instances of a study referenced in MPPS, are not yet received by the archive
2. Only some out of all stored instances of a study are referenced in MPPS
````
then the following attributes may be set on Device level or Application Entity level
````
dcmIanDelay : Delay in ISO-8601 duration format PnDTnHnMn.nS after which an IAN for a received study is sent to configured IAN destinations. If absent, IANs are triggered by received MPPS.
dcmIanTimeout : Timeout in ISO-8601 duration format PnDTnHnMn.nS for waiting on receive of instances referenced in MPPS; if absent then checks for completeness forever.
dcmIanOnTimeout : Boolean value which specifies if the IAN is sent or not, if the timeout for waiting on receive of instances referenced is exceeded; if absent then just stop check for completeness on timeout.
````

Note : Current archive ldap configuration already has the IANSCU queue object under dcm4chee-arc device and also dicomDevice 'ianscp' is configured to act as a destination of MPPS requests.

## Testing

1. Store a study on archive

          storescu -c DCM4CHEE@localhost:11112 /pathToStudy


2. Start IANSCP to act as a MPPS destination

          mppsscp -b IANSCP:11117


3. Send MPPS request

          mppsscu -c IANSCP@localhost:11117 /pathToStudy
