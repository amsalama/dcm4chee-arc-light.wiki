1. Configure the Archive:

   - [Add AE Titles](https://github.com/dcm4che/dcm4chee-arc-light/wiki/AE-Title%28s%29-of-the-Archive)
     for external IHE actors simulated by dcm4che-tools:

     AE Title | Connection | IHE Actor
     -- | -- | --
     MODALITY | dicom-tools:10104 | Acquisition Modality
     OF_MPPS | dicom-tools:11104 | Department System Scheduler/Order Filler (MPPS SCP)
     OF_IAN | dicom-tools:12104 | Department System Scheduler/Order Filler (IAN SCP)
     WORKSTATION | dicom-tools:13104 | Image Display (STORE SCP)

   - Configure [forward of received MPPS messages](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Forwarding-of-MPPS-N%E2%80%92CREATE-and-N%E2%80%92SET-messages) to OF_MPPS.
   - Configure [Instance Available Notification](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Instance-Availability-Notification) to OF_IAN.

2. Start dicom-tools listening for

   - forwarded MPPS messages:
     ```
     $ mppsscp -b OF_MPPS:11104
     08:16:45,826 INFO  - Start TCP Listener on 0.0.0.0/0.0.0.0:11104
     ```
   - sent IAN messages:
     ```
     $ ianscp -b OF_IAN:12104
     08:16:45,826 INFO  - Start TCP Listener on 0.0.0.0/0.0.0.0:12104
     ```
   - retrieved DICOM objects:
     ```
     $ storescp -b WORKSTATION:13104
     08:16:45,826 INFO  - Start TCP Listener on 0.0.0.0/0.0.0.0:13104
     ```

3. Test [IHE Transaction RAD-4 Procedure Scheduled](http://ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#%5B%7B%22num%22%3A202%2C%22gen%22%3A0%7D%2C%7B%22name%22%3A%22XYZ%22%7D%2C88%2C703%2C0%5D)

   - Send sample HL7 ORM^O01 to the HL7 Receiver of the Archive
     ```
     $ hl7snd -c dcm4chee:2575 ~/dcm4che/etc/testdata/hl7/ORM^O01.hl7 
     08:34:42,941 INFO  - Initiate connection from 0.0.0.0/0.0.0.0:0 to dcm4chee:2575
     08:34:42,945 INFO  - Established connection Socket[addr=dcm4chee/192.168.2.134,port=2575,localport=49929]
     08:34:42,948 INFO  - Socket[addr=dcm4chee/192.168.2.134,port=2575,localport=49929] << MSH|^~\&|MESA_OF|XYZ_RADIOLOGY|MESA_IM|XYZ_IMAGE_MANAGER|||ORM^O01|103106|P|2.3.1|||||| ||
     08:34:42,948 DEBUG - Socket[addr=dcm4chee/192.168.2.134,port=2575,localport=49929] << MSH|^~\&|MESA_OF|XYZ_RADIOLOGY|MESA_IM|XYZ_IMAGE_MANAGER|||ORM^O01|103106|P|2.3.1|||||| ||
     PID|||583295^^^ADT1||DOE^J1|||M||WH||||||||20983295|||||||||||||||||||||
     PV1||E||||||5101^NELL^FREDERICK^P^^DR|||||||||||V103-1^^^ADT1|||||||||||||||||||||||||200007010800|||||||V|
     ORC|NW|A103Z^MESA_ORDPLC|B103Z^MESA_ORDFIL||SC||1^once^^^^S||200007010900|^ROSEWOOD^RANDOLPH||7101^ESTRADA^JAIME^P^^DR||(314)555-1212|200007010900||922229-10^IHE-RAD^IHE-CODE-231||
     OBR|1|A103Z^MESA_ORDPLC|B103Z^MESA_ORDFIL|P1^Procedure 1^ERL_MESA^X1_A1^SP Action Item X1_A1^DSS_MESA|||||||||xxx||Radiology^^^^R|7101^ESTRADA^JAIME^P^^DR||MOF5026|RP1026|SPS2032||||MR|||1^once^^^^S|||WALK|||||||||||A|||P1^Procedure 1^ERL_MESA
     ZDS|1.113654.3.13.1026^100^Application^DICOM
     
     08:34:43,015 INFO  - Socket[addr=dcm4chee/192.168.2.134,port=2575,localport=49929] >> MSH|^~\&|MESA_IM|XYZ_IMAGE_MANAGER|MESA_OF|XYZ_RADIOLOGY|20170717083443.015||ACK^O01^ACK|624649099|P|2.3.1|||||| ||
     08:34:43,015 DEBUG - Socket[addr=dcm4chee/192.168.2.134,port=2575,localport=49929] >> MSH|^~\&|MESA_IM|XYZ_IMAGE_MANAGER|MESA_OF|XYZ_RADIOLOGY|20170717083443.015||ACK^O01^ACK|624649099|P|2.3.1|||||| ||
     MSA|AA|103106|
     
     08:34:43,015 INFO  - Close connection Socket[addr=dcm4chee/192.168.2.134,port=2575,localport=49929]
     ```
     
   - Verify in the Archive UI that a Modality Worklist Entry was created:
     [[/images/created-mwlitem.png|created-mwlitem.png]]

4. Test [IHE Transaction RAD-5 Query Modality Worklist](http://ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#%5B%7B%22num%22%3A242%2C%22gen%22%3A0%7D%2C%7B%22name%22%3A%22XYZ%22%7D%2C88%2C703%2C0%5D)

   - Invoke MWL Query Service of the Archive:
     ```
     $ findscu -M MWL -b MODALITY -c DCM4CHEE@dcm4chee:11112 -- ~/dcm4che/etc/findscu/mwl.xml
     09:07:31,343 INFO  - Initiate connection from 0.0.0.0/0.0.0.0:0 to dcm4chee:11112
     09:07:31,347 INFO  - Established connection Socket[addr=dcm4chee/192.168.2.134,port=11112,localport=37103]
     09:07:31,353 DEBUG - /192.168.2.134:37103->dcm4chee/192.168.2.134:11112(1): enter state: Sta4 - Awaiting transport connection opening to complete
     09:07:31,353 INFO  - MODALITY->DCM4CHEE(1) << A-ASSOCIATE-RQ
     09:07:31,359 DEBUG - A-ASSOCIATE-RQ[
       calledAET: DCM4CHEE
       callingAET: MODALITY
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         as: 1.2.840.10008.5.1.4.31 - Modality Worklist Information Model - FIND
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
         ts: 1.2.840.10008.1.2.1 - Explicit VR Little Endian
         ts: 1.2.840.10008.1.2.2 - Explicit VR Big Endian (Retired)
       ]
     ]
     09:07:31,359 DEBUG - MODALITY->DCM4CHEE(1): enter state: Sta5 - Awaiting A-ASSOCIATE-AC or A-ASSOCIATE-RJ PDU
     09:07:31,361 INFO  - MODALITY->DCM4CHEE(1) >> A-ASSOCIATE-AC
     09:07:31,361 DEBUG - A-ASSOCIATE-AC[
       calledAET: DCM4CHEE
       callingAET: MODALITY
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         result: 0 - acceptance
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
     ]
     09:07:31,361 DEBUG - MODALITY->DCM4CHEE(1): enter state: Sta6 - Association established and ready for data transfer
     09:07:31,393 INFO  - MODALITY->DCM4CHEE(1) << 1:C-FIND-RQ[pcid=1, prior=0
       cuid=1.2.840.10008.5.1.4.31 - Modality Worklist Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:07:31,412 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.31] AffectedSOPClassUID
     (0000,0100) US [32] CommandField
     (0000,0110) US [1] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     
     09:07:31,412 DEBUG - Dataset:
     (0008,0050) SH [] AccessionNumber
     (0008,0051) SQ [0 Items] IssuerOfAccessionNumberSequence
     (0008,0090) PN [] ReferringPhysicianName
     (0010,0010) PN [] PatientName
     (0010,0020) LO [] PatientID
     (0010,0021) LO [] IssuerOfPatientID
     (0010,0030) DA [] PatientBirthDate
     (0010,0040) CS [] PatientSex
     (0010,1002) SQ [0 Items] OtherPatientIDsSequence
     (0010,2000) LO [] MedicalAlerts
     (0010,21C0) US [] PregnancyStatus
     (0010,2201) LO [] PatientSpeciesDescription
     (0010,2202) SQ [0 Items] PatientSpeciesCodeSequence
     (0010,2203) CS [] PatientSexNeutered
     (0010,2292) LO [] PatientBreedDescription
     (0010,2293) SQ [0 Items] PatientBreedCodeSequence
     (0010,2297) PN [] ResponsiblePerson
     (0010,2298) CS [] ResponsiblePersonRole
     (0020,000D) UI [] StudyInstanceUID
     (0032,1032) PN [] RequestingPhysician
     (0032,1060) LO [] RequestedProcedureDescription
     (0032,1064) SQ [0 Items] RequestedProcedureCodeSequence
     (0038,0010) LO [] AdmissionID
     (0038,0014) SQ [0 Items] IssuerOfAdmissionIDSequence
     (0040,0026) SQ [0 Items] OrderPlacerIdentifierSequence
     (0040,0027) SQ [0 Items] OrderFillerIdentifierSequence
     (0040,0100) SQ [0 Items] ScheduledProcedureStepSequence
     (0040,1001) SH [] RequestedProcedureID
     (0040,1002) LO [] ReasonForTheRequestedProcedure
     (0040,1003) SH [] RequestedProcedurePriority
     (0040,1004) LO [] PatientTransportArrangements
     (0040,100A) SQ [0 Items] ReasonForRequestedProcedureCodeSequence
     (0040,2016) LO [] PlacerOrderNumberImagingServiceRequest
     (0040,2017) LO [] FillerOrderNumberImagingServiceRequest
     
     09:07:31,477 INFO  - MODALITY->DCM4CHEE(1) >> 1:C-FIND-RSP[pcid=1, status=ff00H
       cuid=1.2.840.10008.5.1.4.31 - Modality Worklist Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:07:31,477 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.31] AffectedSOPClassUID
     (0000,0100) US [32800] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [0] CommandDataSetType
     (0000,0900) US [65280] Status
     
     09:07:31,478 DEBUG - Dataset:
     (0008,0005) CS [ISO_IR 100] SpecificCharacterSet
     (0008,0050) SH [MOF5026] AccessionNumber
     (0008,0090) PN [NELL^FREDERICK^P^DR] ReferringPhysicianName
     (0010,0010) PN [DOE^J1] PatientName
     (0010,0020) LO [583295] PatientID
     (0010,0021) LO [ADT1] IssuerOfPatientID
     (0010,0040) CS [M] PatientSex
     (0010,2000) LO [xxx] MedicalAlerts
     (0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     (0032,1032) PN [ESTRADA^JAIME^P^DR] RequestingPhysician
     (0032,1060) LO [Procedure 1] RequestedProcedureDescription
     (0032,1064) SQ [1 Items] RequestedProcedureCodeSequence
     >Item #1
     >(0008,0100) SH [P1Procedure 1ERL] CodeValue
     >(0008,0102) SH [ERL_MESA] CodingSchemeDesignator
     >(0008,0104) LO [Procedure 1] CodeMeaning
     (0038,0010) LO [V103-1] AdmissionID
     (0038,0014) SQ [1 Items] IssuerOfAdmissionIDSequence
     >Item #1
     >(0040,0031) UT [ADT1] LocalNamespaceEntityID
     (0040,0026) SQ [1 Items] OrderPlacerIdentifierSequence
     >Item #1
     >(0040,0031) UT [MESA_ORDPLC] LocalNamespaceEntityID
     (0040,0027) SQ [1 Items] OrderFillerIdentifierSequence
     >Item #1
     >(0040,0031) UT [MESA_ORDFIL] LocalNamespaceEntityID
     (0040,0100) SQ [1 Items] ScheduledProcedureStepSequence
     >Item #1
     >(0008,0060) CS [MR] Modality
     >(0040,0001) AE [UNKNOWN] ScheduledStationAETitle
     >(0040,0002) DA [20170717] ScheduledProcedureStepStartDate
     >(0040,0003) TM [090706.076] ScheduledProcedureStepStartTime
     >(0040,0007) LO [SP Action Item X1_A1] ScheduledProcedureStepDescription
     >(0040,0008) SQ [1 Items] ScheduledProtocolCodeSequence
     >>Item #1
     >>(0008,0100) SH [X1_A1] CodeValue
     >>(0008,0102) SH [DSS_MESA] CodingSchemeDesignator
     >>(0008,0104) LO [SP Action Item X1_A1] CodeMeaning
     >(0040,0009) SH [SPS2032] ScheduledProcedureStepID
     >(0040,0020) CS [SCHEDULED] ScheduledProcedureStepStatus
     (0040,1001) SH [RP1026] RequestedProcedureID
     (0040,1003) SH [STAT] RequestedProcedurePriority
     (0040,1004) LO [WALK] PatientTransportArrangements
     (0040,2016) LO [A103Z] PlacerOrderNumberImagingServiceRequest
     (0040,2017) LO [B103Z] FillerOrderNumberImagingServiceRequest
     
     09:07:31,479 INFO  - MODALITY->DCM4CHEE(1) >> 1:C-FIND-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.5.1.4.31 - Modality Worklist Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:07:31,479 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.31] AffectedSOPClassUID
     (0000,0100) US [32800] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     
     09:07:31,479 INFO  - MODALITY->DCM4CHEE(1) << A-RELEASE-RQ
     09:07:31,480 DEBUG - MODALITY->DCM4CHEE(1): enter state: Sta7 - Awaiting A-RELEASE-RP PDU
     09:07:31,480 INFO  - MODALITY->DCM4CHEE(1) >> A-RELEASE-RP
     09:07:31,480 INFO  - MODALITY->DCM4CHEE(1): close Socket[addr=dcm4chee/192.168.2.134,port=11112,localport=37103]
     09:07:31,480 DEBUG - MODALITY->DCM4CHEE(1): enter state: Sta1 - Idle
     ```

4. Test [IHE Transaction RAD-6 Modality Procedure Step In Progress](http://ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#%5B%7B%22num%22%3A260%2C%22gen%22%3A0%7D%2C%7B%22name%22%3A%22XYZ%22%7D%2C88%2C703%2C0%5D)
   and [IHE Transaction RAD-7 Modality Procedure Step Completed/Discontinued](http://ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#%5B%7B%22num%22%3A287%2C%22gen%22%3A0%7D%2C%7B%22name%22%3A%22XYZ%22%7D%2C88%2C703%2C0%5D)

   - Send MPPS N-CREATE and N-SET messages created from sample images to the Archive:
     ```
     $ mppsscu -b MODALITY -c DCM4CHEE@dcm4chee:11112 ~/dcm4che/etc/testdata/dicom
     Scanning files
     Scanning files
     ................09:27:30,011 INFO  - Initiate connection from 0.0.0.0/0.0.0.0:0 to dcm4chee:11112
     09:27:30,014 INFO  - Established connection Socket[addr=dcm4chee/192.168.2.134,port=11112,localport=55184]
     09:27:30,021 DEBUG - /192.168.2.134:55184->dcm4chee/192.168.2.134:11112(1): enter state: Sta4 - Awaiting transport connection opening to complete
     09:27:30,021 INFO  - MODALITY->DCM4CHEE(1) << A-ASSOCIATE-RQ
     09:27:30,026 DEBUG - A-ASSOCIATE-RQ[
       calledAET: DCM4CHEE
       callingAET: MODALITY
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         as: 1.2.840.10008.1.1 - Verification SOP Class
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
       PresentationContext[id: 3
         as: 1.2.840.10008.3.1.2.3.3 - Modality Performed Procedure Step SOP Class
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
         ts: 1.2.840.10008.1.2.1 - Explicit VR Little Endian
         ts: 1.2.840.10008.1.2.2 - Explicit VR Big Endian (Retired)
       ]
     ]
     09:27:30,026 DEBUG - MODALITY->DCM4CHEE(1): enter state: Sta5 - Awaiting A-ASSOCIATE-AC or A-ASSOCIATE-RJ PDU
     09:27:30,027 INFO  - MODALITY->DCM4CHEE(1) >> A-ASSOCIATE-AC
     09:27:30,027 DEBUG - A-ASSOCIATE-AC[
       calledAET: DCM4CHEE
       callingAET: MODALITY
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         result: 0 - acceptance
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
       PresentationContext[id: 3
         result: 0 - acceptance
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
     ]
     09:27:30,027 DEBUG - MODALITY->DCM4CHEE(1): enter state: Sta6 - Association established and ready for data transfer
     09:27:30,030 INFO  - MODALITY->DCM4CHEE(1) << 1:N-CREATE-RQ[pcid=3
       cuid=1.2.840.10008.3.1.2.3.3 - Modality Performed Procedure Step SOP Class
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:27:30,046 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.3.1.2.3.3] AffectedSOPClassUID
     (0000,0100) US [320] CommandField
     (0000,0110) US [1] MessageID
     (0000,0800) US [0] CommandDataSetType
     
     09:27:30,047 DEBUG - Dataset:
     (0008,0060) CS [MR] Modality
     (0008,1032) SQ [] ProcedureCodeSequence
     (0008,1120) SQ [] ReferencedPatientSequence
     (0010,0010) PN [DOE^J1] PatientName
     (0010,0020) LO [583295] PatientID
     (0010,0021) LO [] IssuerOfPatientID
     (0010,0030) DA [] PatientBirthDate
     (0010,0040) CS [M] PatientSex
     (0020,0010) SH [RP1026] StudyID
     (0040,0241) AE [MODALITY] PerformedStationAETitle
     (0040,0242) SH [] PerformedStationName
     (0040,0243) SH [] PerformedLocation
     (0040,0244) DA [20170716] PerformedProcedureStepStartDate
     (0040,0245) TM [154736] PerformedProcedureStepStartTime
     (0040,0250) DA [] PerformedProcedureStepEndDate
     (0040,0251) TM [] PerformedProcedureStepEndTime
     (0040,0252) CS [IN PROGRESS] PerformedProcedureStepStatus
     (0040,0253) SH [PPSID1035] PerformedProcedureStepID
     (0040,0254) LO [] PerformedProcedureStepDescription
     (0040,0255) LO [] PerformedProcedureTypeDescription
     (0040,0260) SQ [] PerformedProtocolCodeSequence
     (0040,0270) SQ [1 Items] ScheduledStepAttributesSequence
     >Item #1
     >(0008,0050) SH [MOF5026] AccessionNumber
     >(0008,1110) SQ [1 Items] ReferencedStudySequence
     >>Item #1
     >>(0008,1150) UI [1.2.840.10008.3.1.2.3.1] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.3.13.1026] ReferencedSOPInstanceUID
     >(0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     >(0032,1060) LO [] RequestedProcedureDescription
     >(0040,0007) LO [P1 10] ScheduledProcedureStepDescription
     >(0040,0008) SQ [1 Items] ScheduledProtocolCodeSequence
     >>Item #1
     >>(0008,0100) SH [X1_A1] CodeValue
     >>(0008,0102) SH [DSS_MESA] CodingSchemeDesignator
     >>(0008,0104) LO [SP Action Item X1_A1] CodeMeaning
     >(0040,0009) SH [SPS2032] ScheduledProcedureStepID
     >(0040,1001) SH [RP1026] RequestedProcedureID
     (0040,0281) SQ [] PerformedProcedureStepDiscontinuationReasonCodeSequence
     (0040,0340) SQ [] PerformedSeriesSequence
     
     09:27:30,211 INFO  - MODALITY->DCM4CHEE(1) >> 1:N-CREATE-RSP[pcid=3, status=0H
       cuid=1.2.840.10008.3.1.2.3.3 - Modality Performed Procedure Step SOP Class
       iuid=2.25.139758039258923290778858571462108504735 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:27:30,211 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.3.1.2.3.3] AffectedSOPClassUID
     (0000,0100) US [33088] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [2.25.139758039258923290778858571462108504735] AffectedSOPInsta
     
     09:27:30,212 INFO  - MODALITY->DCM4CHEE(1) << 2:N-SET-RQ[pcid=3
       cuid=1.2.840.10008.3.1.2.3.3 - Modality Performed Procedure Step SOP Class
       iuid=2.25.139758039258923290778858571462108504735 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:27:30,212 DEBUG - Command:
     (0000,0003) UI [1.2.840.10008.3.1.2.3.3] RequestedSOPClassUID
     (0000,0100) US [288] CommandField
     (0000,0110) US [2] MessageID
     (0000,0800) US [0] CommandDataSetType
     (0000,1001) UI [2.25.139758039258923290778858571462108504735] RequestedSOPInst
     
     09:27:30,213 DEBUG - Dataset:
     (0040,0250) DA [20170716] PerformedProcedureStepEndDate
     (0040,0251) TM [154736] PerformedProcedureStepEndTime
     (0040,0252) CS [COMPLETED] PerformedProcedureStepStatus
     (0040,0281) SQ [0 Items] PerformedProcedureStepDiscontinuationReasonCodeSequen
     (0040,0340) SQ [1 Items] PerformedSeriesSequence
     >Item #1
     >(0008,0054) AE [] RetrieveAETitle
     >(0008,103E) LO [] SeriesDescription
     >(0008,1050) PN [] PerformingPhysicianName
     >(0008,1070) PN [] OperatorsName
     >(0008,1140) SQ [16 Items] ReferencedImageSequence
     >>Item #1
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1506] ReferencedSOPInstanceUID
     >>Item #2
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1512] ReferencedSOPInstanceUID
     >>Item #3
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1518] ReferencedSOPInstanceUID
     >>Item #4
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1516] ReferencedSOPInstanceUID
     >>Item #5
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1515] ReferencedSOPInstanceUID
     >>Item #6
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1507] ReferencedSOPInstanceUID
     >>Item #7
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1513] ReferencedSOPInstanceUID
     >>Item #8
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1504] ReferencedSOPInstanceUID
     >>Item #9
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1511] ReferencedSOPInstanceUID
     >>Item #10
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1519] ReferencedSOPInstanceUID
     >>Item #11
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1508] ReferencedSOPInstanceUID
     >>Item #12
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1509] ReferencedSOPInstanceUID
     >>Item #13
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1505] ReferencedSOPInstanceUID
     ...
     
     09:27:30,274 INFO  - MODALITY->DCM4CHEE(1) >> 2:N-SET-RSP[pcid=3, status=0H
       cuid=1.2.840.10008.3.1.2.3.3 - Modality Performed Procedure Step SOP Class
       iuid=2.25.139758039258923290778858571462108504735 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:27:30,275 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.3.1.2.3.3] AffectedSOPClassUID
     (0000,0100) US [33056] CommandField
     (0000,0120) US [2] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [2.25.139758039258923290778858571462108504735] AffectedSOPInsta
     
     09:27:30,275 INFO  - MODALITY->DCM4CHEE(1) << A-RELEASE-RQ
     09:27:30,275 DEBUG - MODALITY->DCM4CHEE(1): enter state: Sta7 - Awaiting A-RELEASE-RP PDU
     09:27:30,276 INFO  - MODALITY->DCM4CHEE(1) >> A-RELEASE-RP
     09:27:30,276 INFO  - MODALITY->DCM4CHEE(1): close Socket[addr=dcm4chee/192.168.2.134,port=11112,localport=55184]
     09:27:30,277 DEBUG - MODALITY->DCM4CHEE(1): enter state: Sta1 - Idle
     ```

   - Verify if the Archive forwarded the MPPS messages to the started _mppsscp_ instance
     ```
     $ mppsscp -b OF_MPPS:11104
     09:18:20,147 INFO  - Start TCP Listener on 0.0.0.0/0.0.0.0:11104
     :
     09:27:30,197 INFO  - Accept connection Socket[addr=/172.20.0.7,port=59084,localport=11104]
     09:27:30,197 DEBUG - /192.168.2.143:11104<-/172.20.0.7:59084(2): enter state: Sta2 - Transport connection open
     09:27:30,197 INFO  - OF_MPPS<-DCM4CHEE(2) >> A-ASSOCIATE-RQ
     09:27:30,197 DEBUG - A-ASSOCIATE-RQ[
       calledAET: OF_MPPS
       callingAET: DCM4CHEE
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         as: 1.2.840.10008.3.1.2.3.3 - Modality Performed Procedure Step SOP Class
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
     ]
     09:27:30,197 DEBUG - OF_MPPS<-DCM4CHEE(2): enter state: Sta3 - Awaiting local A-ASSOCIATE response primitive
     09:27:30,198 INFO  - OF_MPPS<-DCM4CHEE(2) << A-ASSOCIATE-AC
     09:27:30,198 DEBUG - A-ASSOCIATE-AC[
       calledAET: OF_MPPS
       callingAET: DCM4CHEE
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         result: 0 - acceptance
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
     ]
     09:27:30,198 DEBUG - OF_MPPS<-DCM4CHEE(2): enter state: Sta6 - Association established and ready for data transfer
     09:27:30,199 INFO  - OF_MPPS<-DCM4CHEE(2) >> 1:N-CREATE-RQ[pcid=1
       cuid=1.2.840.10008.3.1.2.3.3 - Modality Performed Procedure Step SOP Class
       iuid=2.25.139758039258923290778858571462108504735 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:27:30,199 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.3.1.2.3.3] AffectedSOPClassUID
     (0000,0100) US [320] CommandField
     (0000,0110) US [1] MessageID
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [2.25.139758039258923290778858571462108504735] AffectedSOPInsta
     
     09:27:30,200 DEBUG - Dataset:
     (0008,0060) CS [MR] Modality
     (0008,1032) SQ [] ProcedureCodeSequence
     (0008,1120) SQ [] ReferencedPatientSequence
     (0010,0010) PN [DOE^J1] PatientName
     (0010,0020) LO [583295] PatientID
     (0010,0021) LO [] IssuerOfPatientID
     (0010,0030) DA [] PatientBirthDate
     (0010,0040) CS [M] PatientSex
     (0020,0010) SH [RP1026] StudyID
     (0040,0241) AE [MODALITY] PerformedStationAETitle
     (0040,0242) SH [] PerformedStationName
     (0040,0243) SH [] PerformedLocation
     (0040,0244) DA [20170716] PerformedProcedureStepStartDate
     (0040,0245) TM [154736] PerformedProcedureStepStartTime
     (0040,0250) DA [] PerformedProcedureStepEndDate
     (0040,0251) TM [] PerformedProcedureStepEndTime
     (0040,0252) CS [IN PROGRESS] PerformedProcedureStepStatus
     (0040,0253) SH [PPSID1035] PerformedProcedureStepID
     (0040,0254) LO [] PerformedProcedureStepDescription
     (0040,0255) LO [] PerformedProcedureTypeDescription
     (0040,0260) SQ [] PerformedProtocolCodeSequence
     (0040,0270) SQ [1 Items] ScheduledStepAttributesSequence
     >Item #1
     >(0008,0050) SH [MOF5026] AccessionNumber
     >(0008,1110) SQ [1 Items] ReferencedStudySequence
     >>Item #1
     >>(0008,1150) UI [1.2.840.10008.3.1.2.3.1] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.3.13.1026] ReferencedSOPInstanceUID
     >(0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     >(0032,1060) LO [] RequestedProcedureDescription
     >(0040,0007) LO [P1 10] ScheduledProcedureStepDescription
     >(0040,0008) SQ [1 Items] ScheduledProtocolCodeSequence
     >>Item #1
     >>(0008,0100) SH [X1_A1] CodeValue
     >>(0008,0102) SH [DSS_MESA] CodingSchemeDesignator
     >>(0008,0104) LO [SP Action Item X1_A1] CodeMeaning
     >(0040,0009) SH [SPS2032] ScheduledProcedureStepID
     >(0040,1001) SH [RP1026] RequestedProcedureID
     (0040,0281) SQ [] PerformedProcedureStepDiscontinuationReasonCodeSequence
     (0040,0340) SQ [] PerformedSeriesSequence
     
     09:27:30,202 INFO  - OF_MPPS<-DCM4CHEE(2): M-WRITE ./2.25.139758039258923290778858571462108504735
     09:27:30,203 INFO  - OF_MPPS<-DCM4CHEE(2) << 1:N-CREATE-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.3.1.2.3.3 - Modality Performed Procedure Step SOP Class
       iuid=2.25.139758039258923290778858571462108504735 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:27:30,203 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.3.1.2.3.3] AffectedSOPClassUID
     (0000,0100) US [33088] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [2.25.139758039258923290778858571462108504735] AffectedSOPInsta
     
     09:27:30,205 INFO  - OF_MPPS<-DCM4CHEE(2) >> A-RELEASE-RQ
     09:27:30,205 DEBUG - OF_MPPS<-DCM4CHEE(2): enter state: Sta8 - Awaiting local A-RELEASE response primitive
     09:27:30,205 INFO  - OF_MPPS<-DCM4CHEE(2) << A-RELEASE-RP
     09:27:30,205 DEBUG - OF_MPPS<-DCM4CHEE(2): enter state: Sta13 - Awaiting Transport Connection Close Indication
     09:27:30,255 INFO  - OF_MPPS<-DCM4CHEE(2): close Socket[addr=/172.20.0.7,port=59084,localport=11104]
     09:27:30,256 DEBUG - OF_MPPS<-DCM4CHEE(2): enter state: Sta1 - Idle
     09:27:30,262 INFO  - Accept connection Socket[addr=/172.20.0.7,port=49308,localport=11104]
     09:27:30,262 DEBUG - /192.168.2.143:11104<-/172.20.0.7:49308(3): enter state: Sta2 - Transport connection open
     09:27:30,262 INFO  - OF_MPPS<-DCM4CHEE(3) >> A-ASSOCIATE-RQ
     09:27:30,262 DEBUG - A-ASSOCIATE-RQ[
       calledAET: OF_MPPS
       callingAET: DCM4CHEE
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         as: 1.2.840.10008.3.1.2.3.3 - Modality Performed Procedure Step SOP Class
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
     ]
     09:27:30,263 DEBUG - OF_MPPS<-DCM4CHEE(3): enter state: Sta3 - Awaiting local A-ASSOCIATE response primitive
     09:27:30,263 INFO  - OF_MPPS<-DCM4CHEE(3) << A-ASSOCIATE-AC
     09:27:30,263 DEBUG - A-ASSOCIATE-AC[
       calledAET: OF_MPPS
       callingAET: DCM4CHEE
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         result: 0 - acceptance
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
     ]
     09:27:30,263 DEBUG - OF_MPPS<-DCM4CHEE(3): enter state: Sta6 - Association established and ready for data transfer
     09:27:30,264 INFO  - OF_MPPS<-DCM4CHEE(3) >> 1:N-SET-RQ[pcid=1
       cuid=1.2.840.10008.3.1.2.3.3 - Modality Performed Procedure Step SOP Class
       iuid=2.25.139758039258923290778858571462108504735 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:27:30,264 DEBUG - Command:
     (0000,0003) UI [1.2.840.10008.3.1.2.3.3] RequestedSOPClassUID
     (0000,0100) US [288] CommandField
     (0000,0110) US [1] MessageID
     (0000,0800) US [0] CommandDataSetType
     (0000,1001) UI [2.25.139758039258923290778858571462108504735] RequestedSOPInst
     
     09:27:30,264 DEBUG - Dataset:
     (0040,0250) DA [20170716] PerformedProcedureStepEndDate
     (0040,0251) TM [154736] PerformedProcedureStepEndTime
     (0040,0252) CS [COMPLETED] PerformedProcedureStepStatus
     (0040,0281) SQ [] PerformedProcedureStepDiscontinuationReasonCodeSequence
     (0040,0340) SQ [1 Items] PerformedSeriesSequence
     >Item #1
     >(0008,0054) AE [] RetrieveAETitle
     >(0008,103E) LO [] SeriesDescription
     >(0008,1050) PN [] PerformingPhysicianName
     >(0008,1070) PN [] OperatorsName
     >(0008,1140) SQ [16 Items] ReferencedImageSequence
     >>Item #1
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1506] ReferencedSOPInstanceUID
     >>Item #2
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1512] ReferencedSOPInstanceUID
     >>Item #3
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1518] ReferencedSOPInstanceUID
     >>Item #4
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1516] ReferencedSOPInstanceUID
     >>Item #5
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1515] ReferencedSOPInstanceUID
     >>Item #6
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1507] ReferencedSOPInstanceUID
     >>Item #7
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1513] ReferencedSOPInstanceUID
     >>Item #8
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1504] ReferencedSOPInstanceUID
     >>Item #9
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1511] ReferencedSOPInstanceUID
     >>Item #10
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1519] ReferencedSOPInstanceUID
     >>Item #11
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1508] ReferencedSOPInstanceUID
     >>Item #12
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1509] ReferencedSOPInstanceUID
     >>Item #13
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1505] ReferencedSOPInstanceUID
     ...
     
     09:27:30,265 INFO  - OF_MPPS<-DCM4CHEE(3): M-UPDATE ./2.25.139758039258923290778858571462108504735
     09:27:30,268 INFO  - OF_MPPS<-DCM4CHEE(3) << 1:N-SET-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.3.1.2.3.3 - Modality Performed Procedure Step SOP Class
       iuid=2.25.139758039258923290778858571462108504735 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:27:30,268 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.3.1.2.3.3] AffectedSOPClassUID
     (0000,0100) US [33056] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [2.25.139758039258923290778858571462108504735] AffectedSOPInsta
     
     09:27:30,270 INFO  - OF_MPPS<-DCM4CHEE(3) >> A-RELEASE-RQ
     09:27:30,270 DEBUG - OF_MPPS<-DCM4CHEE(3): enter state: Sta8 - Awaiting local A-RELEASE response primitive
     09:27:30,270 INFO  - OF_MPPS<-DCM4CHEE(3) << A-RELEASE-RP
     09:27:30,270 DEBUG - OF_MPPS<-DCM4CHEE(3): enter state: Sta13 - Awaiting Transport Connection Close Indication
     09:27:30,320 INFO  - OF_MPPS<-DCM4CHEE(3): close Socket[addr=/172.20.0.7,port=49308,localport=11104]
     09:27:30,321 DEBUG - OF_MPPS<-DCM4CHEE(3): enter state: Sta1 - Idle

   ```

5. Test [IHE Transaction RAD-8 Modality Images Stored](http://ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#%5B%7B%22num%22%3A301%2C%22gen%22%3A0%7D%2C%7B%22name%22%3A%22XYZ%22%7D%2C88%2C703%2C0%5D)
   and [IHE Transaction RAD-49  Instance Availability Notification](http://www.ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol3.pdf#%5B%7B%22num%22%3A229%2C%22gen%22%3A0%7D%2C%7B%22name%22%3A%22XYZ%22%7D%2C88%2C560%2C0%5D)
 
   - Send sample images to the Archive
      ```
     $ storescu -b MODALITY -c DCM4CHEE@dcm4chee:11112 ~/dcm4che/etc/testdata/dicom
     Scanning files to send
     ................
     Scanned 16 files in 0.043s (=2ms/file)
     09:42:21,066 INFO  - Initiate connection from 0.0.0.0/0.0.0.0:0 to dcm4chee:11112
     09:42:21,070 INFO  - Established connection Socket[addr=dcm4chee/192.168.2.134,port=11112,localport=35796]
     09:42:21,077 DEBUG - /192.168.2.134:35796->dcm4chee/192.168.2.134:11112(1): enter state: Sta4 - Awaiting transport connection opening to complete
     09:42:21,077 INFO  - MODALITY->DCM4CHEE(1) << A-ASSOCIATE-RQ
     09:42:21,082 DEBUG - A-ASSOCIATE-RQ[
       calledAET: DCM4CHEE
       callingAET: MODALITY
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         as: 1.2.840.10008.1.1 - Verification SOP Class
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
       PresentationContext[id: 3
         as: 1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
         ts: 1.2.840.10008.1.2.1 - Explicit VR Little Endian
       ]
       PresentationContext[id: 5
         as: 1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
     ]
     09:42:21,082 DEBUG - MODALITY->DCM4CHEE(1): enter state: Sta5 - Awaiting A-ASSOCIATE-AC or A-ASSOCIATE-RJ PDU
     09:42:21,083 INFO  - MODALITY->DCM4CHEE(1) >> A-ASSOCIATE-AC
     09:42:21,083 DEBUG - A-ASSOCIATE-AC[
       calledAET: DCM4CHEE
       callingAET: MODALITY
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         result: 0 - acceptance
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
       PresentationContext[id: 3
         result: 0 - acceptance
         ts: 1.2.840.10008.1.2.1 - Explicit VR Little Endian
       ]
       PresentationContext[id: 5
         result: 0 - acceptance
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
     ]
     09:42:21,083 DEBUG - MODALITY->DCM4CHEE(1): enter state: Sta6 - Association established and ready for data transfer
     Connected to DCM4CHEE in 20ms
     09:42:21,086 INFO  - MODALITY->DCM4CHEE(1) << 1:C-STORE-RQ[pcid=5, prior=0
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1506 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,101 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [1] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1506] AffectedSOPInstanceUID
     
     09:42:21,103 INFO  - MODALITY->DCM4CHEE(1) << 2:C-STORE-RQ[pcid=5, prior=0
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1512 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,103 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [2] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1512] AffectedSOPInstanceUID
     
     09:42:21,139 INFO  - MODALITY->DCM4CHEE(1) << 3:C-STORE-RQ[pcid=5, prior=0
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1518 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,139 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [3] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1518] AffectedSOPInstanceUID
     
     09:42:21,140 INFO  - MODALITY->DCM4CHEE(1) << 4:C-STORE-RQ[pcid=5, prior=0
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1516 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,140 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [4] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1516] AffectedSOPInstanceUID
     
     09:42:21,141 INFO  - MODALITY->DCM4CHEE(1) << 5:C-STORE-RQ[pcid=5, prior=0
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1515 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,141 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [5] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1515] AffectedSOPInstanceUID
     
     09:42:21,142 INFO  - MODALITY->DCM4CHEE(1) << 6:C-STORE-RQ[pcid=5, prior=0
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1507 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,142 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [6] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1507] AffectedSOPInstanceUID
     
     09:42:21,143 INFO  - MODALITY->DCM4CHEE(1) << 7:C-STORE-RQ[pcid=5, prior=0
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1513 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,143 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [7] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1513] AffectedSOPInstanceUID
     
     09:42:21,143 INFO  - MODALITY->DCM4CHEE(1) << 8:C-STORE-RQ[pcid=5, prior=0
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1504 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,143 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [8] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1504] AffectedSOPInstanceUID
     
     09:42:21,144 INFO  - MODALITY->DCM4CHEE(1) << 9:C-STORE-RQ[pcid=5, prior=0
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1511 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,144 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [9] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1511] AffectedSOPInstanceUID
     
     09:42:21,157 INFO  - MODALITY->DCM4CHEE(1) << 10:C-STORE-RQ[pcid=5, prior=0
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1519 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,157 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [10] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1519] AffectedSOPInstanceUID
     
     09:42:21,158 INFO  - MODALITY->DCM4CHEE(1) << 11:C-STORE-RQ[pcid=5, prior=0
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1508 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,158 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [11] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1508] AffectedSOPInstanceUID
     
     09:42:21,160 INFO  - MODALITY->DCM4CHEE(1) << 12:C-STORE-RQ[pcid=5, prior=0
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1509 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,160 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [12] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1509] AffectedSOPInstanceUID
     
     09:42:21,161 INFO  - MODALITY->DCM4CHEE(1) << 13:C-STORE-RQ[pcid=5, prior=0
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1505 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,161 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [13] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1505] AffectedSOPInstanceUID
     
     09:42:21,162 INFO  - MODALITY->DCM4CHEE(1) << 14:C-STORE-RQ[pcid=5, prior=0
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1510 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,162 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [14] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1510] AffectedSOPInstanceUID
     
     09:42:21,163 INFO  - MODALITY->DCM4CHEE(1) << 15:C-STORE-RQ[pcid=5, prior=0
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1517 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,163 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [15] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1517] AffectedSOPInstanceUID
     
     09:42:21,164 INFO  - MODALITY->DCM4CHEE(1) << 16:C-STORE-RQ[pcid=5, prior=0
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1514 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,164 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [16] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1514] AffectedSOPInstanceUID
     
     09:42:21,221 INFO  - MODALITY->DCM4CHEE(1) >> 1:C-STORE-RSP[pcid=5, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1506 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,221 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1506] AffectedSOPInstanceUID
     
     .09:42:21,242 INFO  - MODALITY->DCM4CHEE(1) >> 2:C-STORE-RSP[pcid=5, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1512 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,242 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [2] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1512] AffectedSOPInstanceUID
     
     .09:42:21,267 INFO  - MODALITY->DCM4CHEE(1) >> 3:C-STORE-RSP[pcid=5, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1518 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,267 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [3] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1518] AffectedSOPInstanceUID
     
     .09:42:21,299 INFO  - MODALITY->DCM4CHEE(1) >> 4:C-STORE-RSP[pcid=5, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1516 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,299 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [4] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1516] AffectedSOPInstanceUID
     
     .09:42:21,317 INFO  - MODALITY->DCM4CHEE(1) >> 5:C-STORE-RSP[pcid=5, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1515 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,317 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [5] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1515] AffectedSOPInstanceUID
     
     .09:42:21,336 INFO  - MODALITY->DCM4CHEE(1) >> 6:C-STORE-RSP[pcid=5, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1507 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,337 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [6] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1507] AffectedSOPInstanceUID
     
     .09:42:21,353 INFO  - MODALITY->DCM4CHEE(1) >> 7:C-STORE-RSP[pcid=5, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1513 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,353 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [7] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1513] AffectedSOPInstanceUID
     
     .09:42:21,370 INFO  - MODALITY->DCM4CHEE(1) >> 8:C-STORE-RSP[pcid=5, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1504 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,370 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [8] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1504] AffectedSOPInstanceUID
     
     .09:42:21,386 INFO  - MODALITY->DCM4CHEE(1) >> 9:C-STORE-RSP[pcid=5, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1511 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,386 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [9] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1511] AffectedSOPInstanceUID
     
     .09:42:21,401 INFO  - MODALITY->DCM4CHEE(1) >> 10:C-STORE-RSP[pcid=5, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1519 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,401 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [10] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1519] AffectedSOPInstanceUID
     
     .09:42:21,410 INFO  - MODALITY->DCM4CHEE(1) >> 11:C-STORE-RSP[pcid=5, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1508 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,410 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [11] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1508] AffectedSOPInstanceUID
     
     .09:42:21,425 INFO  - MODALITY->DCM4CHEE(1) >> 12:C-STORE-RSP[pcid=5, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1509 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,426 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [12] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1509] AffectedSOPInstanceUID
     
     .09:42:21,434 INFO  - MODALITY->DCM4CHEE(1) >> 13:C-STORE-RSP[pcid=5, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1505 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,434 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [13] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1505] AffectedSOPInstanceUID
     
     .09:42:21,443 INFO  - MODALITY->DCM4CHEE(1) >> 14:C-STORE-RSP[pcid=5, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1510 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,443 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [14] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1510] AffectedSOPInstanceUID
     
     .09:42:21,454 INFO  - MODALITY->DCM4CHEE(1) >> 15:C-STORE-RSP[pcid=5, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1517 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,454 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [15] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1517] AffectedSOPInstanceUID
     
     .09:42:21,464 INFO  - MODALITY->DCM4CHEE(1) >> 16:C-STORE-RSP[pcid=5, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1514 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:21,465 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [16] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1514] AffectedSOPInstanceUID
     
     .09:42:21,465 INFO  - MODALITY->DCM4CHEE(1) << A-RELEASE-RQ
     09:42:21,465 DEBUG - MODALITY->DCM4CHEE(1): enter state: Sta7 - Awaiting A-RELEASE-RP PDU
     09:42:21,465 INFO  - MODALITY->DCM4CHEE(1) >> A-RELEASE-RP
     09:42:21,465 INFO  - MODALITY->DCM4CHEE(1): close Socket[addr=dcm4chee/192.168.2.134,port=11112,localport=35796]
     09:42:21,465 DEBUG - MODALITY->DCM4CHEE(1): enter state: Sta1 - Idle
     Sent 16 objects (=2.027MB) in 0.381s (=5.32MB/s)

      ```
      
   - Verify in the Archive UI that the images were stored:
      [[/images/created-mwlitem.png|stored-images.png]]

   - Verify if the Archive sent - after a delay up to one minute - an IAN message to the started _ianscp_ instance 
     ```
     $ ianscp -b OF_IAN:12104
     :
     09:42:29,129 INFO  - Accept connection Socket[addr=/172.20.0.7,port=56822,localport=12104]
     09:42:29,129 DEBUG - /192.168.2.143:12104<-/172.20.0.7:56822(2): enter state: Sta2 - Transport connection open
     09:42:29,129 INFO  - OF_IAN<-DCM4CHEE(2) >> A-ASSOCIATE-RQ
     09:42:29,129 DEBUG - A-ASSOCIATE-RQ[
       calledAET: OF_IAN
       callingAET: DCM4CHEE
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         as: 1.2.840.10008.5.1.4.33 - Instance Availability Notification SOP Class
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
     ]
     09:42:29,130 DEBUG - OF_IAN<-DCM4CHEE(2): enter state: Sta3 - Awaiting local A-ASSOCIATE response primitive
     09:42:29,130 INFO  - OF_IAN<-DCM4CHEE(2) << A-ASSOCIATE-AC
     09:42:29,130 DEBUG - A-ASSOCIATE-AC[
       calledAET: OF_IAN
       callingAET: DCM4CHEE
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         result: 0 - acceptance
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
     ]
     09:42:29,130 DEBUG - OF_IAN<-DCM4CHEE(2): enter state: Sta6 - Association established and ready for data transfer
     09:42:29,131 INFO  - OF_IAN<-DCM4CHEE(2) >> 1:N-CREATE-RQ[pcid=1
       cuid=1.2.840.10008.5.1.4.33 - Instance Availability Notification SOP Class
       iuid=2.25.173600888434690681645999328847779415386 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:29,131 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.33] AffectedSOPClassUID
     (0000,0100) US [320] CommandField
     (0000,0110) US [1] MessageID
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [2.25.173600888434690681645999328847779415386] AffectedSOPInsta
     
     09:42:29,133 DEBUG - Dataset:
     (0008,1111) SQ [1 Items] ReferencedPerformedProcedureStepSequence
     >Item #1
     >(0008,1150) UI [1.2.840.10008.3.1.2.3.3] ReferencedSOPClassUID
     >(0008,1155) UI [2.25.139758039258923290778858571462108504735] ReferencedSOPIn
     >(0040,4019) SQ [] PerformedWorkitemCodeSequence
     (0008,1115) SQ [1 Items] ReferencedSeriesSequence
     >Item #1
     >(0008,1199) SQ [16 Items] ReferencedSOPSequence
     >>Item #1
     >>(0008,0054) AE [DCM4CHEE] RetrieveAETitle
     >>(0008,0056) CS [ONLINE] InstanceAvailability
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1514] ReferencedSOPInstanceUID
     >>Item #2
     >>(0008,0054) AE [DCM4CHEE] RetrieveAETitle
     >>(0008,0056) CS [ONLINE] InstanceAvailability
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1517] ReferencedSOPInstanceUID
     >>Item #3
     >>(0008,0054) AE [DCM4CHEE] RetrieveAETitle
     >>(0008,0056) CS [ONLINE] InstanceAvailability
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1510] ReferencedSOPInstanceUID
     >>Item #4
     >>(0008,0054) AE [DCM4CHEE] RetrieveAETitle
     >>(0008,0056) CS [ONLINE] InstanceAvailability
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1505] ReferencedSOPInstanceUID
     >>Item #5
     >>(0008,0054) AE [DCM4CHEE] RetrieveAETitle
     >>(0008,0056) CS [ONLINE] InstanceAvailability
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1509] ReferencedSOPInstanceUID
     >>Item #6
     >>(0008,0054) AE [DCM4CHEE] RetrieveAETitle
     >>(0008,0056) CS [ONLINE] InstanceAvailability
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1508] ReferencedSOPInstanceUID
     >>Item #7
     >>(0008,0054) AE [DCM4CHEE] RetrieveAETitle
     >>(0008,0056) CS [ONLINE] InstanceAvailability
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1519] ReferencedSOPInstanceUID
     >>Item #8
     >>(0008,0054) AE [DCM4CHEE] RetrieveAETitle
     >>(0008,0056) CS [ONLINE] InstanceAvailability
     >>(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >>(0008,1155) UI [1.113654.5.15.1511] ReferencedSOPInstanceUID
     >>Item #9
     >>(0008,0054) AE [DCM4CHEE] RetrieveAETitle
     ...
     
     09:42:29,133 INFO  - OF_IAN<-DCM4CHEE(2): M-WRITE ./2.25.173600888434690681645999328847779415386
     09:42:29,134 INFO  - OF_IAN<-DCM4CHEE(2) << 1:N-CREATE-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.5.1.4.33 - Instance Availability Notification SOP Class
       iuid=2.25.173600888434690681645999328847779415386 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:42:29,134 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.33] AffectedSOPClassUID
     (0000,0100) US [33088] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [2.25.173600888434690681645999328847779415386] AffectedSOPInsta
     
     09:42:29,135 INFO  - OF_IAN<-DCM4CHEE(2) >> A-RELEASE-RQ
     09:42:29,135 DEBUG - OF_IAN<-DCM4CHEE(2): enter state: Sta8 - Awaiting local A-RELEASE response primitive
     09:42:29,136 INFO  - OF_IAN<-DCM4CHEE(2) << A-RELEASE-RP
     09:42:29,136 DEBUG - OF_IAN<-DCM4CHEE(2): enter state: Sta13 - Awaiting Transport Connection Close Indication
     09:42:29,186 INFO  - OF_IAN<-DCM4CHEE(2): close Socket[addr=/172.20.0.7,port=56822,localport=12104]
     09:42:29,186 DEBUG - OF_IAN<-DCM4CHEE(2): enter state: Sta1 - Idle
     ```

6. Test [IHE Transaction RAD-10 Storage Commitment](http://ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#%5B%7B%22num%22%3A343%2C%22gen%22%3A0%7D%2C%7B%22name%22%3A%22XYZ%22%7D%2C88%2C703%2C0%5D)

   - Request Storage Commitment for stored sample images from the Archive:
     ```
     $ stgcmtscu -b MODALITY:10104 -c DCM4CHEE@dcm4chee:11112 ~/dcm4che/etc/testdata/dicom
     09:55:09,408 INFO  - Scanning files
     ................09:55:09,445 INFO  - Initiate connection from 0.0.0.0/0.0.0.0:0 to dcm4chee:11112
     09:55:09,445 INFO  - Start TCP Listener on 0.0.0.0/0.0.0.0:10104
     09:55:09,447 INFO  - Established connection Socket[addr=dcm4chee/192.168.2.134,port=11112,localport=43094]
     09:55:09,454 DEBUG - /192.168.2.134:43094->dcm4chee/192.168.2.134:11112(1): enter state: Sta4 - Awaiting transport connection opening to complete
     09:55:09,454 INFO  - MODALITY->DCM4CHEE(1) << A-ASSOCIATE-RQ
     09:55:09,459 DEBUG - A-ASSOCIATE-RQ[
       calledAET: DCM4CHEE
       callingAET: MODALITY
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         as: 1.2.840.10008.1.1 - Verification SOP Class
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
       PresentationContext[id: 2
         as: 1.2.840.10008.1.20.1 - Storage Commitment Push Model SOP Class
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
         ts: 1.2.840.10008.1.2.1 - Explicit VR Little Endian
         ts: 1.2.840.10008.1.2.2 - Explicit VR Big Endian (Retired)
       ]
     ]
     09:55:09,459 DEBUG - MODALITY->DCM4CHEE(1): enter state: Sta5 - Awaiting A-ASSOCIATE-AC or A-ASSOCIATE-RJ PDU
     09:55:09,460 INFO  - MODALITY->DCM4CHEE(1) >> A-ASSOCIATE-AC
     09:55:09,460 DEBUG - A-ASSOCIATE-AC[
       calledAET: DCM4CHEE
       callingAET: MODALITY
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         result: 0 - acceptance
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
       PresentationContext[id: 2
         result: 0 - acceptance
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
     ]
     09:55:09,460 DEBUG - MODALITY->DCM4CHEE(1): enter state: Sta6 - Association established and ready for data transfer
     09:55:09,471 INFO  - MODALITY->DCM4CHEE(1) << 1:N-ACTION-RQ[pcid=2, actionID=1
       cuid=1.2.840.10008.1.20.1 - Storage Commitment Push Model SOP Class
       iuid=1.2.840.10008.1.20.1.1 - Storage Commitment Push Model SOP Instance
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:55:09,486 DEBUG - Command:
     (0000,0003) UI [1.2.840.10008.1.20.1] RequestedSOPClassUID
     (0000,0100) US [304] CommandField
     (0000,0110) US [1] MessageID
     (0000,0800) US [0] CommandDataSetType
     (0000,1001) UI [1.2.840.10008.1.20.1.1] RequestedSOPInstanceUID
     (0000,1008) US [1] ActionTypeID
     
     09:55:09,486 DEBUG - Dataset:
     (0008,1195) UI [2.25.305954146407928863169083390414009719991] TransactionUID
     (0008,1199) SQ [16 Items] ReferencedSOPSequence
     >Item #1
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1506] ReferencedSOPInstanceUID
     >Item #2
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1512] ReferencedSOPInstanceUID
     >Item #3
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1518] ReferencedSOPInstanceUID
     >Item #4
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1516] ReferencedSOPInstanceUID
     >Item #5
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1515] ReferencedSOPInstanceUID
     >Item #6
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1507] ReferencedSOPInstanceUID
     >Item #7
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1513] ReferencedSOPInstanceUID
     >Item #8
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1504] ReferencedSOPInstanceUID
     >Item #9
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1511] ReferencedSOPInstanceUID
     >Item #10
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1519] ReferencedSOPInstanceUID
     >Item #11
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1508] ReferencedSOPInstanceUID
     >Item #12
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1509] ReferencedSOPInstanceUID
     >Item #13
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1505] ReferencedSOPInstanceUID
     >Item #14
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1510] ReferencedSOPInstanceUID
     >Item #15
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1517] ReferencedSOPInstanceUID
     >Item #16
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1514] ReferencedSOPInstanceUID
     
     09:55:09,518 INFO  - MODALITY->DCM4CHEE(1) >> 1:N-ACTION-RSP[pcid=2, status=0H
       cuid=1.2.840.10008.1.20.1 - Storage Commitment Push Model SOP Class
       iuid=1.2.840.10008.1.20.1.1 - Storage Commitment Push Model SOP Instance
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:55:09,519 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.1.20.1] AffectedSOPClassUID
     (0000,0100) US [33072] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.2.840.10008.1.20.1.1] AffectedSOPInstanceUID
     
     09:55:09,519 INFO  - MODALITY->DCM4CHEE(1) << A-RELEASE-RQ
     09:55:09,519 DEBUG - MODALITY->DCM4CHEE(1): enter state: Sta7 - Awaiting A-RELEASE-RP PDU
     09:55:09,520 INFO  - MODALITY->DCM4CHEE(1) >> A-RELEASE-RP
     09:55:09,520 INFO  - MODALITY->DCM4CHEE(1): close Socket[addr=dcm4chee/192.168.2.134,port=11112,localport=43094]
     09:55:09,520 DEBUG - MODALITY->DCM4CHEE(1): enter state: Sta1 - Idle
     Wait for 1 outstanding Storage Commitment Result(s) ...
     09:55:09,574 INFO  - Accept connection Socket[addr=/172.20.0.7,port=35845,localport=10104]
     09:55:09,574 DEBUG - /192.168.2.143:10104<-/172.20.0.7:35845(2): enter state: Sta2 - Transport connection open
     09:55:09,574 INFO  - MODALITY<-DCM4CHEE(2) >> A-ASSOCIATE-RQ
     09:55:09,575 DEBUG - A-ASSOCIATE-RQ[
       calledAET: MODALITY
       callingAET: DCM4CHEE
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         as: 1.2.840.10008.1.20.1 - Storage Commitment Push Model SOP Class
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
       RoleSelection[
         sopClass: 1.2.840.10008.1.20.1 - Storage Commitment Push Model SOP Class
         scu: false
         scp: true
       ]
     ]
     09:55:09,575 DEBUG - MODALITY<-DCM4CHEE(2): enter state: Sta3 - Awaiting local A-ASSOCIATE response primitive
     09:55:09,575 INFO  - MODALITY<-DCM4CHEE(2) << A-ASSOCIATE-AC
     09:55:09,575 DEBUG - A-ASSOCIATE-AC[
       calledAET: MODALITY
       callingAET: DCM4CHEE
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         result: 0 - acceptance
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
       RoleSelection[
         sopClass: 1.2.840.10008.1.20.1 - Storage Commitment Push Model SOP Class
         scu: false
         scp: true
       ]
     ]
     09:55:09,575 DEBUG - MODALITY<-DCM4CHEE(2): enter state: Sta6 - Association established and ready for data transfer
     09:55:09,576 INFO  - MODALITY<-DCM4CHEE(2) >> 1:N-EVENT-REPORT-RQ[pcid=1, eventID=1
       cuid=1.2.840.10008.1.20.1 - Storage Commitment Push Model SOP Class
       iuid=1.2.840.10008.1.20.1.1 - Storage Commitment Push Model SOP Instance
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:55:09,576 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.1.20.1] AffectedSOPClassUID
     (0000,0100) US [256] CommandField
     (0000,0110) US [1] MessageID
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.2.840.10008.1.20.1.1] AffectedSOPInstanceUID
     (0000,1002) US [1] EventTypeID
     
     09:55:09,576 DEBUG - Dataset:
     (0008,1195) UI [2.25.305954146407928863169083390414009719991] TransactionUID
     (0008,1199) SQ [16 Items] ReferencedSOPSequence
     >Item #1
     >(0008,0054) AE [DCM4CHEE] RetrieveAETitle
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1506] ReferencedSOPInstanceUID
     >Item #2
     >(0008,0054) AE [DCM4CHEE] RetrieveAETitle
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1512] ReferencedSOPInstanceUID
     >Item #3
     >(0008,0054) AE [DCM4CHEE] RetrieveAETitle
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1518] ReferencedSOPInstanceUID
     >Item #4
     >(0008,0054) AE [DCM4CHEE] RetrieveAETitle
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1516] ReferencedSOPInstanceUID
     >Item #5
     >(0008,0054) AE [DCM4CHEE] RetrieveAETitle
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1515] ReferencedSOPInstanceUID
     >Item #6
     >(0008,0054) AE [DCM4CHEE] RetrieveAETitle
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1507] ReferencedSOPInstanceUID
     >Item #7
     >(0008,0054) AE [DCM4CHEE] RetrieveAETitle
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1513] ReferencedSOPInstanceUID
     >Item #8
     >(0008,0054) AE [DCM4CHEE] RetrieveAETitle
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1504] ReferencedSOPInstanceUID
     >Item #9
     >(0008,0054) AE [DCM4CHEE] RetrieveAETitle
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1511] ReferencedSOPInstanceUID
     >Item #10
     >(0008,0054) AE [DCM4CHEE] RetrieveAETitle
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1519] ReferencedSOPInstanceUID
     >Item #11
     >(0008,0054) AE [DCM4CHEE] RetrieveAETitle
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1508] ReferencedSOPInstanceUID
     >Item #12
     >(0008,0054) AE [DCM4CHEE] RetrieveAETitle
     >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.4] ReferencedSOPClassUID
     >(0008,1155) UI [1.113654.5.15.1509] ReferencedSOPInstanceUID
     ...
     
     09:55:09,577 INFO  - MODALITY<-DCM4CHEE(2): M-WRITE ./2.25.305954146407928863169083390414009719991
     09:55:09,577 INFO  - MODALITY<-DCM4CHEE(2) << 1:N-EVENT-REPORT-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.1.20.1 - Storage Commitment Push Model SOP Class
       iuid=1.2.840.10008.1.20.1.1 - Storage Commitment Push Model SOP Instance
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     09:55:09,577 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.1.20.1] AffectedSOPClassUID
     (0000,0100) US [33024] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.2.840.10008.1.20.1.1] AffectedSOPInstanceUID
     
     09:55:09,578 INFO  - MODALITY<-DCM4CHEE(2) >> A-RELEASE-RQ
     09:55:09,578 DEBUG - MODALITY<-DCM4CHEE(2): enter state: Sta8 - Awaiting local A-RELEASE response primitive
     09:55:09,579 INFO  - MODALITY<-DCM4CHEE(2) << A-RELEASE-RP
     09:55:09,579 DEBUG - MODALITY<-DCM4CHEE(2): enter state: Sta13 - Awaiting Transport Connection Close Indication
     09:55:09,580 INFO  - Stop TCP Listener on 0.0.0.0/0.0.0.0:10104
     09:55:09,630 INFO  - MODALITY<-DCM4CHEE(2): close Socket[addr=/172.20.0.7,port=35845,localport=10104]
     09:55:09,630 DEBUG - MODALITY<-DCM4CHEE(2): enter state: Sta1 - Idle
     ```

7. Test [IHE Transaction RAD-11 Query Image Availability](http://ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#%5B%7B%22num%22%3A349%2C%22gen%22%3A0%7D%2C%7B%22name%22%3A%22XYZ%22%7D%2C88%2C703%2C0%5D)

   - Query Archive for Series Instance UID(s) by known Study Instance UID:
     ```
     $ findscu -L SERIES -b OF_MPPS -c DCM4CHEE@dcm4chee:11112 -mStudyInstanceUID=1.113654.3.13.1026 -rSeriesInstanceUID
     10:00:20,118 INFO  - Initiate connection from 0.0.0.0/0.0.0.0:0 to dcm4chee:11112
     10:00:20,121 INFO  - Established connection Socket[addr=dcm4chee/192.168.2.134,port=11112,localport=50235]
     10:00:20,127 DEBUG - /192.168.2.134:50235->dcm4chee/192.168.2.134:11112(1): enter state: Sta4 - Awaiting transport connection opening to complete
     10:00:20,128 INFO  - OF_MPPS->DCM4CHEE(1) << A-ASSOCIATE-RQ
     10:00:20,133 DEBUG - A-ASSOCIATE-RQ[
       calledAET: DCM4CHEE
       callingAET: OF_MPPS
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         as: 1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
         ts: 1.2.840.10008.1.2.1 - Explicit VR Little Endian
         ts: 1.2.840.10008.1.2.2 - Explicit VR Big Endian (Retired)
       ]
     ]
     10:00:20,133 DEBUG - OF_MPPS->DCM4CHEE(1): enter state: Sta5 - Awaiting A-ASSOCIATE-AC or A-ASSOCIATE-RJ PDU
     10:00:20,136 INFO  - OF_MPPS->DCM4CHEE(1) >> A-ASSOCIATE-AC
     10:00:20,136 DEBUG - A-ASSOCIATE-AC[
       calledAET: DCM4CHEE
       callingAET: OF_MPPS
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         result: 0 - acceptance
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
     ]
     10:00:20,136 DEBUG - OF_MPPS->DCM4CHEE(1): enter state: Sta6 - Association established and ready for data transfer
     10:00:20,138 INFO  - OF_MPPS->DCM4CHEE(1) << 1:C-FIND-RQ[pcid=1, prior=0
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:00:20,155 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32] CommandField
     (0000,0110) US [1] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     
     10:00:20,155 DEBUG - Dataset:
     (0008,0052) CS [SERIES] QueryRetrieveLevel
     (0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     (0020,000E) UI [] SeriesInstanceUID
     
     10:00:20,225 INFO  - OF_MPPS->DCM4CHEE(1) >> 1:C-FIND-RSP[pcid=1, status=ff00H
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:00:20,225 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32800] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [0] CommandDataSetType
     (0000,0900) US [65280] Status
     
     10:00:20,225 DEBUG - Dataset:
     (0008,0052) CS [SERIES] QueryRetrieveLevel
     (0008,0054) AE [DCM4CHEE] RetrieveAETitle
     (0008,0056) CS [ONLINE] InstanceAvailability
     (0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     (0020,000E) UI [1.113654.5.14.1035] SeriesInstanceUID
     
     10:00:20,226 INFO  - OF_MPPS->DCM4CHEE(1) >> 1:C-FIND-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:00:20,226 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32800] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     
     10:00:20,226 INFO  - OF_MPPS->DCM4CHEE(1) << A-RELEASE-RQ
     10:00:20,226 DEBUG - OF_MPPS->DCM4CHEE(1): enter state: Sta7 - Awaiting A-RELEASE-RP PDU
     10:00:20,227 INFO  - OF_MPPS->DCM4CHEE(1) >> A-RELEASE-RP
     10:00:20,227 INFO  - OF_MPPS->DCM4CHEE(1): close Socket[addr=dcm4chee/192.168.2.134,port=11112,localport=50235]
     10:00:20,227 DEBUG - OF_MPPS->DCM4CHEE(1): enter state: Sta1 - Idle
     ```
   
   - Query Archive for SOP Instance UIDs by known Study Instance UID and returned Series Instance UID:
     ```
     $ findscu -LIMAGE -b OF_MPPS -c DCM4CHEE@dcm4chee:11112 -mStudyInstanceUID=1.113654.3.13.1026 -mSeriesInstanceUID=1.113654.5.14.1035 -rSOPInstanceUID
     10:01:00,594 INFO  - Initiate connection from 0.0.0.0/0.0.0.0:0 to dcm4chee:11112
     10:01:00,598 INFO  - Established connection Socket[addr=dcm4chee/192.168.2.134,port=11112,localport=59331]
     10:01:00,605 DEBUG - /192.168.2.134:59331->dcm4chee/192.168.2.134:11112(1): enter state: Sta4 - Awaiting transport connection opening to complete
     10:01:00,606 INFO  - OF_MPPS->DCM4CHEE(1) << A-ASSOCIATE-RQ
     10:01:00,612 DEBUG - A-ASSOCIATE-RQ[
       calledAET: DCM4CHEE
       callingAET: OF_MPPS
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         as: 1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
         ts: 1.2.840.10008.1.2.1 - Explicit VR Little Endian
         ts: 1.2.840.10008.1.2.2 - Explicit VR Big Endian (Retired)
       ]
     ]
     10:01:00,612 DEBUG - OF_MPPS->DCM4CHEE(1): enter state: Sta5 - Awaiting A-ASSOCIATE-AC or A-ASSOCIATE-RJ PDU
     10:01:00,614 INFO  - OF_MPPS->DCM4CHEE(1) >> A-ASSOCIATE-AC
     10:01:00,614 DEBUG - A-ASSOCIATE-AC[
       calledAET: DCM4CHEE
       callingAET: OF_MPPS
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         result: 0 - acceptance
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
     ]
     10:01:00,614 DEBUG - OF_MPPS->DCM4CHEE(1): enter state: Sta6 - Association established and ready for data transfer
     10:01:00,617 INFO  - OF_MPPS->DCM4CHEE(1) << 1:C-FIND-RQ[pcid=1, prior=0
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:01:00,635 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32] CommandField
     (0000,0110) US [1] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     
     10:01:00,635 DEBUG - Dataset:
     (0008,0018) UI [] SOPInstanceUID
     (0008,0052) CS [IMAGE] QueryRetrieveLevel
     (0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     (0020,000E) UI [1.113654.5.14.1035] SeriesInstanceUID
     
     10:01:00,702 INFO  - OF_MPPS->DCM4CHEE(1) >> 1:C-FIND-RSP[pcid=1, status=ff00H
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:01:00,702 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32800] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [0] CommandDataSetType
     (0000,0900) US [65280] Status
     
     10:01:00,702 DEBUG - Dataset:
     (0008,0018) UI [1.113654.5.15.1514] SOPInstanceUID
     (0008,0052) CS [IMAGE] QueryRetrieveLevel
     (0008,0054) AE [DCM4CHEE] RetrieveAETitle
     (0008,0056) CS [ONLINE] InstanceAvailability
     (0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     (0020,000E) UI [1.113654.5.14.1035] SeriesInstanceUID
     
     10:01:00,703 INFO  - OF_MPPS->DCM4CHEE(1) >> 1:C-FIND-RSP[pcid=1, status=ff00H
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:01:00,703 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32800] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [0] CommandDataSetType
     (0000,0900) US [65280] Status
     
     10:01:00,703 DEBUG - Dataset:
     (0008,0018) UI [1.113654.5.15.1517] SOPInstanceUID
     (0008,0052) CS [IMAGE] QueryRetrieveLevel
     (0008,0054) AE [DCM4CHEE] RetrieveAETitle
     (0008,0056) CS [ONLINE] InstanceAvailability
     (0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     (0020,000E) UI [1.113654.5.14.1035] SeriesInstanceUID
     
     10:01:00,703 INFO  - OF_MPPS->DCM4CHEE(1) >> 1:C-FIND-RSP[pcid=1, status=ff00H
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:01:00,703 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32800] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [0] CommandDataSetType
     (0000,0900) US [65280] Status
     
     10:01:00,703 DEBUG - Dataset:
     (0008,0018) UI [1.113654.5.15.1510] SOPInstanceUID
     (0008,0052) CS [IMAGE] QueryRetrieveLevel
     (0008,0054) AE [DCM4CHEE] RetrieveAETitle
     (0008,0056) CS [ONLINE] InstanceAvailability
     (0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     (0020,000E) UI [1.113654.5.14.1035] SeriesInstanceUID
     
     10:01:00,704 INFO  - OF_MPPS->DCM4CHEE(1) >> 1:C-FIND-RSP[pcid=1, status=ff00H
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:01:00,704 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32800] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [0] CommandDataSetType
     (0000,0900) US [65280] Status
     
     10:01:00,704 DEBUG - Dataset:
     (0008,0018) UI [1.113654.5.15.1505] SOPInstanceUID
     (0008,0052) CS [IMAGE] QueryRetrieveLevel
     (0008,0054) AE [DCM4CHEE] RetrieveAETitle
     (0008,0056) CS [ONLINE] InstanceAvailability
     (0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     (0020,000E) UI [1.113654.5.14.1035] SeriesInstanceUID
     
     10:01:00,704 INFO  - OF_MPPS->DCM4CHEE(1) >> 1:C-FIND-RSP[pcid=1, status=ff00H
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:01:00,704 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32800] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [0] CommandDataSetType
     (0000,0900) US [65280] Status
     
     10:01:00,704 DEBUG - Dataset:
     (0008,0018) UI [1.113654.5.15.1509] SOPInstanceUID
     (0008,0052) CS [IMAGE] QueryRetrieveLevel
     (0008,0054) AE [DCM4CHEE] RetrieveAETitle
     (0008,0056) CS [ONLINE] InstanceAvailability
     (0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     (0020,000E) UI [1.113654.5.14.1035] SeriesInstanceUID
     
     10:01:00,705 INFO  - OF_MPPS->DCM4CHEE(1) >> 1:C-FIND-RSP[pcid=1, status=ff00H
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:01:00,705 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32800] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [0] CommandDataSetType
     (0000,0900) US [65280] Status
     
     10:01:00,705 DEBUG - Dataset:
     (0008,0018) UI [1.113654.5.15.1508] SOPInstanceUID
     (0008,0052) CS [IMAGE] QueryRetrieveLevel
     (0008,0054) AE [DCM4CHEE] RetrieveAETitle
     (0008,0056) CS [ONLINE] InstanceAvailability
     (0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     (0020,000E) UI [1.113654.5.14.1035] SeriesInstanceUID
     
     10:01:00,705 INFO  - OF_MPPS->DCM4CHEE(1) >> 1:C-FIND-RSP[pcid=1, status=ff00H
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:01:00,705 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32800] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [0] CommandDataSetType
     (0000,0900) US [65280] Status
     
     10:01:00,705 DEBUG - Dataset:
     (0008,0018) UI [1.113654.5.15.1519] SOPInstanceUID
     (0008,0052) CS [IMAGE] QueryRetrieveLevel
     (0008,0054) AE [DCM4CHEE] RetrieveAETitle
     (0008,0056) CS [ONLINE] InstanceAvailability
     (0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     (0020,000E) UI [1.113654.5.14.1035] SeriesInstanceUID
     
     10:01:00,705 INFO  - OF_MPPS->DCM4CHEE(1) >> 1:C-FIND-RSP[pcid=1, status=ff00H
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:01:00,705 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32800] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [0] CommandDataSetType
     (0000,0900) US [65280] Status
     
     10:01:00,706 DEBUG - Dataset:
     (0008,0018) UI [1.113654.5.15.1511] SOPInstanceUID
     (0008,0052) CS [IMAGE] QueryRetrieveLevel
     (0008,0054) AE [DCM4CHEE] RetrieveAETitle
     (0008,0056) CS [ONLINE] InstanceAvailability
     (0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     (0020,000E) UI [1.113654.5.14.1035] SeriesInstanceUID
     
     10:01:00,706 INFO  - OF_MPPS->DCM4CHEE(1) >> 1:C-FIND-RSP[pcid=1, status=ff00H
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:01:00,706 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32800] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [0] CommandDataSetType
     (0000,0900) US [65280] Status
     
     10:01:00,706 DEBUG - Dataset:
     (0008,0018) UI [1.113654.5.15.1504] SOPInstanceUID
     (0008,0052) CS [IMAGE] QueryRetrieveLevel
     (0008,0054) AE [DCM4CHEE] RetrieveAETitle
     (0008,0056) CS [ONLINE] InstanceAvailability
     (0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     (0020,000E) UI [1.113654.5.14.1035] SeriesInstanceUID
     
     10:01:00,706 INFO  - OF_MPPS->DCM4CHEE(1) >> 1:C-FIND-RSP[pcid=1, status=ff00H
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:01:00,706 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32800] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [0] CommandDataSetType
     (0000,0900) US [65280] Status
     
     10:01:00,706 DEBUG - Dataset:
     (0008,0018) UI [1.113654.5.15.1513] SOPInstanceUID
     (0008,0052) CS [IMAGE] QueryRetrieveLevel
     (0008,0054) AE [DCM4CHEE] RetrieveAETitle
     (0008,0056) CS [ONLINE] InstanceAvailability
     (0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     (0020,000E) UI [1.113654.5.14.1035] SeriesInstanceUID
     
     10:01:00,707 INFO  - OF_MPPS->DCM4CHEE(1) >> 1:C-FIND-RSP[pcid=1, status=ff00H
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:01:00,707 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32800] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [0] CommandDataSetType
     (0000,0900) US [65280] Status
     
     10:01:00,707 DEBUG - Dataset:
     (0008,0018) UI [1.113654.5.15.1507] SOPInstanceUID
     (0008,0052) CS [IMAGE] QueryRetrieveLevel
     (0008,0054) AE [DCM4CHEE] RetrieveAETitle
     (0008,0056) CS [ONLINE] InstanceAvailability
     (0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     (0020,000E) UI [1.113654.5.14.1035] SeriesInstanceUID
     
     10:01:00,707 INFO  - OF_MPPS->DCM4CHEE(1) >> 1:C-FIND-RSP[pcid=1, status=ff00H
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:01:00,707 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32800] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [0] CommandDataSetType
     (0000,0900) US [65280] Status
     
     10:01:00,707 DEBUG - Dataset:
     (0008,0018) UI [1.113654.5.15.1515] SOPInstanceUID
     (0008,0052) CS [IMAGE] QueryRetrieveLevel
     (0008,0054) AE [DCM4CHEE] RetrieveAETitle
     (0008,0056) CS [ONLINE] InstanceAvailability
     (0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     (0020,000E) UI [1.113654.5.14.1035] SeriesInstanceUID
     
     10:01:00,708 INFO  - OF_MPPS->DCM4CHEE(1) >> 1:C-FIND-RSP[pcid=1, status=ff00H
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:01:00,708 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32800] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [0] CommandDataSetType
     (0000,0900) US [65280] Status
     
     10:01:00,708 DEBUG - Dataset:
     (0008,0018) UI [1.113654.5.15.1516] SOPInstanceUID
     (0008,0052) CS [IMAGE] QueryRetrieveLevel
     (0008,0054) AE [DCM4CHEE] RetrieveAETitle
     (0008,0056) CS [ONLINE] InstanceAvailability
     (0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     (0020,000E) UI [1.113654.5.14.1035] SeriesInstanceUID
     
     10:01:00,708 INFO  - OF_MPPS->DCM4CHEE(1) >> 1:C-FIND-RSP[pcid=1, status=ff00H
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:01:00,708 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32800] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [0] CommandDataSetType
     (0000,0900) US [65280] Status
     
     10:01:00,708 DEBUG - Dataset:
     (0008,0018) UI [1.113654.5.15.1518] SOPInstanceUID
     (0008,0052) CS [IMAGE] QueryRetrieveLevel
     (0008,0054) AE [DCM4CHEE] RetrieveAETitle
     (0008,0056) CS [ONLINE] InstanceAvailability
     (0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     (0020,000E) UI [1.113654.5.14.1035] SeriesInstanceUID
     
     10:01:00,708 INFO  - OF_MPPS->DCM4CHEE(1) >> 1:C-FIND-RSP[pcid=1, status=ff00H
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:01:00,708 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32800] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [0] CommandDataSetType
     (0000,0900) US [65280] Status
     
     10:01:00,709 DEBUG - Dataset:
     (0008,0018) UI [1.113654.5.15.1512] SOPInstanceUID
     (0008,0052) CS [IMAGE] QueryRetrieveLevel
     (0008,0054) AE [DCM4CHEE] RetrieveAETitle
     (0008,0056) CS [ONLINE] InstanceAvailability
     (0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     (0020,000E) UI [1.113654.5.14.1035] SeriesInstanceUID
     
     10:01:00,709 INFO  - OF_MPPS->DCM4CHEE(1) >> 1:C-FIND-RSP[pcid=1, status=ff00H
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:01:00,709 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32800] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [0] CommandDataSetType
     (0000,0900) US [65280] Status
     
     10:01:00,709 DEBUG - Dataset:
     (0008,0018) UI [1.113654.5.15.1506] SOPInstanceUID
     (0008,0052) CS [IMAGE] QueryRetrieveLevel
     (0008,0054) AE [DCM4CHEE] RetrieveAETitle
     (0008,0056) CS [ONLINE] InstanceAvailability
     (0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     (0020,000E) UI [1.113654.5.14.1035] SeriesInstanceUID
     
     10:01:00,710 INFO  - OF_MPPS->DCM4CHEE(1) >> 1:C-FIND-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:01:00,710 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32800] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     
     10:01:00,710 INFO  - OF_MPPS->DCM4CHEE(1) << A-RELEASE-RQ
     10:01:00,710 DEBUG - OF_MPPS->DCM4CHEE(1): enter state: Sta7 - Awaiting A-RELEASE-RP PDU
     10:01:00,710 INFO  - OF_MPPS->DCM4CHEE(1) >> A-RELEASE-RP
     10:01:00,710 INFO  - OF_MPPS->DCM4CHEE(1): close Socket[addr=dcm4chee/192.168.2.134,port=11112,localport=59331]
     10:01:00,711 DEBUG - OF_MPPS->DCM4CHEE(1): enter state: Sta1 - Idle
     ```

8. Test [IHE Transaction RAD-12 Patient Update](http://ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#%5B%7B%22num%22%3A357%2C%22gen%22%3A0%7D%2C%7B%22name%22%3A%22XYZ%22%7D%2C88%2C703%2C0%5D)

   - Send sample HL7 ADT^A08 message to the HL7 Receiver of the Archive
     ```
     $ hl7snd -c dcm4chee:2575 ~/dcm4che/etc/testdata/hl7/ADT^A08.hl7 
     10:20:33,476 INFO  - Initiate connection from 0.0.0.0/0.0.0.0:0 to dcm4chee:2575
     10:20:33,480 INFO  - Established connection Socket[addr=dcm4chee/192.168.2.134,port=2575,localport=33181]
     10:20:33,485 INFO  - Socket[addr=dcm4chee/192.168.2.134,port=2575,localport=33181] << MSH|^~\&|MESA_OF|XYZ_RADIOLOGY|MESA_IM|XYZ_IMAGE_MANAGER|||ADT^A08|103132|P|2.3.1||||||||
     10:20:33,485 DEBUG - Socket[addr=dcm4chee/192.168.2.134,port=2575,localport=33181] << MSH|^~\&|MESA_OF|XYZ_RADIOLOGY|MESA_IM|XYZ_IMAGE_MANAGER|||ADT^A08|103132|P|2.3.1||||||||
     EVN||200007011800||||200007011800
     PID|||583295^^^ADT1||SILVERHEELS^JAY||19000102|M||WH|7324 CLAYTON RD^^ST. LOUIS^MO^63130|||||||20983295|||||||||||||||||||||
     PV1||E||||||5101^NELL^FREDERICK^P^^DR|||||||||||V103-1^^^ADT1|||||||||||||||||||||||||200007010800|||||||V|
     
     10:20:33,587 INFO  - Socket[addr=dcm4chee/192.168.2.134,port=2575,localport=33181] >> MSH|^~\&|MESA_IM|XYZ_IMAGE_MANAGER|MESA_OF|XYZ_RADIOLOGY|20170717102033.587||ACK^A08^ACK|624649101|P|2.3.1||||||||
     10:20:33,587 DEBUG - Socket[addr=dcm4chee/192.168.2.134,port=2575,localport=33181] >> MSH|^~\&|MESA_IM|XYZ_IMAGE_MANAGER|MESA_OF|XYZ_RADIOLOGY|20170717102033.587||ACK^A08^ACK|624649101|P|2.3.1||||||||
     MSA|AA|103132|
     
     10:20:33,587 INFO  - Close connection Socket[addr=dcm4chee/192.168.2.134,port=2575,localport=33181]

     ```

   - Verify in the Archive UI that the Patient name for the Study changed:
     [[/images/created-mwlitem.png|updated-patient.png]]

9. Test [IHE Transaction RAD-15 Retrieve Images]()

   - Query Archive for Study by Accession Number:
     ```
     $ findscu -b WORKSTATION -c DCM4CHEE@dcm4chee:11112 -mAccessionNumber=MOF5026 -- ~/dcm4che/etc/findscu/study.xml 
     10:45:16,418 INFO  - Initiate connection from 0.0.0.0/0.0.0.0:0 to dcm4chee:11112
     10:45:16,422 INFO  - Established connection Socket[addr=dcm4chee/192.168.2.134,port=11112,localport=39240]
     10:45:16,428 DEBUG - /192.168.2.134:39240->dcm4chee/192.168.2.134:11112(1): enter state: Sta4 - Awaiting transport connection opening to complete
     10:45:16,428 INFO  - WORKSTATION->DCM4CHEE(1) << A-ASSOCIATE-RQ
     10:45:16,433 DEBUG - A-ASSOCIATE-RQ[
       calledAET: DCM4CHEE
       callingAET: WORKSTATION
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         as: 1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
         ts: 1.2.840.10008.1.2.1 - Explicit VR Little Endian
         ts: 1.2.840.10008.1.2.2 - Explicit VR Big Endian (Retired)
       ]
     ]
     10:45:16,433 DEBUG - WORKSTATION->DCM4CHEE(1): enter state: Sta5 - Awaiting A-ASSOCIATE-AC or A-ASSOCIATE-RJ PDU
     10:45:16,435 INFO  - WORKSTATION->DCM4CHEE(1) >> A-ASSOCIATE-AC
     10:45:16,435 DEBUG - A-ASSOCIATE-AC[
       calledAET: DCM4CHEE
       callingAET: WORKSTATION
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         result: 0 - acceptance
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
     ]
     10:45:16,435 DEBUG - WORKSTATION->DCM4CHEE(1): enter state: Sta6 - Association established and ready for data transfer
     10:45:16,459 INFO  - WORKSTATION->DCM4CHEE(1) << 1:C-FIND-RQ[pcid=1, prior=0
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:45:16,475 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32] CommandField
     (0000,0110) US [1] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     
     10:45:16,475 DEBUG - Dataset:
     (0008,0005) CS [] SpecificCharacterSet
     (0008,0020) DA [] StudyDate
     (0008,0030) TM [] StudyTime
     (0008,0050) SH [MOF5026] AccessionNumber
     (0008,0052) CS [STUDY] QueryRetrieveLevel
     (0008,0061) CS [] ModalitiesInStudy
     (0008,0090) PN [] ReferringPhysicianName
     (0010,0010) PN [] PatientName
     (0010,0020) LO [] PatientID
     (0010,0021) LO [] IssuerOfPatientID
     (0010,0030) DA [] PatientBirthDate
     (0010,0040) CS [] PatientSex
     (0020,000D) UI [] StudyInstanceUID
     (0020,0010) SH [] StudyID
     (0020,1206) IS [] NumberOfStudyRelatedSeries
     (0020,1208) IS [] NumberOfStudyRelatedInstances
     
     10:45:16,518 INFO  - WORKSTATION->DCM4CHEE(1) >> 1:C-FIND-RSP[pcid=1, status=ff00H
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:45:16,518 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32800] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [0] CommandDataSetType
     (0000,0900) US [65280] Status
     
     10:45:16,519 DEBUG - Dataset:
     (0008,0005) CS [ISO_IR 100] SpecificCharacterSet
     (0008,0020) DA [20170716] StudyDate
     (0008,0030) TM [154736] StudyTime
     (0008,0050) SH [MOF5026] AccessionNumber
     (0008,0052) CS [STUDY] QueryRetrieveLevel
     (0008,0054) AE [DCM4CHEE] RetrieveAETitle
     (0008,0056) CS [ONLINE] InstanceAvailability
     (0008,0061) CS [MR] ModalitiesInStudy
     (0008,0090) PN [NELL^FREDERICK^P^DR^] ReferringPhysicianName
     (0010,0010) PN [SILVERHEELS^JAY] PatientName
     (0010,0020) LO [583295] PatientID
     (0010,0021) LO [ADT1] IssuerOfPatientID
     (0010,0030) DA [19000102] PatientBirthDate
     (0010,0040) CS [M] PatientSex
     (0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     (0020,0010) SH [RP1026] StudyID
     (0020,1206) IS [1] NumberOfStudyRelatedSeries
     (0020,1208) IS [16] NumberOfStudyRelatedInstances
     
     10:45:16,520 INFO  - WORKSTATION->DCM4CHEE(1) >> 1:C-FIND-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.5.1.4.1.2.2.1 - Study Root Query/Retrieve Information Model - FIND
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     10:45:16,520 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.1] AffectedSOPClassUID
     (0000,0100) US [32800] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     
     10:45:16,520 INFO  - WORKSTATION->DCM4CHEE(1) << A-RELEASE-RQ
     10:45:16,520 DEBUG - WORKSTATION->DCM4CHEE(1): enter state: Sta7 - Awaiting A-RELEASE-RP PDU
     10:45:16,521 INFO  - WORKSTATION->DCM4CHEE(1) >> A-RELEASE-RP
     10:45:16,521 INFO  - WORKSTATION->DCM4CHEE(1): close Socket[addr=dcm4chee/192.168.2.134,port=11112,localport=39240]
     10:45:16,521 DEBUG - WORKSTATION->DCM4CHEE(1): enter state: Sta1 - Idle
     ```

10. Test [IHE Transaction RAD-17 Retrieve Images](http://ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_TF_Vol2.pdf#%5B%7B%22num%22%3A435%2C%22gen%22%3A0%7D%2C%7B%22name%22%3A%22XYZ%22%7D%2C88%2C703%2C0%5D)

   - Retrieve Study from Archive to WORKSTATION:
     ```
     $ movescu -b WORKSTATION -c DCM4CHEE@dcm4chee:11112 -mStudyInstanceUID=1.113654.3.13.1026 --dest WORKSTATION
     11:00:17,320 INFO  - Initiate connection from 0.0.0.0/0.0.0.0:0 to dcm4chee:11112
     11:00:17,324 INFO  - Established connection Socket[addr=dcm4chee/192.168.2.134,port=11112,localport=51784]
     11:00:17,331 DEBUG - /192.168.2.134:51784->dcm4chee/192.168.2.134:11112(1): enter state: Sta4 - Awaiting transport connection opening to complete
     11:00:17,332 INFO  - WORKSTATION->DCM4CHEE(1) << A-ASSOCIATE-RQ
     11:00:17,337 DEBUG - A-ASSOCIATE-RQ[
       calledAET: DCM4CHEE
       callingAET: WORKSTATION
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         as: 1.2.840.10008.5.1.4.1.2.2.2 - Study Root Query/Retrieve Information Model - MOVE
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
         ts: 1.2.840.10008.1.2.1 - Explicit VR Little Endian
         ts: 1.2.840.10008.1.2.2 - Explicit VR Big Endian (Retired)
       ]
     ]
     11:00:17,337 DEBUG - WORKSTATION->DCM4CHEE(1): enter state: Sta5 - Awaiting A-ASSOCIATE-AC or A-ASSOCIATE-RJ PDU
     11:00:17,340 INFO  - WORKSTATION->DCM4CHEE(1) >> A-ASSOCIATE-AC
     11:00:17,340 DEBUG - A-ASSOCIATE-AC[
       calledAET: DCM4CHEE
       callingAET: WORKSTATION
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         result: 0 - acceptance
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
     ]
     11:00:17,340 DEBUG - WORKSTATION->DCM4CHEE(1): enter state: Sta6 - Association established and ready for data transfer
     11:00:17,342 INFO  - WORKSTATION->DCM4CHEE(1) << 1:C-MOVE-RQ[pcid=1, prior=0
       cuid=1.2.840.10008.5.1.4.1.2.2.2 - Study Root Query/Retrieve Information Model - MOVE
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:00:17,358 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.2] AffectedSOPClassUID
     (0000,0100) US [33] CommandField
     (0000,0110) US [1] MessageID
     (0000,0600) AE [WORKSTATION] MoveDestination
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     
     11:00:17,358 DEBUG - Dataset:
     (0008,0052) CS [STUDY] QueryRetrieveLevel
     (0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     
     11:00:17,470 INFO  - WORKSTATION->DCM4CHEE(1) >> 1:C-MOVE-RSP[pcid=1, remaining=16, completed=0, failed=0, warning=0, status=ff00H
       cuid=1.2.840.10008.5.1.4.1.2.2.2 - Study Root Query/Retrieve Information Model - MOVE
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:00:17,470 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.2] AffectedSOPClassUID
     (0000,0100) US [32801] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [65280] Status
     (0000,1020) US [16] NumberOfRemainingSuboperations
     (0000,1021) US [0] NumberOfCompletedSuboperations
     (0000,1022) US [0] NumberOfFailedSuboperations
     (0000,1023) US [0] NumberOfWarningSuboperations
     
     11:00:17,471 INFO  - WORKSTATION->DCM4CHEE(1) >> 1:C-MOVE-RSP[pcid=1, completed=0, failed=16, warning=0, status=a702H
       cuid=1.2.840.10008.5.1.4.1.2.2.2 - Study Root Query/Retrieve Information Model - MOVE
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:00:17,471 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.2] AffectedSOPClassUID
     (0000,0100) US [32801] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [0] CommandDataSetType
     (0000,0900) US [42754] Status
     (0000,1021) US [0] NumberOfCompletedSuboperations
     (0000,1022) US [16] NumberOfFailedSuboperations
     (0000,1023) US [0] NumberOfWarningSuboperations
     
     11:00:17,471 DEBUG - Dataset:
     (0008,0058) UI [1.113654.5.15.1514\1.113654.5.15.1517\1.113654.5.15.1510\1.113
     
     11:00:17,471 INFO  - WORKSTATION->DCM4CHEE(1) << A-RELEASE-RQ
     11:00:17,471 DEBUG - WORKSTATION->DCM4CHEE(1): enter state: Sta7 - Awaiting A-RELEASE-RP PDU
     11:00:17,472 INFO  - WORKSTATION->DCM4CHEE(1) >> A-RELEASE-RP
     11:00:17,472 INFO  - WORKSTATION->DCM4CHEE(1): close Socket[addr=dcm4chee/192.168.2.134,port=11112,localport=51784]
     11:00:17,472 DEBUG - WORKSTATION->DCM4CHEE(1): enter state: Sta1 - Idle
     gunter@gunter-nb:~/work/j4care/docker/docker-compose$ movescu -b WORKSTATION -c DCM4CHEE@dcm4chee:11112 -mStudyInstanceUID=1.113654.3.13.1026 --dest WORKSTATION
     11:06:16,850 INFO  - Initiate connection from 0.0.0.0/0.0.0.0:0 to dcm4chee:11112
     11:06:16,854 INFO  - Established connection Socket[addr=dcm4chee/192.168.2.134,port=11112,localport=35438]
     11:06:16,861 DEBUG - /192.168.2.134:35438->dcm4chee/192.168.2.134:11112(1): enter state: Sta4 - Awaiting transport connection opening to complete
     11:06:16,861 INFO  - WORKSTATION->DCM4CHEE(1) << A-ASSOCIATE-RQ
     11:06:16,867 DEBUG - A-ASSOCIATE-RQ[
       calledAET: DCM4CHEE
       callingAET: WORKSTATION
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         as: 1.2.840.10008.5.1.4.1.2.2.2 - Study Root Query/Retrieve Information Model - MOVE
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
         ts: 1.2.840.10008.1.2.1 - Explicit VR Little Endian
         ts: 1.2.840.10008.1.2.2 - Explicit VR Big Endian (Retired)
       ]
     ]
     11:06:16,867 DEBUG - WORKSTATION->DCM4CHEE(1): enter state: Sta5 - Awaiting A-ASSOCIATE-AC or A-ASSOCIATE-RJ PDU
     11:06:16,869 INFO  - WORKSTATION->DCM4CHEE(1) >> A-ASSOCIATE-AC
     11:06:16,869 DEBUG - A-ASSOCIATE-AC[
       calledAET: DCM4CHEE
       callingAET: WORKSTATION
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         result: 0 - acceptance
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
     ]
     11:06:16,869 DEBUG - WORKSTATION->DCM4CHEE(1): enter state: Sta6 - Association established and ready for data transfer
     11:06:16,872 INFO  - WORKSTATION->DCM4CHEE(1) << 1:C-MOVE-RQ[pcid=1, prior=0
       cuid=1.2.840.10008.5.1.4.1.2.2.2 - Study Root Query/Retrieve Information Model - MOVE
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:16,889 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.2] AffectedSOPClassUID
     (0000,0100) US [33] CommandField
     (0000,0110) US [1] MessageID
     (0000,0600) AE [WORKSTATION] MoveDestination
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     
     11:06:16,889 DEBUG - Dataset:
     (0008,0052) CS [STUDY] QueryRetrieveLevel
     (0020,000D) UI [1.113654.3.13.1026] StudyInstanceUID
     
     11:06:16,953 INFO  - WORKSTATION->DCM4CHEE(1) >> 1:C-MOVE-RSP[pcid=1, remaining=16, completed=0, failed=0, warning=0, status=ff00H
       cuid=1.2.840.10008.5.1.4.1.2.2.2 - Study Root Query/Retrieve Information Model - MOVE
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:16,953 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.2] AffectedSOPClassUID
     (0000,0100) US [32801] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [65280] Status
     (0000,1020) US [16] NumberOfRemainingSuboperations
     (0000,1021) US [0] NumberOfCompletedSuboperations
     (0000,1022) US [0] NumberOfFailedSuboperations
     (0000,1023) US [0] NumberOfWarningSuboperations
     
     11:06:17,018 INFO  - WORKSTATION->DCM4CHEE(1) >> 1:C-MOVE-RSP[pcid=1, completed=16, failed=0, warning=0, status=0H
       cuid=1.2.840.10008.5.1.4.1.2.2.2 - Study Root Query/Retrieve Information Model - MOVE
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,018 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.2.2.2] AffectedSOPClassUID
     (0000,0100) US [32801] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1021) US [16] NumberOfCompletedSuboperations
     (0000,1022) US [0] NumberOfFailedSuboperations
     (0000,1023) US [0] NumberOfWarningSuboperations
     
     11:06:17,018 INFO  - WORKSTATION->DCM4CHEE(1) << A-RELEASE-RQ
     11:06:17,018 DEBUG - WORKSTATION->DCM4CHEE(1): enter state: Sta7 - Awaiting A-RELEASE-RP PDU
     11:06:17,018 INFO  - WORKSTATION->DCM4CHEE(1) >> A-RELEASE-RP
     11:06:17,019 INFO  - WORKSTATION->DCM4CHEE(1): close Socket[addr=dcm4chee/192.168.2.134,port=11112,localport=35438]
     11:06:17,019 DEBUG - WORKSTATION->DCM4CHEE(1): enter state: Sta1 - Idle
     ```

   - Verify if the Archive sent the images to the started _storescp_ instance
     ```
     $ storescp -b WORKSTATION:13104
     :
     11:06:16,902 INFO  - Accept connection Socket[addr=/172.20.0.7,port=53443,localport=13104]
     11:06:16,912 DEBUG - /192.168.2.143:13104<-/172.20.0.7:53443(1): enter state: Sta2 - Transport connection open
     11:06:16,916 INFO  - WORKSTATION<-DCM4CHEE(1) >> A-ASSOCIATE-RQ
     11:06:16,917 DEBUG - A-ASSOCIATE-RQ[
       calledAET: WORKSTATION
       callingAET: DCM4CHEE
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         as: 1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
       PresentationContext[id: 3
         as: 1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
         ts: 1.2.840.10008.1.2.1 - Explicit VR Little Endian
       ]
     ]
     11:06:16,917 DEBUG - WORKSTATION<-DCM4CHEE(1): enter state: Sta3 - Awaiting local A-ASSOCIATE response primitive
     11:06:16,917 INFO  - WORKSTATION<-DCM4CHEE(1) << A-ASSOCIATE-AC
     11:06:16,917 DEBUG - A-ASSOCIATE-AC[
       calledAET: WORKSTATION
       callingAET: DCM4CHEE
       applicationContext: 1.2.840.10008.3.1.1.1 - DICOM Application Context Name
       implClassUID: 1.2.40.0.13.1.3
       implVersionName: dcm4che-dcm4chee
       maxPDULength: 16378
       maxOpsInvoked/maxOpsPerformed: 0/0
       PresentationContext[id: 1
         result: 0 - acceptance
         ts: 1.2.840.10008.1.2 - Implicit VR Little Endian
       ]
       PresentationContext[id: 3
         result: 0 - acceptance
         ts: 1.2.840.10008.1.2.1 - Explicit VR Little Endian
       ]
     ]
     11:06:16,917 DEBUG - WORKSTATION<-DCM4CHEE(1): enter state: Sta6 - Association established and ready for data transfer
     11:06:16,977 INFO  - WORKSTATION<-DCM4CHEE(1) >> 1:C-STORE-RQ[pcid=1, prior=0
       orig=WORKSTATION >> 1:C-MOVE-RQ
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1514 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:16,992 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [1] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1514] AffectedSOPInstanceUID
     (0000,1030) AE [WORKSTATION] MoveOriginatorApplicationEntityTitle
     (0000,1031) US [1] MoveOriginatorMessageID
     
     11:06:16,993 INFO  - WORKSTATION<-DCM4CHEE(1): M-WRITE ./1.113654.5.15.1514.part
     11:06:16,994 INFO  - WORKSTATION<-DCM4CHEE(1): M-RENAME ./1.113654.5.15.1514.part to ./1.113654.5.15.1514
     11:06:16,995 INFO  - WORKSTATION<-DCM4CHEE(1) << 1:C-STORE-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1514 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:16,995 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [1] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1514] AffectedSOPInstanceUID
     
     11:06:16,995 INFO  - WORKSTATION<-DCM4CHEE(1) >> 2:C-STORE-RQ[pcid=1, prior=0
       orig=WORKSTATION >> 1:C-MOVE-RQ
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1517 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:16,996 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [2] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1517] AffectedSOPInstanceUID
     (0000,1030) AE [WORKSTATION] MoveOriginatorApplicationEntityTitle
     (0000,1031) US [1] MoveOriginatorMessageID
     
     11:06:16,996 INFO  - WORKSTATION<-DCM4CHEE(1): M-WRITE ./1.113654.5.15.1517.part
     11:06:16,996 INFO  - WORKSTATION<-DCM4CHEE(1): M-RENAME ./1.113654.5.15.1517.part to ./1.113654.5.15.1517
     11:06:16,997 INFO  - WORKSTATION<-DCM4CHEE(1) << 2:C-STORE-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1517 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:16,997 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [2] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1517] AffectedSOPInstanceUID
     
     11:06:16,997 INFO  - WORKSTATION<-DCM4CHEE(1) >> 3:C-STORE-RQ[pcid=1, prior=0
       orig=WORKSTATION >> 1:C-MOVE-RQ
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1510 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:16,997 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [3] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1510] AffectedSOPInstanceUID
     (0000,1030) AE [WORKSTATION] MoveOriginatorApplicationEntityTitle
     (0000,1031) US [1] MoveOriginatorMessageID
     
     11:06:16,997 INFO  - WORKSTATION<-DCM4CHEE(1): M-WRITE ./1.113654.5.15.1510.part
     11:06:16,998 INFO  - WORKSTATION<-DCM4CHEE(1): M-RENAME ./1.113654.5.15.1510.part to ./1.113654.5.15.1510
     11:06:16,998 INFO  - WORKSTATION<-DCM4CHEE(1) << 3:C-STORE-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1510 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:16,998 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [3] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1510] AffectedSOPInstanceUID
     
     11:06:16,998 INFO  - WORKSTATION<-DCM4CHEE(1) >> 4:C-STORE-RQ[pcid=1, prior=0
       orig=WORKSTATION >> 1:C-MOVE-RQ
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1505 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:16,999 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [4] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1505] AffectedSOPInstanceUID
     (0000,1030) AE [WORKSTATION] MoveOriginatorApplicationEntityTitle
     (0000,1031) US [1] MoveOriginatorMessageID
     
     11:06:16,999 INFO  - WORKSTATION<-DCM4CHEE(1): M-WRITE ./1.113654.5.15.1505.part
     11:06:16,999 INFO  - WORKSTATION<-DCM4CHEE(1): M-RENAME ./1.113654.5.15.1505.part to ./1.113654.5.15.1505
     11:06:16,999 INFO  - WORKSTATION<-DCM4CHEE(1) << 4:C-STORE-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1505 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:16,999 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [4] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1505] AffectedSOPInstanceUID
     
     11:06:17,000 INFO  - WORKSTATION<-DCM4CHEE(1) >> 5:C-STORE-RQ[pcid=1, prior=0
       orig=WORKSTATION >> 1:C-MOVE-RQ
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1509 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,000 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [5] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1509] AffectedSOPInstanceUID
     (0000,1030) AE [WORKSTATION] MoveOriginatorApplicationEntityTitle
     (0000,1031) US [1] MoveOriginatorMessageID
     
     11:06:17,000 INFO  - WORKSTATION<-DCM4CHEE(1): M-WRITE ./1.113654.5.15.1509.part
     11:06:17,000 INFO  - WORKSTATION<-DCM4CHEE(1): M-RENAME ./1.113654.5.15.1509.part to ./1.113654.5.15.1509
     11:06:17,000 INFO  - WORKSTATION<-DCM4CHEE(1) << 5:C-STORE-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1509 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,000 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [5] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1509] AffectedSOPInstanceUID
     
     11:06:17,001 INFO  - WORKSTATION<-DCM4CHEE(1) >> 6:C-STORE-RQ[pcid=1, prior=0
       orig=WORKSTATION >> 1:C-MOVE-RQ
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1508 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,001 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [6] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1508] AffectedSOPInstanceUID
     (0000,1030) AE [WORKSTATION] MoveOriginatorApplicationEntityTitle
     (0000,1031) US [1] MoveOriginatorMessageID
     
     11:06:17,001 INFO  - WORKSTATION<-DCM4CHEE(1): M-WRITE ./1.113654.5.15.1508.part
     11:06:17,002 INFO  - WORKSTATION<-DCM4CHEE(1): M-RENAME ./1.113654.5.15.1508.part to ./1.113654.5.15.1508
     11:06:17,002 INFO  - WORKSTATION<-DCM4CHEE(1) << 6:C-STORE-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1508 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,002 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [6] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1508] AffectedSOPInstanceUID
     
     11:06:17,002 INFO  - WORKSTATION<-DCM4CHEE(1) >> 7:C-STORE-RQ[pcid=1, prior=0
       orig=WORKSTATION >> 1:C-MOVE-RQ
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1519 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,002 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [7] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1519] AffectedSOPInstanceUID
     (0000,1030) AE [WORKSTATION] MoveOriginatorApplicationEntityTitle
     (0000,1031) US [1] MoveOriginatorMessageID
     
     11:06:17,003 INFO  - WORKSTATION<-DCM4CHEE(1): M-WRITE ./1.113654.5.15.1519.part
     11:06:17,003 INFO  - WORKSTATION<-DCM4CHEE(1): M-RENAME ./1.113654.5.15.1519.part to ./1.113654.5.15.1519
     11:06:17,003 INFO  - WORKSTATION<-DCM4CHEE(1) << 7:C-STORE-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1519 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,003 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [7] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1519] AffectedSOPInstanceUID
     
     11:06:17,004 INFO  - WORKSTATION<-DCM4CHEE(1) >> 8:C-STORE-RQ[pcid=1, prior=0
       orig=WORKSTATION >> 1:C-MOVE-RQ
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1511 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,004 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [8] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1511] AffectedSOPInstanceUID
     (0000,1030) AE [WORKSTATION] MoveOriginatorApplicationEntityTitle
     (0000,1031) US [1] MoveOriginatorMessageID
     
     11:06:17,004 INFO  - WORKSTATION<-DCM4CHEE(1): M-WRITE ./1.113654.5.15.1511.part
     11:06:17,004 INFO  - WORKSTATION<-DCM4CHEE(1): M-RENAME ./1.113654.5.15.1511.part to ./1.113654.5.15.1511
     11:06:17,004 INFO  - WORKSTATION<-DCM4CHEE(1) << 8:C-STORE-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1511 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,005 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [8] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1511] AffectedSOPInstanceUID
     
     11:06:17,005 INFO  - WORKSTATION<-DCM4CHEE(1) >> 9:C-STORE-RQ[pcid=1, prior=0
       orig=WORKSTATION >> 1:C-MOVE-RQ
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1504 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,005 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [9] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1504] AffectedSOPInstanceUID
     (0000,1030) AE [WORKSTATION] MoveOriginatorApplicationEntityTitle
     (0000,1031) US [1] MoveOriginatorMessageID
     
     11:06:17,005 INFO  - WORKSTATION<-DCM4CHEE(1): M-WRITE ./1.113654.5.15.1504.part
     11:06:17,006 INFO  - WORKSTATION<-DCM4CHEE(1): M-RENAME ./1.113654.5.15.1504.part to ./1.113654.5.15.1504
     11:06:17,006 INFO  - WORKSTATION<-DCM4CHEE(1) << 9:C-STORE-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1504 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,006 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [9] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1504] AffectedSOPInstanceUID
     
     11:06:17,006 INFO  - WORKSTATION<-DCM4CHEE(1) >> 10:C-STORE-RQ[pcid=1, prior=0
       orig=WORKSTATION >> 1:C-MOVE-RQ
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1513 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,006 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [10] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1513] AffectedSOPInstanceUID
     (0000,1030) AE [WORKSTATION] MoveOriginatorApplicationEntityTitle
     (0000,1031) US [1] MoveOriginatorMessageID
     
     11:06:17,006 INFO  - WORKSTATION<-DCM4CHEE(1): M-WRITE ./1.113654.5.15.1513.part
     11:06:17,007 INFO  - WORKSTATION<-DCM4CHEE(1): M-RENAME ./1.113654.5.15.1513.part to ./1.113654.5.15.1513
     11:06:17,007 INFO  - WORKSTATION<-DCM4CHEE(1) << 10:C-STORE-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1513 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,007 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [10] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1513] AffectedSOPInstanceUID
     
     11:06:17,007 INFO  - WORKSTATION<-DCM4CHEE(1) >> 11:C-STORE-RQ[pcid=1, prior=0
       orig=WORKSTATION >> 1:C-MOVE-RQ
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1507 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,007 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [11] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1507] AffectedSOPInstanceUID
     (0000,1030) AE [WORKSTATION] MoveOriginatorApplicationEntityTitle
     (0000,1031) US [1] MoveOriginatorMessageID
     
     11:06:17,008 INFO  - WORKSTATION<-DCM4CHEE(1): M-WRITE ./1.113654.5.15.1507.part
     11:06:17,008 INFO  - WORKSTATION<-DCM4CHEE(1): M-RENAME ./1.113654.5.15.1507.part to ./1.113654.5.15.1507
     11:06:17,008 INFO  - WORKSTATION<-DCM4CHEE(1) << 11:C-STORE-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1507 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,008 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [11] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1507] AffectedSOPInstanceUID
     
     11:06:17,009 INFO  - WORKSTATION<-DCM4CHEE(1) >> 12:C-STORE-RQ[pcid=1, prior=0
       orig=WORKSTATION >> 1:C-MOVE-RQ
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1515 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,009 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [12] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1515] AffectedSOPInstanceUID
     (0000,1030) AE [WORKSTATION] MoveOriginatorApplicationEntityTitle
     (0000,1031) US [1] MoveOriginatorMessageID
     
     11:06:17,009 INFO  - WORKSTATION<-DCM4CHEE(1): M-WRITE ./1.113654.5.15.1515.part
     11:06:17,010 INFO  - WORKSTATION<-DCM4CHEE(1): M-RENAME ./1.113654.5.15.1515.part to ./1.113654.5.15.1515
     11:06:17,010 INFO  - WORKSTATION<-DCM4CHEE(1) << 12:C-STORE-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1515 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,010 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [12] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1515] AffectedSOPInstanceUID
     
     11:06:17,011 INFO  - WORKSTATION<-DCM4CHEE(1) >> 13:C-STORE-RQ[pcid=1, prior=0
       orig=WORKSTATION >> 1:C-MOVE-RQ
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1516 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,011 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [13] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1516] AffectedSOPInstanceUID
     (0000,1030) AE [WORKSTATION] MoveOriginatorApplicationEntityTitle
     (0000,1031) US [1] MoveOriginatorMessageID
     
     11:06:17,011 INFO  - WORKSTATION<-DCM4CHEE(1): M-WRITE ./1.113654.5.15.1516.part
     11:06:17,012 INFO  - WORKSTATION<-DCM4CHEE(1): M-RENAME ./1.113654.5.15.1516.part to ./1.113654.5.15.1516
     11:06:17,012 INFO  - WORKSTATION<-DCM4CHEE(1) << 13:C-STORE-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1516 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,012 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [13] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1516] AffectedSOPInstanceUID
     
     11:06:17,013 INFO  - WORKSTATION<-DCM4CHEE(1) >> 14:C-STORE-RQ[pcid=1, prior=0
       orig=WORKSTATION >> 1:C-MOVE-RQ
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1518 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,013 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [14] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1518] AffectedSOPInstanceUID
     (0000,1030) AE [WORKSTATION] MoveOriginatorApplicationEntityTitle
     (0000,1031) US [1] MoveOriginatorMessageID
     
     11:06:17,013 INFO  - WORKSTATION<-DCM4CHEE(1): M-WRITE ./1.113654.5.15.1518.part
     11:06:17,014 INFO  - WORKSTATION<-DCM4CHEE(1): M-RENAME ./1.113654.5.15.1518.part to ./1.113654.5.15.1518
     11:06:17,014 INFO  - WORKSTATION<-DCM4CHEE(1) << 14:C-STORE-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1518 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,014 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [14] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1518] AffectedSOPInstanceUID
     
     11:06:17,014 INFO  - WORKSTATION<-DCM4CHEE(1) >> 15:C-STORE-RQ[pcid=1, prior=0
       orig=WORKSTATION >> 1:C-MOVE-RQ
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1512 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,014 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [15] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1512] AffectedSOPInstanceUID
     (0000,1030) AE [WORKSTATION] MoveOriginatorApplicationEntityTitle
     (0000,1031) US [1] MoveOriginatorMessageID
     
     11:06:17,014 INFO  - WORKSTATION<-DCM4CHEE(1): M-WRITE ./1.113654.5.15.1512.part
     11:06:17,015 INFO  - WORKSTATION<-DCM4CHEE(1): M-RENAME ./1.113654.5.15.1512.part to ./1.113654.5.15.1512
     11:06:17,015 INFO  - WORKSTATION<-DCM4CHEE(1) << 15:C-STORE-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1512 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,015 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [15] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1512] AffectedSOPInstanceUID
     
     11:06:17,015 INFO  - WORKSTATION<-DCM4CHEE(1) >> 16:C-STORE-RQ[pcid=1, prior=0
       orig=WORKSTATION >> 1:C-MOVE-RQ
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1506 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,015 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [1] CommandField
     (0000,0110) US [16] MessageID
     (0000,0700) US [0] Priority
     (0000,0800) US [0] CommandDataSetType
     (0000,1000) UI [1.113654.5.15.1506] AffectedSOPInstanceUID
     (0000,1030) AE [WORKSTATION] MoveOriginatorApplicationEntityTitle
     (0000,1031) US [1] MoveOriginatorMessageID
     
     11:06:17,015 INFO  - WORKSTATION<-DCM4CHEE(1): M-WRITE ./1.113654.5.15.1506.part
     11:06:17,016 INFO  - WORKSTATION<-DCM4CHEE(1): M-RENAME ./1.113654.5.15.1506.part to ./1.113654.5.15.1506
     11:06:17,016 INFO  - WORKSTATION<-DCM4CHEE(1) << 16:C-STORE-RSP[pcid=1, status=0H
       cuid=1.2.840.10008.5.1.4.1.1.4 - MR Image Storage
       iuid=1.113654.5.15.1506 - ?
       tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
     11:06:17,016 DEBUG - Command:
     (0000,0002) UI [1.2.840.10008.5.1.4.1.1.4] AffectedSOPClassUID
     (0000,0100) US [32769] CommandField
     (0000,0120) US [16] MessageIDBeingRespondedTo
     (0000,0800) US [257] CommandDataSetType
     (0000,0900) US [0] Status
     (0000,1000) UI [1.113654.5.15.1506] AffectedSOPInstanceUID
     
     11:06:17,017 INFO  - WORKSTATION<-DCM4CHEE(1) >> A-RELEASE-RQ
     11:06:17,017 DEBUG - WORKSTATION<-DCM4CHEE(1): enter state: Sta8 - Awaiting local A-RELEASE response primitive
     11:06:17,017 INFO  - WORKSTATION<-DCM4CHEE(1) << A-RELEASE-RP
     11:06:17,017 DEBUG - WORKSTATION<-DCM4CHEE(1): enter state: Sta13 - Awaiting Transport Connection Close Indication
     11:06:17,069 INFO  - WORKSTATION<-DCM4CHEE(1): close Socket[addr=/172.20.0.7,port=53443,localport=13104]
     11:06:17,070 DEBUG - WORKSTATION<-DCM4CHEE(1): enter state: Sta1 - Idle
     ```
