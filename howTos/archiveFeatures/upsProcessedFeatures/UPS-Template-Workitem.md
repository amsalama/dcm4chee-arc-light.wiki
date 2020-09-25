## Overview

A [Unified Procedure Step (UPS)](http://dicom.nema.org/medical/dicom/current/output/html/part03.html#sect_7.11.1) 
template workitem can be used as a template in further creation of new UPS workitems or processing of existing UPS 
workitems. 

New UPS records can be created using a UPS template workitem's attributes for : 
- Study Instance UIDs (and optionally HL7 CX format Patient IDs) contained in a CSV file.
- Matching studies.

for studies available in local as well as in external remote archives.

## Setup of UPS Template Workitem

### Create new UPS Template Workitem

As [Create new UPS Template Workitem](https://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/openapi.json#/UPS-RS/CreateWorkitem) 
service using query filter `template=true` is [yet to be implemented in UI](https://github.com/dcm4che/dcm4chee-arc-light/issues/2768), 
use [curl](https://curl.haxx.se/) to create new UPS Template Workitem.
  
  Create a JSON file with following [DICOM conforming UPS attributes](http://dicom.nema.org/medical/dicom/current/output/html/part04.html#sect_CC.2.5.1.3)
  
  ````
  {"00100020": {"vr":"LO","Value":[""]}, "00100021": {"vr":"LO","Value":[""]}, "00100010": {"vr":"PN","Value":[{"Alphabetic":""}]}, "00100030": {"vr":"DA","Value":[""]}, "00100040": {"vr":"CS","Value":[""]}, "00741202": {"vr":"LO","Value":["upsTemplateCreateTest"]}, "00741204": {"vr":"LO","Value":["upsTemplateCreateTest"]}, "00081195": {"vr":"UI","Value":[""]}, "00741200": {"vr":"CS","Value":["MEDIUM"]}, "00404041": {"vr":"CS","Value":["READY"]}, "00741210": {"vr":"SQ","Value":[]}, "00404025": {"vr":"SQ","Value":[]}, "00404026": {"vr":"SQ","Value":[]}, "00404027": {"vr":"SQ","Value":[]}, "00404018": {"vr":"SQ","Value":[]}, "00400400": {"vr":"LT","Value":[""]}, "00404021": {"vr":"SQ","Value":[]}, "00101002": {"vr":"SQ","Value":[]}, "00380010": {"vr":"LO","Value":[""]}, "00380014": {"vr":"SQ","Value":[]}, "00081080": {"vr":"LO","Value":[""]}, "00081084": {"vr":"SQ","Value":[]}, "0040A370": {"vr":"SQ","Value":[]}, "00741000": {"vr":"CS","Value":["SCHEDULED"]}, "00741002": {"vr":"SQ","Value":[]}, "00741216": {"vr":"SQ","Value":[]}}
  ````
  and send it as a request payload in the following service
  ````
  curl -v -H "Content-type:application/dicom+json" -X POST 'http[s]://<archive-host>:<port>/dcm4chee-arc/aets/<AET>/rs/workitems?template=true' --data @testUPSTemplateCreate.json
  ````

### Search UPS Template Workitems

The above created UPS Template Workitem may be used in creation / processing of further new UPS workitems. In order to 
select such a UPS Template Workitem in those services / features [search for UPS Template Workitems](https://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/openapi.json#/UPS-RS/SearchForWorkitems) 
using query filter `template=true`. Use [curl](https://curl.haxx.se/) to select required UPS Template Workitem
  
  ````
  curl http[s]://<archive-host>:<port>/dcm4chee-arc/aets/<AET>/rs/workitems?template=true
  ````
as this is [yet to be implemented in UI](https://github.com/dcm4che/dcm4chee-arc-light/issues/2783)