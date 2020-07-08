## Tests & Verification

- Reject a study containing `Referenced Performed Procedure Step Sequence` completely using rejection note code reason 
`Incorrect Modality Worklist Entry` by one of the following ways : 
  - UI `Navigation page -> Studies tab` 
  - Store a KOS object referencing the rejected instances to the archive : 
    - Create a KOS object with [mkkos tool](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-mkkos/README.md) 
  using `Document Title` as `DCM-113038` (i.e. for `Incorrect Modality Worklist Entry`)
  
            mkkos --title DCM-113038 -o studyWithPPSTotalRejectIncorrectMWL /path-to-study 
    - Store this KOS object to the archive using [storescu tool](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescu/README.md)
  
            storescu -c DCM4CHEE@localhost:11112 studyWithPPSTotalRejectIncorrectMWL
- The number of `Referenced SOP Instance UID` and their value in the `Current Requested Procedure Evidence Sequence -> 
Referenced Series Sequence -> Referenced SOP Sequence` in the created KOS object should match with the values of 
`Referenced SOP Instance UID` in the `Referenced Series Sequence -> Referenced SOP Sequence` of IAN's dataset. 
- If rejection was done using UI, then number of instances in the study, and their SOP Instance ID values shall match with the values of 
`Referenced SOP Instance UID` in the `Referenced Series Sequence -> Referenced SOP Sequence` of IAN's dataset.
- The `Instance Availability` values for all the referenced instances shall be `UNAVAILABLE`.
- The IAN dataset shall also contain `Referenced Performed Procedure Step Sequence` with an item containing MPPS UID of 
the referenced rejected instances. This value shall match with the value received in the `Referenced Performed Procedure 
Step Sequence` in the original object's dataset.

Sample [dcmdump](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-dcmdump/README.md) of 
- KOS object

    ````
    0: [0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\
    132: (0002,0000) UL #4 [178] FileMetaInformationGroupLength
    144: (0002,0001) OB #2 [0\1] FileMetaInformationVersion
    158: (0002,0002) UI #30 [1.2.840.10008.5.1.4.1.1.88.59] MediaStorageSOPClassUI
    196: (0002,0003) UI #44 [2.25.123062153975208894803159971904052564681] MediaSt
    248: (0002,0010) UI #20 [1.2.840.10008.1.2.1] TransferSyntaxUID
    276: (0002,0012) UI #16 [1.2.40.0.13.1.3] ImplementationClassUID
    300: (0002,0013) SH #14 [dcm4che-5.22.4] ImplementationVersionName
    322: (0008,0016) UI #30 [1.2.840.10008.5.1.4.1.1.88.59] SOPClassUID
    360: (0008,0018) UI #44 [2.25.123062153975208894803159971904052564681] SOPInst
    412: (0008,0020) DA #8 [19950126] StudyDate
    428: (0008,0023) DA #8 [20200708] ContentDate
    444: (0008,0030) TM #10 [094200.000] StudyTime
    462: (0008,0033) TM #10 [111534.275] ContentTime
    480: (0008,0050) SH #8 [PIKR0003] AccessionNumber
    496: (0008,0060) CS #2 [KO] Modality
    506: (0008,0090) PN #0 [] ReferringPhysicianName
    514: (0008,1111) SQ #0 ReferencedPerformedProcedureStepSequence
    526: (0010,0010) PN #12 [SMITH^HAROLD] PatientName
    546: (0010,0020) LO #10 [PIKR750000] PatientID
    564: (0010,0030) DA #0 [] PatientBirthDate
    572: (0010,0040) CS #2 [M] PatientSex
    582: (0020,000D) UI #52 [2.16.840.1.113662.2.1.53544936282433.12345.336.16650]
    642: (0020,000E) UI #44 [2.25.239726260039719177003007060174854805265] SeriesI
    694: (0020,0010) SH #4 [1665] StudyID
    706: (0020,0011) IS #4 [999] SeriesNumber
    718: (0020,0013) IS #2 [1] InstanceNumber
    728: (0040,A040) CS #10 [CONTAINER] ValueType
    746: (0040,A043) SQ #-1 ConceptNameCodeSequence
    758: >(FFFE,E000) #-1 Item #1
    766: >(0008,0100) SH #6 [113038] CodeValue
    780: >(0008,0102) SH #4 [DCM] CodingSchemeDesignator
    792: >(0008,0104) LO #34 [Incorrect Modality Worklist Entry] CodeMeaning
    834: >(FFFE,E00D) #0 ItemDelimitationItem
    842: (FFFE,E0DD) #0 SequenceDelimitationItem
    850: (0040,A050) CS #8 [SEPARATE] ContinuityOfContent
    866: (0040,A375) SQ #-1 CurrentRequestedProcedureEvidenceSequence
    878: >(FFFE,E000) #-1 Item #1
    886: >(0008,1115) SQ #-1 ReferencedSeriesSequence
    898: >>(FFFE,E000) #-1 Item #1
    906: >>(0008,1199) SQ #-1 ReferencedSOPSequence
    918: >>>(FFFE,E000) #-1 Item #1
    926: >>>(0008,1150) UI #26 [1.2.840.10008.5.1.4.1.1.2] ReferencedSOPClassUID
    960: >>>(0008,1155) UI #48 [2.16.840.1.113662.2.1.12345.19950126.112639.2700] 
    1016: >>>(FFFE,E00D) #0 ItemDelimitationItem
    1024: >>>(FFFE,E000) #-1 Item #2
    1032: >>>(0008,1150) UI #26 [1.2.840.10008.5.1.4.1.1.2] ReferencedSOPClassUID
    1066: >>>(0008,1155) UI #48 [2.16.840.1.113662.2.1.12345.19950126.112644.3300]
    1122: >>>(FFFE,E00D) #0 ItemDelimitationItem
    1130: >>>(FFFE,E000) #-1 Item #3
    1138: >>>(0008,1150) UI #26 [1.2.840.10008.5.1.4.1.1.2] ReferencedSOPClassUID
    1172: >>>(0008,1155) UI #48 [2.16.840.1.113662.2.1.12345.19950126.112629.1900]
    1228: >>>(FFFE,E00D) #0 ItemDelimitationItem
    1236: >>>(FFFE,E000) #-1 Item #4
    1244: >>>(0008,1150) UI #26 [1.2.840.10008.5.1.4.1.1.2] ReferencedSOPClassUID
    1278: >>>(0008,1155) UI #48 [2.16.840.1.113662.2.1.12345.19950126.112634.2200]
    1334: >>>(FFFE,E00D) #0 ItemDelimitationItem
    1342: >>>(FFFE,E000) #-1 Item #5
    1350: >>>(0008,1150) UI #26 [1.2.840.10008.5.1.4.1.1.2] ReferencedSOPClassUID
    1384: >>>(0008,1155) UI #48 [2.16.840.1.113662.2.1.12345.19950126.112649.3700]
    1440: >>>(FFFE,E00D) #0 ItemDelimitationItem
    1448: >>(FFFE,E0DD) #0 SequenceDelimitationItem
    1456: >>(0020,000E) UI #56 [2.16.840.1.113662.2.1.53544936282433.12345.336.166
    1520: >>(FFFE,E00D) #0 ItemDelimitationItem
    1528: >(FFFE,E0DD) #0 SequenceDelimitationItem
    1536: >(0020,000D) UI #52 [2.16.840.1.113662.2.1.53544936282433.12345.336.1665
    1596: >(FFFE,E00D) #0 ItemDelimitationItem
    1604: (FFFE,E0DD) #0 SequenceDelimitationItem
    1612: (0040,A504) SQ #-1 ContentTemplateSequence
    1624: >(FFFE,E000) #-1 Item #1
    1632: >(0008,0105) CS #4 [DCMR] MappingResource
    1644: >(0040,DB00) CS #4 [2010] TemplateIdentifier
    1656: >(FFFE,E00D) #0 ItemDelimitationItem
    1664: (FFFE,E0DD) #0 SequenceDelimitationItem
    1672: (0040,A730) SQ #-1 ContentSequence
    1684: >(FFFE,E000) #-1 Item #1
    1692: >(0008,1199) SQ #-1 ReferencedSOPSequence
    1704: >>(FFFE,E000) #-1 Item #1
    1712: >>(0008,1150) UI #26 [1.2.840.10008.5.1.4.1.1.2] ReferencedSOPClassUID
    1746: >>(0008,1155) UI #48 [2.16.840.1.113662.2.1.12345.19950126.112639.2700] 
    1802: >>(FFFE,E00D) #0 ItemDelimitationItem
    1810: >(FFFE,E0DD) #0 SequenceDelimitationItem
    1818: >(0040,A010) CS #8 [CONTAINS] RelationshipType
    1834: >(0040,A040) CS #6 [IMAGE] ValueType
    1848: >(FFFE,E00D) #0 ItemDelimitationItem
    1856: >(FFFE,E000) #-1 Item #2
    1864: >(0008,1199) SQ #-1 ReferencedSOPSequence
    1876: >>(FFFE,E000) #-1 Item #1
    1884: >>(0008,1150) UI #26 [1.2.840.10008.5.1.4.1.1.2] ReferencedSOPClassUID
    1918: >>(0008,1155) UI #48 [2.16.840.1.113662.2.1.12345.19950126.112644.3300] 
    1974: >>(FFFE,E00D) #0 ItemDelimitationItem
    1982: >(FFFE,E0DD) #0 SequenceDelimitationItem
    1990: >(0040,A010) CS #8 [CONTAINS] RelationshipType
    2006: >(0040,A040) CS #6 [IMAGE] ValueType
    2020: >(FFFE,E00D) #0 ItemDelimitationItem
    2028: >(FFFE,E000) #-1 Item #3
    2036: >(0008,1199) SQ #-1 ReferencedSOPSequence
    2048: >>(FFFE,E000) #-1 Item #1
    2056: >>(0008,1150) UI #26 [1.2.840.10008.5.1.4.1.1.2] ReferencedSOPClassUID
    2090: >>(0008,1155) UI #48 [2.16.840.1.113662.2.1.12345.19950126.112629.1900] 
    2146: >>(FFFE,E00D) #0 ItemDelimitationItem
    2154: >(FFFE,E0DD) #0 SequenceDelimitationItem
    2162: >(0040,A010) CS #8 [CONTAINS] RelationshipType
    2178: >(0040,A040) CS #6 [IMAGE] ValueType
    2192: >(FFFE,E00D) #0 ItemDelimitationItem
    2200: >(FFFE,E000) #-1 Item #4
    2208: >(0008,1199) SQ #-1 ReferencedSOPSequence
    2220: >>(FFFE,E000) #-1 Item #1
    2228: >>(0008,1150) UI #26 [1.2.840.10008.5.1.4.1.1.2] ReferencedSOPClassUID
    2262: >>(0008,1155) UI #48 [2.16.840.1.113662.2.1.12345.19950126.112634.2200] 
    2318: >>(FFFE,E00D) #0 ItemDelimitationItem
    2326: >(FFFE,E0DD) #0 SequenceDelimitationItem
    2334: >(0040,A010) CS #8 [CONTAINS] RelationshipType
    2350: >(0040,A040) CS #6 [IMAGE] ValueType
    2364: >(FFFE,E00D) #0 ItemDelimitationItem
    2372: >(FFFE,E000) #-1 Item #5
    2380: >(0008,1199) SQ #-1 ReferencedSOPSequence
    2392: >>(FFFE,E000) #-1 Item #1
    2400: >>(0008,1150) UI #26 [1.2.840.10008.5.1.4.1.1.2] ReferencedSOPClassUID
    2434: >>(0008,1155) UI #48 [2.16.840.1.113662.2.1.12345.19950126.112649.3700] 
    2490: >>(FFFE,E00D) #0 ItemDelimitationItem
    2498: >(FFFE,E0DD) #0 SequenceDelimitationItem
    2506: >(0040,A010) CS #8 [CONTAINS] RelationshipType
    2522: >(0040,A040) CS #6 [IMAGE] ValueType
    2536: >(FFFE,E00D) #0 ItemDelimitationItem
    2544: (FFFE,E0DD) #0 SequenceDelimitationItem
    ````

- IAN

    ````
    0: [0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\
    132: (0002,0000) UL #4 [170] FileMetaInformationGroupLength
    144: (0002,0001) OB #2 [0\1] FileMetaInformationVersion
    158: (0002,0002) UI #22 [1.2.840.10008.5.1.4.33] MediaStorageSOPClassUID
    188: (0002,0003) UI #44 [2.25.338878812458585429462760283428527392409] MediaSt
    240: (0002,0010) UI #20 [1.2.840.10008.1.2.1] TransferSyntaxUID
    268: (0002,0012) UI #16 [1.2.40.0.13.1.3] ImplementationClassUID
    292: (0002,0013) SH #14 [dcm4che-5.22.4] ImplementationVersionName
    314: (0008,1111) SQ #-1 ReferencedPerformedProcedureStepSequence
    326: >(FFFE,E000) #-1 Item #1
    334: >(0008,1150) UI #24 [1.2.840.10008.3.1.2.3.3] ReferencedSOPClassUID
    366: >(0008,1155) UI #52 [1.3.46.670589.30.1.6.1.963335255131.1545983251893.1]
    426: >(FFFE,E00D) #0 ItemDelimitationItem
    434: (FFFE,E0DD) #0 SequenceDelimitationItem
    442: (0008,1115) SQ #-1 ReferencedSeriesSequence
    454: >(FFFE,E000) #-1 Item #1
    462: >(0008,1199) SQ #-1 ReferencedSOPSequence
    474: >>(FFFE,E000) #-1 Item #1
    482: >>(0008,0054) AE #8 [DCM4CHEE] RetrieveAETitle
    498: >>(0008,0056) CS #6 [ONLINE] InstanceAvailability
    512: >>(0008,1150) UI #30 [1.2.840.10008.5.1.4.1.1.88.59] ReferencedSOPClassUI
    550: >>(0008,1155) UI #44 [2.25.115750166565553169401016897338883792411] Refer
    602: >>(FFFE,E00D) #0 ItemDelimitationItem
    610: >(FFFE,E0DD) #0 SequenceDelimitationItem
    618: >(0020,000E) UI #44 [2.25.14956326896246231896815122756056336051] SeriesI
    670: >(FFFE,E00D) #0 ItemDelimitationItem
    678: >(FFFE,E000) #-1 Item #2
    686: >(0008,1199) SQ #-1 ReferencedSOPSequence
    698: >>(FFFE,E000) #-1 Item #1
    706: >>(0008,0054) AE #8 [DCM4CHEE] RetrieveAETitle
    722: >>(0008,0056) CS #12 [UNAVAILABLE] InstanceAvailability
    742: >>(0008,1150) UI #26 [1.2.840.10008.5.1.4.1.1.1] ReferencedSOPClassUID
    776: >>(0008,1155) UI #52 [1.3.46.670589.30.1.6.1.963335255131.1545983596813.2
    836: >>(FFFE,E00D) #0 ItemDelimitationItem
    844: >(FFFE,E0DD) #0 SequenceDelimitationItem
    852: >(0020,000E) UI #52 [1.3.46.670589.30.1.6.1.963335255131.1545983597001.1]
    912: >(FFFE,E00D) #0 ItemDelimitationItem
    920: (FFFE,E0DD) #0 SequenceDelimitationItem
    928: (0020,000D) UI #32 [1.2.276.0.24.438.38523304.4.0.1] StudyInstanceUID
    ````
  
- Original DICOM object dataset

    ````
    0: [0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\
    132: (0002,0000) UL #4 [182] FileMetaInformationGroupLength
    144: (0002,0001) OB #2 [0\1] FileMetaInformationVersion
    158: (0002,0002) UI #26 [1.2.840.10008.5.1.4.1.1.1] MediaStorageSOPClassUID
    192: (0002,0003) UI #52 [1.3.46.670589.30.1.6.1.963335255131.1545983596813.2] 
    252: (0002,0010) UI #20 [1.2.840.10008.1.2.1] TransferSyntaxUID
    280: (0002,0012) UI #16 [1.2.40.0.13.1.3] ImplementationClassUID
    304: (0002,0013) SH #14 [dcm4che-5.22.3] ImplementationVersionName
    326: (0008,0005) CS #10 [ISO_IR 100] SpecificCharacterSet
    344: (0008,0008) CS #18 [ORIGINAL\PRIMARY\] ImageType
    370: (0008,0016) UI #26 [1.2.840.10008.5.1.4.1.1.1] SOPClassUID
    404: (0008,0018) UI #52 [1.3.46.670589.30.1.6.1.963335255131.1545983596813.2] 
    464: (0008,0020) DA #8 [20181228] StudyDate
    480: (0008,0021) DA #8 [20181228] SeriesDate
    496: (0008,0022) DA #8 [20181228] AcquisitionDate
    512: (0008,0023) DA #8 [20181228] ContentDate
    528: (0008,0030) TM #6 [084126] StudyTime
    542: (0008,0031) TM #6 [084740] SeriesTime
    556: (0008,0032) TM #6 [084935] AcquisitionTime
    570: (0008,0033) TM #6 [084935] ContentTime
    584: (0008,0050) SH #8 [38523304] AccessionNumber
    600: (0008,0051) SQ #-1 IssuerOfAccessionNumberSequence
    612: >(FFFE,E000) #-1 Item #1
    620: >(0040,0031) LO #8 [UKL_RAD] LocalNamespaceEntityID
    636: >(FFFE,E00D) #0 ItemDelimitationItem
    644: (FFFE,E0DD) #0 SequenceDelimitationItem
    652: (0008,0060) CS #2 [CR] Modality
    662: (0008,0070) LO #24 [Philips Medical Systems] Manufacturer
    694: (0008,0080) LO #32 [Universitätsklinikum Leipzig AöR] InstitutionName
    734: (0008,0081) ST #24 [Liebigstr. 20 Leipzig DE] InstitutionAddress
    766: (0008,0082) SQ #-1 InstitutionCodeSequence
    778: >(FFFE,E000) #-1 Item #1
    786: >(0008,0100) SH #8 [111.1111] CodeValue
    802: >(0008,0102) SH #10 [99DCM4CHEE] CodingSchemeDesignator
    820: >(0008,0104) LO #6 [Site A] CodeMeaning
    834: >(FFFE,E00D) #0 ItemDelimitationItem
    842: (FFFE,E0DD) #0 SequenceDelimitationItem
    850: (0008,0090) PN #6 [G01-1] ReferringPhysicianName
    864: (0008,1010) SH #10 [Skelett_3] StationName
    882: (0008,1030) LO #14 [Unterschenkel] StudyDescription
    904: (0008,1032) SQ #-1 ProcedureCodeSequence
    916: >(FFFE,E000) #-1 Item #1
    924: >(0008,0100) SH #10 [S-UNEXT-B] CodeValue
    942: >(0008,0102) SH #6 [99MAC] CodingSchemeDesignator
    956: >(0008,0104) LO #24 [Skelett untere Ext. bds] CodeMeaning
    988: >(FFFE,E00D) #0 ItemDelimitationItem
    996: (FFFE,E0DD) #0 SequenceDelimitationItem
    1004: (0008,103E) LO #2 [ap] SeriesDescription
    1014: (0008,1040) LO #10 [Radiologie] InstitutionalDepartmentName
    1032: (0008,1050) PN #0 [] PerformingPhysicianName
    1040: (0008,1060) PN #0 [] NameOfPhysiciansReadingStudy
    1048: (0008,1070) PN #6 [sabre] OperatorsName
    1062: (0008,1090) LO #16 [DigitalDiagnost] ManufacturerModelName
    1086: (0008,1110) SQ #-1 ReferencedStudySequence
    1098: >(FFFE,E000) #-1 Item #1
    1106: >(0008,1150) UI #24 [1.2.840.10008.3.1.2.3.1] ReferencedSOPClassUID
    1138: >(0008,1155) UI #32 [1.2.276.0.24.438.38523304.4.0.1] ReferencedSOPInsta
    1178: >(FFFE,E00D) #0 ItemDelimitationItem
    1186: (FFFE,E0DD) #0 SequenceDelimitationItem
    1194: (0008,1111) SQ #-1 ReferencedPerformedProcedureStepSequence
    1206: >(FFFE,E000) #-1 Item #1
    1214: >(0008,1150) UI #24 [1.2.840.10008.3.1.2.3.3] ReferencedSOPClassUID
    1246: >(0008,1155) UI #52 [1.3.46.670589.30.1.6.1.963335255131.1545983251893.1
    1306: >(FFFE,E00D) #0 ItemDelimitationItem
    1314: (FFFE,E0DD) #0 SequenceDelimitationItem
    1322: (0008,2111) ST #50 [Compress JPEG Lossless,Patient Name Corrected SHS] D
    1380: (0008,3010) UI #52 [1.3.46.670589.30.1.6.1.963335255131.1545983368965.1]
    1440: (0010,0010) PN #14 [Fengler^Klaus] PatientName
    1462: (0010,0020) LO #8 [4785133] PatientID
    1478: (0010,0021) LO #4 [UKL] IssuerOfPatientID
    1490: (0010,0030) DA #8 [19350807] PatientBirthDate
    1506: (0010,0040) CS #2 [M] PatientSex
    1516: (0010,1000) LO #14 [RAD.138822/18] OtherPatientIDs
    1538: (0010,1010) AS #4 [083Y] PatientAge
    1550: (0010,1020) DS #4 [0.0] PatientSize
    1562: (0010,1030) DS #4 [0.0] PatientWeight
    1574: (0010,2000) LO #0 [] MedicalAlerts
    1582: (0010,2110) LO #0 [] Allergies
    1590: (0010,2160) SH #0 [] EthnicGroup
    1598: (0010,21B0) LT #0 [] AdditionalPatientHistory
    1606: (0010,21C0) US #2 [4] PregnancyStatus
    1616: (0010,4000) LT #0 [] PatientComments
    1624: (0018,0015) CS #4 [LEG] BodyPartExamined
    1636: (0018,0060) DS #4 [63.0] KVP
    1648: (0018,1000) LO #12 [963335255131] DeviceSerialNumber
    1668: (0018,1020) LO #32 [3.0.4\PMS81.101.1.1 GXR GXRIM9.0] SoftwareVersions
    1708: (0018,1030) LO #14 [Unterschenkel] ProtocolName
    1730: (0018,1050) DS #6 [0.144] SpatialResolution
    1744: (0018,1150) IS #2 [11] ExposureTime
    1754: (0018,1152) IS #2 [4] Exposure
    1764: (0018,1153) IS #4 [4000] ExposureInuAs
    1776: (0018,115E) DS #6 [0.977] ImageAndFluoroscopyAreaDoseProduct
    1790: (0018,1164) DS #12 [0.144\0.144] ImagerPixelSpacing
    1810: (0018,1166) CS #4 [NONE] Grid
    1822: (0018,1400) LO #64 [UNIQUE: S:200 L:4.0 SCL d:1,1 g:3 sb:2,8 eq:0 nr:0 d
    1894: (0018,1405) IS #4 [494] RelativeXRayExposure
    1906: (0018,5101) CS #2 [AP] ViewPosition
    1916: (0020,000D) UI #32 [1.2.276.0.24.438.38523304.4.0.1] StudyInstanceUID
    1956: (0020,000E) UI #52 [1.3.46.670589.30.1.6.1.963335255131.1545983597001.1]
    2016: (0020,0010) SH #8 [38523304] StudyID
    2032: (0020,0011) IS #2 [1] SeriesNumber
    2042: (0020,0013) IS #2 [1] InstanceNumber
    2052: (0020,0020) CS #4 [L\F] PatientOrientation
    2064: (0020,0060) CS #0 [] Laterality
    2072: (0028,0002) US #2 [1] SamplesPerPixel
    2082: (0028,0004) CS #12 [MONOCHROME2] PhotometricInterpretation
    2102: (0028,0010) US #2 [3000] Rows
    2112: (0028,0011) US #2 [1153] Columns
    2122: (0028,0030) DS #12 [0.144\0.144] PixelSpacing
    2142: (0028,0100) US #2 [16] BitsAllocated
    2152: (0028,0101) US #2 [16] BitsStored
    2162: (0028,0102) US #2 [15] HighBit
    2172: (0028,0103) US #2 [0] PixelRepresentation
    2182: (0028,0300) CS #2 [NO] QualityControlImage
    2192: (0028,0301) CS #2 [NO] BurnedInAnnotation
    2202: (0028,1050) DS #8 [16383.0] WindowCenter
    2218: (0028,1051) DS #8 [32767.0] WindowWidth
    2234: (0028,1052) DS #4 [0.0] RescaleIntercept
    2246: (0028,1053) DS #4 [1.0] RescaleSlope
    2258: (0028,1054) LO #2 [US] RescaleType
    2268: (0028,2110) CS #2 [00] LossyImageCompression
    2278: (0032,1030) LO #0 [] ReasonForStudy
    2286: (0032,1032) PN #0 [] RequestingPhysician
    2294: (0032,1033) LO #0 [] RequestingService
    2302: (0032,1060) LO #24 [Skelett untere Ext. bds] RequestedProcedureDescripti
    2334: (0032,1064) SQ #-1 RequestedProcedureCodeSequence
    2346: >(FFFE,E000) #-1 Item #1
    2354: >(0008,0100) SH #10 [S-UNEXT-B] CodeValue
    2372: >(0008,0102) SH #6 [99MAC] CodingSchemeDesignator
    2386: >(0008,0104) LO #24 [Skelett untere Ext. bds] CodeMeaning
    2418: >(FFFE,E00D) #0 ItemDelimitationItem
    2426: (FFFE,E0DD) #0 SequenceDelimitationItem
    2434: (0032,4000) LT #0 [] StudyComments
    2442: (0038,0300) LO #6 [G01-1] CurrentPatientLocation
    2456: (0040,0241) AE #10 [SKELETT_3] PerformedStationAETitle
    2474: (0040,0244) DA #8 [20181228] PerformedProcedureStepStartDate
    2490: (0040,0245) TM #14 [084735.831000] PerformedProcedureStepStartTime
    2512: (0040,0250) DA #0 [] PerformedProcedureStepEndDate
    2520: (0040,0251) TM #0 [] PerformedProcedureStepEndTime
    2528: (0040,0252) CS #0 [] PerformedProcedureStepStatus
    2536: (0040,0253) SH #12 [E-JQ7PTU5M.1] PerformedProcedureStepID
    2556: (0040,0254) LO #24 [Skelett untere Ext. bds] PerformedProcedureStepDescr
    2588: (0040,0260) SQ #-1 PerformedProtocolCodeSequence
    2600: >(FFFE,E000) #-1 Item #1
    2608: >(0008,0100) SH #10 [S-UNEXT-B] CodeValue
    2626: >(0008,0102) SH #6 [99MAC] CodingSchemeDesignator
    2640: >(0008,0104) LO #24 [Skelett untere Ext. bds] CodeMeaning
    2672: >(FFFE,E00D) #0 ItemDelimitationItem
    2680: (FFFE,E0DD) #0 SequenceDelimitationItem
    2688: (0040,0275) SQ #-1 RequestAttributesSequence
    2700: >(FFFE,E000) #-1 Item #1
    2708: >(0040,0007) LO #24 [Skelett untere Ext. bds] ScheduledProcedureStepDesc
    2740: >(0040,0008) SQ #-1 ScheduledProtocolCodeSequence
    2752: >>(FFFE,E000) #-1 Item #1
    2760: >>(0008,0100) SH #10 [S-UNEXT-B] CodeValue
    2778: >>(0008,0102) SH #6 [99MAC] CodingSchemeDesignator
    2792: >>(0008,0104) LO #24 [Skelett untere Ext. bds] CodeMeaning
    2824: >>(FFFE,E00D) #0 ItemDelimitationItem
    2832: >(FFFE,E0DD) #0 SequenceDelimitationItem
    2840: >(0040,0009) SH #0 [] ScheduledProcedureStepID
    2848: >(0040,1001) SH #8 [38523304] RequestedProcedureID
    2864: >(FFFE,E00D) #0 ItemDelimitationItem
    2872: (FFFE,E0DD) #0 SequenceDelimitationItem
    2880: (0040,0301) US #2 [4] TotalNumberOfExposures
    2890: (0040,030E) SQ #0 ExposureDoseSequence
    2902: (0040,0321) SQ #0 FilmConsumptionSequence
    2914: (0040,1001) SH #8 [38523304] RequestedProcedureID
    2930: (0040,1002) LO #0 [] ReasonForTheRequestedProcedure
    2938: (0040,1003) SH #0 [] RequestedProcedurePriority
    2946: (0040,1004) LO #0 [] PatientTransportArrangements
    2954: (0040,1010) PN #0 [] NamesOfIntendedRecipientsOfResults
    2962: (0040,1400) LT #0 [] RequestedProcedureComments
    2970: (0040,2001) LO #0 [] ReasonForTheImagingServiceRequest
    2978: (0040,2004) DA #0 [] IssueDateOfImagingServiceRequest
    2986: (0040,2400) LT #0 [] ImagingServiceRequestComments
    2994: (0088,0200) SQ #-1 IconImageSequence
    3006: >(FFFE,E000) #-1 Item #1
    3014: >(0028,0002) US #2 [1] SamplesPerPixel
    3024: >(0028,0004) CS #12 [MONOCHROME2] PhotometricInterpretation
    3044: >(0028,0006) US #2 [0] PlanarConfiguration
    3054: >(0028,0010) US #2 [128] Rows
    3064: >(0028,0011) US #2 [128] Columns
    3074: >(0028,0100) US #2 [16] BitsAllocated
    3084: >(0028,0101) US #2 [16] BitsStored
    3094: >(0028,0102) US #2 [15] HighBit
    3104: >(0028,0103) US #2 [0] PixelRepresentation
    3114: >(7FE0,0010) OW #32768 [0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\
    35894: >(FFFE,E00D) #0 ItemDelimitationItem
    35902: (FFFE,E0DD) #0 SequenceDelimitationItem
    35910: (0095,0010) LO #6 [SIENET] PrivateCreatorID
    35924: (0095,1004) UL #4 [0] FolderReportedStatus
    35936: (0095,100C) UL #4 [0] _0095_xx0C_
    35948: (0095,10FA) PN #0 [] 
    35956: (2001,0010) LO #22 [Philips Imaging DD 001] PrivateCreatorID
    35986: (2001,0090) LO #22 [Philips Imaging DD 129] PrivateCreatorID
    36016: (2001,1063) CS #4 [RIS] ExaminationSource
    36028: (2001,106E) SH #8 [DXSERIES] SeriesType
    36044: (2001,9000) SQ #-1 PresentationStateSequence
    36056: >(FFFE,E000) #-1 Item #1
    36064: >(0008,0016) UI #28 [1.2.840.10008.5.1.4.1.1.11.1] SOPClassUID
    36100: >(0008,0018) UI #52 [1.3.46.670589.30.1.6.1.963335255131.1545983597266.
    36160: >(0008,1115) SQ #-1 ReferencedSeriesSequence
    36172: >>(FFFE,E000) #-1 Item #1
    36180: >>(0008,1140) SQ #-1 ReferencedImageSequence
    36192: >>>(FFFE,E000) #-1 Item #1
    36200: >>>(0008,1150) UI #26 [1.2.840.10008.5.1.4.1.1.1] ReferencedSOPClassUID
    36234: >>>(0008,1155) UI #52 [1.3.46.670589.30.1.6.1.963335255131.154598359681
    36294: >>>(FFFE,E00D) #0 ItemDelimitationItem
    36302: >>(FFFE,E0DD) #0 SequenceDelimitationItem
    36310: >>(0020,000E) UI #52 [1.3.46.670589.30.1.6.1.963335255131.1545983597001
    36370: >>(FFFE,E00D) #0 ItemDelimitationItem
    36378: >(FFFE,E0DD) #0 SequenceDelimitationItem
    36386: >(0020,0013) IS #2 [1] InstanceNumber
    36396: >(0070,0001) SQ #-1 GraphicAnnotationSequence
    36408: >>(FFFE,E000) #-1 Item #1
    36416: >>(0070,0002) CS #16 [ANNOTATION_LAYER] GraphicLayer
    36440: >>(0070,0008) SQ #-1 TextObjectSequence
    36452: >>>(FFFE,E000) #-1 Item #1
    36460: >>>(0070,0004) CS #6 [PIXEL] AnchorPointAnnotationUnits
    36474: >>>(0070,0006) ST #2 [3] UnformattedTextValue
    36484: >>>(0070,0010) FL #8 [68.557556\2322.5117] BoundingBoxTopLeftHandCorner
    36500: >>>(0070,0011) FL #8 [127.557556\2414.5117] BoundingBoxBottomRightHandC
    36516: >>>(0070,0014) FL #8 [0.08504558\0.78950393] AnchorPoint
    36532: >>>(0070,0015) CS #2 [N] AnchorPointVisibility
    36542: >>>(2001,0010) LO #22 [Philips Imaging DD 001] PrivateCreatorID
    36572: >>>(2001,106D) LO #24 [Arial^180^false,125,92.0] TextFont
    36604: >>>(FFFE,E00D) #0 ItemDelimitationItem
    36612: >>(FFFE,E0DD) #0 SequenceDelimitationItem
    36620: >>(FFFE,E00D) #0 ItemDelimitationItem
    36628: >>(FFFE,E000) #-1 Item #2
    36636: >>(0070,0002) CS #16 [ANNOTATION_LAYER] GraphicLayer
    36660: >>(0070,0008) SQ #-1 TextObjectSequence
    36672: >>>(FFFE,E000) #-1 Item #1
    36680: >>>(0070,0004) CS #6 [PIXEL] AnchorPointAnnotationUnits
    36694: >>>(0070,0006) ST #2 [R] UnformattedTextValue
    36704: >>>(0070,0010) FL #8 [128.71466\2535.483] BoundingBoxTopLeftHandCorner
    36720: >>>(0070,0011) FL #8 [208.71466\2625.483] BoundingBoxBottomRightHandCor
    36736: >>>(0070,0014) FL #8 [0.14632668\0.86016095] AnchorPoint
    36752: >>>(0070,0015) CS #2 [N] AnchorPointVisibility
    36762: >>>(2001,0010) LO #22 [Philips Imaging DD 001] PrivateCreatorID
    36792: >>>(2001,106D) LO #24 [Arial^180^false,125,90.0] TextFont
    36824: >>>(FFFE,E00D) #0 ItemDelimitationItem
    36832: >>(FFFE,E0DD) #0 SequenceDelimitationItem
    36840: >>(FFFE,E00D) #0 ItemDelimitationItem
    36848: >(FFFE,E0DD) #0 SequenceDelimitationItem
    36856: >(0070,005A) SQ #-1 DisplayedAreaSelectionSequence
    36868: >>(FFFE,E000) #-1 Item #1
    36876: >>(0070,0052) SL #8 [1\1] DisplayedAreaTopLeftHandCorner
    36892: >>(0070,0053) SL #8 [1153\3000] DisplayedAreaBottomRightHandCorner
    36908: >>(0070,0100) CS #12 [SCALE TO FIT] PresentationSizeMode
    36928: >>(FFFE,E00D) #0 ItemDelimitationItem
    36936: >(FFFE,E0DD) #0 SequenceDelimitationItem
    36944: >(0070,0080) CS #12 [AS_EXPORTED] ContentLabel
    36964: >(0070,0081) LO #0 [] ContentDescription
    36972: >(0070,0082) DA #8 [20181228] PresentationCreationDate
    36988: >(0070,0083) TM #14 [084935.000000] PresentationCreationTime
    37010: >(0070,0084) PN #0 [] ContentCreatorName
    37018: >(200B,0070) LO #26 [Philips RAD Imaging DD 097] PrivateCreatorID
    37052: >(200B,7001) CS #2 [N] _200B_xx01_
    37062: >(200B,7002) SS #2 [0] _200B_xx02_
    37072: >(200B,7054) ST #8 [MFF0470B] _200B_xx54_
    37088: >(200B,7065) SS #2 [1] _200B_xx65_
    37098: >(200B,7072) FD #8 [270] _200B_xx72_
    37114: >(200B,7075) CS #16 [ZOOM_TO_SHUTTER] _200B_xx75_
    37138: >(200B,7078) IS #48 [2999\664\2999\1800\0\1816\0\1192\332\676\332\676] 
    37194: >(200B,707B) US #2 [3000] _200B_xx7B_
    37204: >(200B,707C) US #2 [2372] _200B_xx7C_
    37214: >(200B,707D) IS #32 [664\1\1815\1\1815\2999\664\2999] _200B_xx7D_
    37254: >(200B,7081) LO #16 [NA_Knee_non_grid] _200B_xx81_
    37278: >(200B,7082) LO #14 [Factory preset] _200B_xx82_
    37300: >(200B,7085) IS #2 [3] _200B_xx85_
    37310: >(200B,70A0) LT #66 [CR_1929469036_1.3.46.670589.30.1.6.1.963335255131.
    37384: >(200B,70A1) CS #4 [OFF] 
    37396: >(2050,0020) CS #8 [IDENTITY] PresentationLUTShape
    37412: >(FFFE,E00D) #0 ItemDelimitationItem
    37420: (FFFE,E0DD) #0 
    37428: (200B,0010) LO #26 [Philips RAD Imaging DD 001] PrivateCreatorID
    37462: (200B,0070) LO #26 [Philips RAD Imaging DD 097] PrivateCreatorID
    37496: (200B,1000) PN #0 [] _200B_xx00_
    37504: (200B,1001) US #2 [4] _200B_xx01_
    37514: (200B,1002) US #2 [7] _200B_xx02_
    37524: (200B,1005) IS #2 [2] _200B_xx05_
    37534: (200B,1011) LO #2 [ap] _200B_xx11_
    37544: (200B,1027) DT #22 [30000101000000.000000] _200B_xx27_
    37574: (200B,1028) DS #6 [5.294] _200B_xx28_
    37588: (200B,1029) DS #4 [0.0] _200B_xx29_
    37600: (200B,102A) UL #4 [980] _200B_xx2A_
    37612: (200B,102B) DA #8 [20181228] _200B_xx2B_
    37628: (200B,102C) TM #14 [000000.000000] _200B_xx2C_
    37650: (200B,102D) LO #6 [G01-1] _200B_xx2D_
    37664: (200B,102E) US #2 [1300] 
    37674: (200B,102F) UL #4 [980] 
    37686: (200B,1030) UL #4 [0] 
    37698: (200B,103B) LO #14 [Unterschenkel] _200B_xx3B_
    37720: (200B,1041) SH #4 [TRUE] _200B_xx41_
    37732: (200B,1042) UI #52 [1.3.46.670589.30.1.6.1.963335255131.1545983251893.1
    37792: (200B,1047) DA #8 [20181228] _200B_xx47_
    37808: (200B,104C) SH #10 [COMPLETED] _200B_xx4C_
    37826: (200B,104F) DT #22 [20181228085016.416000] _200B_xx4F_
    37856: (200B,1052) CS #6 [NORMAL] _200B_xx52_
    37870: (200B,7000) ST #46 [file:/G:/Images/gxrUniv3254397442328264661.gip] _20
    37924: (200B,7060) LT #30 [PastaMRLlocalhost:552145.30.1] _200B_xx60_
    37962: (200B,7063) LT #124 [UNIQUE: S:200 L:4.0 SCL d:1,1 g:3 sb:2,8 eq:0 nr:0
    38094: (200B,7079) IS #4 [6000] _200B_xx79_
    38106: (200B,707A) IS #2 [5] _200B_xx7A_
    38116: (200B,707E) UI #52 [1.3.46.670589.30.1.6.1.963335255131.1545983597266.1
    38176: (200B,7088) CS #4 [TRUE] _200B_xx88_
    38188: (200B,7089) LT #30 [PastaMRLlocalhost:552257.43.1] _200B_xx89_
    38226: (200B,7090) DS #4 [0.0] _200B_xx90_
    38238: (200B,709F) SQ #-1 
    38250: >(FFFE,E000) #-1 Item #1
    38258: >(0008,0016) UI #24 [1.2.840.10008.3.1.2.3.3] SOPClassUID
    38290: >(0008,0018) UI #52 [1.3.46.670589.30.1.6.1.963335255131.1545983251893.
    38350: >(FFFE,E00D) #0 ItemDelimitationItem
    38358: (FFFE,E0DD) #0 
    38366: (200B,70A0) LT #66 [CR_1929469036_1.3.46.670589.30.1.6.1.963335255131.1
    38440: (200B,70B7) US #2 [0] 
    38450: (200B,70B9) SH #4 [TRUE] 
    38462: (2050,0020) CS #8 [IDENTITY] PresentationLUTShape
    38478: (6000,0010) US #2 [3000] OverlayRows
    38488: (6000,0011) US #2 [1153] OverlayColumns
    38498: (6000,0040) CS #2 [G] OverlayType
    38508: (6000,0050) SS #4 [1\1] OverlayOrigin
    38520: (6000,0100) US #2 [1] OverlayBitsAllocated
    38530: (6000,0102) US #2 [0] OverlayBitPosition
    38540: (6000,3000) OW #432376 [0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0
    470928: (7FE0,0010) OW #6918000 [30519\31016\31480\31016\31499\31382\32043\309
    ````