## Overview

This is an alternative to [[Forwarding of received instances]] which makes use of an [[UPS on Store]] and 
[[UPS Processing Rule]] instead of an [[Export Rule]] and a [[DICOM Exporter]]. This feature makes use of 
[Unified Procedure Step Service Class](http://dicom.nema.org/medical/dicom/current/output/html/part04.html#chapter_CC) to 
process export of DICOM instances as a workitem. 

## Configuration
 
Configure a [[UPS on Store]] and note the following : 
- If there are more than one UPS on Store rules configured for different purposes like for eg. [[Export received DICOM instances]] 
or [[Calculate Study Size]], set the value of `UPS Instance UID based on name` with a meaningful prefix, 
for eg. `QueryAttrs-{StudyInstanceUID}`. 

Configure a [[UPS Processing Rule]] and note the following :
- Set `UPS Processor URI` as `queryAttrs:dummyPath`.

## Verification

- Store studies to archive using [storescu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescu/README.md) tool.
- Verify in `Navigation` page -> `UWL` tab for created UPS records. Verify the UIDs of SOP Instances in the `Input 
Information Sequence` of the created UPS records.
- Once the delay and polling intervals are reached, verify the `Procedure Step State` of the UPS record (changed from 
`SCHEDULED` to `COMPLETED`)
- Additionally, verify the outcome mentioning calculation of query attributes of study with Study Instance UID was successful 
or not in the `Performed Procedure Step Description` in `Unified Procedure Step Performed Procedure Sequence`. 