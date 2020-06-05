## Overview

This is an alternative to [[Forwarding of received instances]] which makes use of an [[Export Rule]] and a 
[[DICOM Exporter]]. To export received DICOM instances using [Unified Procedure Step Service Class](http://dicom.nema.org/medical/dicom/current/output/html/part04.html#chapter_CC) 

## Configuration
 
Configure a [[UPS on Store]] and note the following : 
- To be able to export objects to more than one destination, you would need to have a UPS on Store rule for each destination, 
by associating the `Destination AE` in each of the respective UPS on Store rules. 
- To create a different UPS for each received Study or Series or Instance, set `UPS Instance UID based on name` as 
`{StudyInstanceUID}` or `{SeriesInstanceUID}` or `{SOPInstanceUID}` respectively. 
  Note : If for eg. a UPS shall be created for each received study, hence `UPS Instance UID based on name` value is set 
  to `{StudyInstanceUID}`; but on receive of a separate series / object of an already received study for which UPS 
  creation and processing is already `COMPLETED`, a new UPS is created and its UID is derived from SOP Instance UID of 
  the previous `COMPLETED` UPS of that study (Applicable only if `Include Input Information` is set to `APPEND_OR_CREATE`). 
  If the previous `COMPLETED` UPS of that study gets deleted by scheduler or RESTful service, then UID for the new UPS is 
  again derived from the Study Instance UID.
- By default, instances are retrieved from the database on object level. If `Scope of Accumulation` is set to `Study` or 
`Series`, these will be retrieved per study or series respectively.
- To export the objects to the destination after a certain delay set `Scheduled Procedure Step Start DateTime Delay`. If 
no value is set, the objects are exported immediately once the UPS polling interval is reached.
- The references to each of the stored objects are stored in the `Input Information Sequence` in the created UPS. To always 
have a UPS record whenever objects are stored to archive, set value for this field as `APPEND_OR_CREATE`. This implies 
that either an existing UPS record is updated (if status of previous UPS record is `SCHEDULED`) or created (if status of 
previous UPS record is `COMPLETED`)   

Configure a [[UPS Processing Rule]] and note the following :
- If processing of a UPS fails, the `Procedure Step State` is set to `CANCELED`. To reschedule such records again, set 
`Maximum Number of Rescheduling`. By default, this field is set to `0` which implies that there is no rescheduling.  