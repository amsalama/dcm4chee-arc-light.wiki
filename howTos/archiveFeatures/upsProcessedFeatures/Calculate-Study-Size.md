## Overview

Calculate size of received studies and each of their series eagerly using an [[UPS on Store]] and an 
[[UPS Processing Rule]] instead of an [[Export Rule]] and a [Exporter Descriptor](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/exporter.html). 
This feature makes use of [Unified Procedure Step Service Class](http://dicom.nema.org/medical/dicom/current/output/html/part04.html#chapter_CC), 
to do an eager calculation of size of studies and each of their series, as a workitem. 

## Configuration
 
Configure a [[UPS on Store]] and note the following : 
- If there are more than one UPS on Store rules configured for different purposes like for eg. [[Export received DICOM instances]] 
or [[Calculate Query Attributes]], set the value of `UPS Instance UID based on name` with a meaningful prefix, 
for eg. `StudySize-{StudyInstanceUID}`. 

Configure a [[UPS Processing Rule]] and note the following :
- Set `UPS Processor URI` as `studySize:dummyPath`. 

## Verification

- Store studies to archive using [storescu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescu/README.md) tool.
- Verify in `Navigation` page -> `UWL` tab for created UPS records. Verify the UIDs of SOP Instances in the `Input 
Information Sequence` of the created UPS records.
- Once the delay and polling intervals are reached, verify the `Procedure Step State` of the UPS record (changed from 
`SCHEDULED` to `COMPLETED`)
- Additionally, verify that calculated study size for the study is mentioned together with the Study Instance UID in the 
`Performed Procedure Step Description` in `Unified Procedure Step Performed Procedure Sequence`.