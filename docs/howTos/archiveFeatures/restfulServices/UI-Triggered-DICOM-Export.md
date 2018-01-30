## Overview

Archive UI and RESTful services provides user with two ways to export objects to a destination : 
- To export single study/series/object : Use Synchronised Export or Queued Export. 
- To export multiple studies at a time : By default Queued Export is used.

Alternatively, [Rule based export](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Forwarding-of-received-instances) 
is explained as well, if one chooses to export objects based on rules instead of using Archive UI.

### Synchronised Export : 
- In this type of export, one needs less LDAP configuration, but the export can not be monitored from the 
`Monitoring` page of Archive UI. 
- A simple use case where this type of export can be used is, when one wants to export objects to multiple destinations, 
one need not configure an `Exporter` for each of the destinations. Only the destination where objects are to be exported, 
needs to be configured as a Remote AE.
- The archive creates an Exporter at runtime using this Remote AE, in order to be able to send C-STORE requests to this AE.
Once the object(s) are stored to the destination, the exporter which was created at runtime is deleted. Subsequently, 
number of objects that were successfully exported to the destination is sent back to the UI in the response.

![ui-triggered-synchronised-export.puml](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/ui-triggered-synchronised-export.puml)

### Queued Export : 
- In this type of export one needs more LDAP configuration, but it enables user to Monitor the export from `Monitoring` 
page of Archive UI, which allows the user to view/reschedule/cancel/delete the export tasks. 
- This type of export also provides option to the user to just send out `IAN notification` or `Storage Commitment` requests 
without having the need to actually export the objects.
- The destination where objects are to be exported, needs to be configured as a `Remote AE`. In addition to this, an 
`Exporter` needs to be configured for each of the `Remote AE(s)` acting as a destination. 
- The archive queries the LDAP for respective `Exporter` based on the `Exporter ID` passed in the URL, in order to be able 
to send C-STORE requests to the `Remote AE` configured in the `URI` field or `dcmURI` attribute of the configured Exporter

![ui-triggered-queued-export.puml](http://uml.mvnsearch.org/github/wiki/dcm4che/dcm4chee-arc-light/uml/ui-triggered-queued-export.puml)


## Configuration    

- Configure one or more [Remote Application Entity](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Remote-Application-Entities)
acting as destination(s).

- If `Queued Export` is to be used, configure one or more [DICOM Exporter](https://github.com/dcm4che/dcm4chee-arc-light/wiki/DICOM-Exporter)

## Testing

### Required dcm4che Tools

- [storescp](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescp/README.md)
  simulating the external object destination (e.g. central archive) STORESCP, to which received objects are exported.

### Verification

1. Start STORESCP tool. 
          
          storescp -b STORESCP:11115
          
2. Using the Archive UI, Query Studies, then for :
- Single Export of study/series/object : Click on 3 vertical dots against a study/series/object and click on the diagonally 
upward outward arrow (if you hover the cursor the tooltip text is seen as `Export study/Export Series/Export Instance`). 
On the subsequent popup, one has option to select between `Synchronised DICOM Exporter` or `Queued Exporter`.
- Multiple Export of Studies : From `More Functions` dropdown, select `Export Multiple Studies`. On the subsequent popup, 
select the configured DICOM Exporter and click `Export`. 

3. See the logs in STORESCP tool window, indicating objects being received. 

## Queued Export Triggered Additional Features : 

With Queued Export one can also send out : 
- Instance Availability Notification : Without exporting study/series/objects, send an Instance Availability Notification 
to one or more system(s). Refer [Export Triggered IAN](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Export-Triggered#ui-based-export-triggered-ian)

- Storage Commitment request : Without exporting study/series/objects, send Storage Commitment request to system.
Refer [Export Triggered Storage Commitment](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Storage-Commitment)


## Monitoring Export Tasks for Queued Export

Go to the `Menu->Monitoring` page and click on `Export` tab. 
- Here you can select the filters and query for the Export tasks. You can also just get the `Count` of Export tasks or also
`Download CSV` the results as per your set filters.
- You also have the option to `reschedule/cancel/delete` a single Export Task (icons available against each task, hover for info) 
or use bulk operations on Export tasks i.e `Reschedule all matching tasks/Cancel all matching tasks/Delete all matching tasks`.
- For doing bulk reschedule, one of the following status `COMPLETED/WARNING/FAILED/CANCELED` must always be selected in 
order to be able to see the option `Reschedule all matching tasks` in the `All actions` dropdown.
- For doing bulk cancel, one of the following status `SCHEDULED/IN PROCESS` must always be selected in order to be able
to see the option `Cancel all matching tasks` in the `All actions` dropdown.
- For doing bulk delete, one can select `Delete all matching tasks` in the `All actions` dropdown.

