
### [Swagger UI](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/openapi.json)

## Service Classes
- [QIDO_RS](#qido_rs)
- [WADO_RS](#wado_rs)
- [WADO_URI](#wado_uri)
- [STOW_RS](#stow_rs)
- [UPS_RS](#ups_rs)
- [MOVE](#move_rs)
- [MOVE_MATCHING](#move_matching_rs)
- [REJECT](#reject)
- [PAM](#pam)
- [DCM4CHEE_ARC_AET](#dcm4chee_arc_aet)
- [DCM4CHEE_ARC_AET_DIFF](#dcm4chee_arc_aet_diff)
- [DCM4CHEE_ARC](#dcm4chee_arc)

#### QIDO_RS
Method | Service Path | URL | Service Name
-- | -- | -- | --
GET | /dcm4chee-arc/aets/{aet}/rs | /patients | Search for Patients
GET | /dcm4chee-arc/aets/{aet}/rs | /studies | Search for Studies
GET | /dcm4chee-arc/aets/{aet}/rs | /series | Search for Series
GET | /dcm4chee-arc/aets/{aet}/rs | /studies/{study}/series | Search for Series of Study
GET | /dcm4chee-arc/aets/{aet}/rs | /instances | Search for Instances
GET | /dcm4chee-arc/aets/{aet}/rs | /studies/{study}/instances | Search for Instances of Study
GET | /dcm4chee-arc/aets/{aet}/rs | /studies/{study}/series/{series}/instances | Search for Instances of Series
GET | /dcm4chee-arc/aets/{aet}/rs | /patients/count | Count Patients
GET | /dcm4chee-arc/aets/{aet}/rs | /studies/count | Count Studies
GET | /dcm4chee-arc/aets/{aet}/rs | /series/count | Count Series
GET | /dcm4chee-arc/aets/{aet}/rs | /studies/{study}/series/count | Count Series of Study
GET | /dcm4chee-arc/aets/{aet}/rs | /instances/count | Count Instances
GET | /dcm4chee-arc/aets/{aet}/rs | /studies/{study}/instances/count | Count Instances of Study
GET | /dcm4chee-arc/aets/{aet}/rs | /studies/{study}/series/{series}/instances/count | Count Instances of Series of Study
GET | /dcm4chee-arc/​aets​/{aet}​/dimse​/{findscp}​aets| /patients | Search for Patients external
GET | /dcm4chee-arc/aets/{aet}/dimse​/{findscp}​aets | /studies | Search for Studies external
GET | /dcm4chee-arc/aets/{aet}/dimse​/{findscp}​aets | /studies/{study}/series | Search for Series of Study external
GET | /dcm4chee-arc/aets/{aet}/dimse​/{findscp}​aets | /studies/{study}/series/{series}/instances | Search for Instances of Series of Study external
GET | /dcm4chee-arc/aets/{aet}/dimse​/{findscp/dcm4chee-arc}​aets | /patients/count | Count Patients external
GET | /dcm4chee-arc/aets/{aet}/dimse​/{findscp}​aets | /studies/count | Count Studies external
GET | /dcm4chee-arc/aets/{aet}/dimse​/{findscp}​aets | /studies/{study}/series/count | Count Series of Study external
GET | /dcm4chee-arc/aets/{aet}/dimse​/{findscp}​aets | /studies/{study}/series/{series}/instances/count | Count Instances of Series external

#### WADO_RS
Method | Service Path | URL | Service Name
-- | -- | -- | --

#### WADO_URI
Method | Service Path | URL | Service Name
-- | -- | -- | --

#### STOW_RS
Method | Service Path | URL | Service Name
-- | -- | -- | --

#### UPS_RS
Method | Service Path | URL | Service Name
-- | -- | -- | --

#### MOVE
Method | Service Path | URL | Service Name
-- | -- | -- | --
​POST | /dcm4chee-arc/aets​/{aet}​/dimse​/{movescp} | /studies/{study}/export/dicom:{destination} | Retrieve Study from external C-MOVE SCP
​POST | /dcm4chee-arc/aets​/{aet}​/dimse​/{movescp} | /studies/{study}/series/{series}/export/dicom:{destination} | Retrieve Series from external C-MOVE SCP
​POST | /dcm4chee-arc/aets​/{aet}​/dimse​/{movescp} | /studies/{study}/series/{series}/instances/{instance}/export/dicom:{destination} | Retrieve Instance from external C-MOVE SCP
POST | /dcm4chee-arc/aets​/{aet}​/dimse​/{movescp} | /studies/{study}/mark4retrieve/dicom:{destination} | Mark Study for retrieve from external C-MOVE SCP
​POST | /dcm4chee-arc/aets​/{aet}​/dimse​/{movescp} | /studies/{study}/series/{series}/mark4retrieve/dicom:{destination} | Mark Series for retrieve from external C-MOVE SCP
​POST | /dcm4chee-arc/aets​/{aet}​/dimse​/{movescp} | /studies/{study}/series/{series}/instances/{instance}/mark4retrieve/dicom:{destination} | Mark Instance for retrieve from external C-MOVE SCP
​POST | /dcm4chee-arc/aets​/{aet}​/dimse​/{movescp} | /studies/csv:{field}/export/dicom:{destination} | Retrieve Studies specified in CSV from external C-MOVE SCP
​POST | /dcm4chee-arc/aets​/{aet}​/dimse​/{movescp} | /studies/csv:{field}/mark4retrieve/dicom:{destination} | Mark Studies specified in CSV from external C-MOVE SCP

#### MOVE_MATCHING
Method | Service Path | URL | Service Name
-- | -- | -- | --
POST | /dcm4chee-arc/aets​/{aet}​/dimse​/{movescp} | /studies/export/dicom:{destination} | Query and Retrieve matching Studies from external C-MOVE SCP
​POST | /dcm4chee-arc/aets​/{aet}​/dimse​/{movescp} | /studies/{study}/series/export/dicom:{destination} | Query and Retrieve matching Series from external C-MOVE SCP
​POST | /dcm4chee-arc/aets​/{aet}​/dimse​/{movescp} | /studies/{study}/series/{series}/instances/export/dicom:{destination} | Query and Retrieve matching Instances from external C-MOVE SCP
POST | /dcm4chee-arc/aets​/{aet}​/dimse​/{movescp} | /studies/mark4retrieve/dicom:{destination} | Query and Mark matching Studies for retrieve from external C-MOVE SCP
​POST | /dcm4chee-arc/aets​/{aet}​/dimse​/{movescp} | /studies/{study}/series/mark4retrieve/dicom:{destination} | Query and Mark matching Series for retrieve from external C-MOVE SCP
​POST | /dcm4chee-arc/aets​/{aet}​/dimse​/{movescp} | /studies/{study}/series/{series}/instances/mark4retrieve/dicom:{destination} | Query and Mark matching Instances for retrieve from external C-MOVE SCP
POST | /dcm4chee-arc/aets​/{aet}​/dimse​/{movescp}/query:{findscp} | /studies/export/dicom:{destination} | Query from C-FIND SCP and Retrieve matching Studies from external C-MOVE SCP
​POST | /dcm4chee-arc/aets​/{aet}​/dimse​/{movescp}/query:{findscp} | /studies/{study}/series/export/dicom:{destination} | Query from C-FIND SCP and Retrieve matching Series from external C-MOVE SCP
​POST | /dcm4chee-arc/aets​/{aet}​/dimse​/{movescp}/query:{findscp} | /studies/{study}/series/{series}/instances/export/dicom:{destination} | Query from C-FIND SCP and Retrieve matching Instances from external C-MOVE SCP
POST | /dcm4chee-arc/aets​/{aet}​/dimse​/{movescp}/query:{findscp} | /studies/mark4retrieve/dicom:{destination} | Query from C-FIND SCP and Mark matching Studies for retrieve from external C-MOVE SCP
​POST | /dcm4chee-arc/aets​/{aet}​/dimse​/{movescp}/query:{findscp} | /studies/{study}/series/mark4retrieve/dicom:{destination} | Query from C-FIND SCP and Mark matching Series for retrieve from external C-MOVE SCP
​POST | /dcm4chee-arc/aets​/{aet}​/dimse​/{movescp}/query:{findscp} | /studies/{study}/series/{series}/instances/mark4retrieve/dicom:{destination} | Query from C-FIND SCP and Mark matching Instances for retrieve from external C-MOVE SCP

#### REJECT
Method | Service Path | URL | Service Name
-- | -- | -- | --

#### PAM
Method | Service Path | URL | Service Name
-- | -- | -- | --
POST | /dcm4chee-arc/hl7apps/{hl7app}​/hl7/{exthl7app} | /patients | Create Patient external
PUT | /dcm4chee-arc/hl7apps/{hl7app}​/hl7/{exthl7app} | /patients/{patientID} | Update, Merge or Change Patient ID external

#### DCM4CHEE_ARC_AET
Method | Service Path | URL | Service Name
-- | -- | -- | --
POST | /dcm4chee-arc/aets​/{aet}​/rs | /patients | Create Patient
PUT | /dcm4chee-arc/aets​/{aet}​/rs | /patients/{patientID} | Update, Merge or Change Patient ID
POST | /dcm4chee-arc/aets​/{aet}​/rs | /studies/{study}/export/{exporterID} | Export Study
​POST | /dcm4chee-arc/aets​/{aet}​/rs | /studies/{study}/series/{series}/export/{exporterID} | Export Series
​POST | /dcm4chee-arc/aets​/{aet}​/rs | /studies/{study}/series/{series}/instances/{instance}/export/{exporterID} | Export Instance
​​​POST | /dcm4chee-arc/aets​/{aet}​/rs | /studies/csv:{field}/export/{exporterID} | Export Studies specified in CSV
​POST | /dcm4chee-arc/aets​/{aet}​/rs | /studies/export/{exporterID} | Export matching Studies
​POST | /dcm4chee-arc/aets​/{aet}​/rs | /series/export/{exporterID} | Export matching Series
​POST | /dcm4chee-arc/aets​/{aet}​/rs | /studies/{study}/series/export/{exporterID} | Export matching Series of Study
​POST | /dcm4chee-arc/aets​/{aet}​/rs | /instances/export/{exporterID} | Export matching Instances
POST | /dcm4chee-arc/aets​/{aet}​/rs | /studies/{study}/instances/export/{exporterID} | Export matching Instances of Study
POST | /dcm4chee-arc/aets​/{aet}​/rs | /studies/{study}/series/{series}/instances/export/{exporterID} | Export matching Instances of Series

#### DCM4CHEE_ARC_AET_DIFF
Method | Service Path | URL | Service Name
-- | -- | -- | --

#### DCM4CHEE_ARC
Method | Service Path | URL | Service Name
-- | -- | -- | --

