## Overview

One may trigger storage commitment of objects once they have been exported to the destination.
This implies that archive here acts as a SCU whereas the destination where the objects have been exported is the SCP.

## Configuration

Configure one or more [Remote Application Entity](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Remote-Application-Entities)
acting as destination(s). Ensure that this destination is able to receive and respond to Storage Commitment requests.
Also add one [DICOM Exporter](https://github.com/dcm4che/dcm4chee-arc-light/wiki/DICOM-Exporter) for each destination.
Ensure that the Exporter has value configured for `Storage Commitment SCP AE Title`.

- [[Export Rule Triggered Storage Commitment]]
- [[UI Export Triggered Storage Commitment]]
- [[UI Triggered Storage Commitment Without Export]]

## Testing

For testing purpose, 
- Configure `DCMQRSCP` as a [Remote Application Entity](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Remote-Application-Entities), 
as `dcmqrscp` tool can be used to simulate the Storage Commitment SCP.
- Additionally, you need to modify the `Exporter` you created above.
    
    - Using Archive UI : Go to `Menu->Configuration`, then on `Devices` page click on `Edit` of the `dcm4chee-arc` device. 
Go to `Extensions` and `Edit extension` of `Device Extension`. Again go to its `Extensions` and `Edit extension` of `Archive Device`. 
Go to its `Child Objects` and select the `Exporter` you created above. Modify the `URI` field to have value as `dicom:DCMQRSCP`.
Add value in the field `Storage Commitment SCP AE Title` as `DCMQRSCP` and click `Save`. 

    - Using LDAP : You may either create a LDIF file (e.g.):
    
            version: 1
            dn: dcmExporterID=STORESCP,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
            changetype: modify
            replace: dcmURI
            dcmURI: dicom:DCMQRSCP
            
            dn: dcmExporterID=STORESCP,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
            changetype: modify
            add: dcmStgCmtSCP
            dcmStgCmtSCP: DCMQRSCP
        	
        and import it to the LDAP Server by using the _ldapmodify_ command line utility.
    
        OR use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) 
to add attributes on Exporter Descriptor level (e.g.: `dcmExporterID=STORESCP`) in the Archive Configuration.

### Required dcm4che tools

- [storescu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescu/README.md)
  (needed only for rule based export), simulating the external object source (e.g. modality) STORESCU, from which objects 
  are being received.
- [dcmqrscp](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-dcmqrscp/README.md)
  simulating the storage commitment SCP

### Verification

1. Add (as shown below) to one's `dcm4che-tools/etc/dcmqrscp/ae.properties` 

             DCM4CHEE=localhost:11112

2. Start the dcmqrscp tool as shown below 

             dcmqrscp -b DCMQRSCP:11113 --dicomdir /tmp/DICOMDIR

## Monitoring Storage Commitment SCU Tasks

Go to the `Menu->Monitoring` page and click on `Queues` tab. 
- Here you need to select `Storage Commitment SCU Tasks` from `Queue` dropdown and may select one or more filters and 
query for the Storage Commitment SCU tasks. You can also just get the `Count` of Storage Commitment SCU tasks.
- You also have the option to `reschedule/cancel/delete` a single Storage Commitment SCU Task (icons available against 
each task, hover for info) or use bulk operations on Storage Commitment SCU tasks i.e `Reschedule all matching tasks/Cancel 
all matching tasks/Delete all matching tasks`.
- For doing bulk reschedule, one of the following status `COMPLETED/WARNING/FAILED/CANCELED` must always be selected in 
order to be able to see the option `Reschedule all matching tasks` in the `All actions` dropdown.
- For doing bulk cancel, one of the following status `SCHEDULED/IN PROCESS` must always be selected in order to be able
to see the option `Cancel all matching tasks` in the `All actions` dropdown.
- For doing bulk delete, one can select `Delete all matching tasks` in the `All actions` dropdown.