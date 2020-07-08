## Tests & Verification

- Reject a study completely using rejection note code reason `Incorrect Modality Worklist Entry` by one of the following ways : 
  - UI `Navigation page -> Studies tab` 
  - Store a KOS object referencing the rejected instances to the archive : 
    - Create a KOS object with [mkkos tool](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-mkkos/README.md) 
  using `Document Title` as `DCM-113038` (i.e. for `Incorrect Modality Worklist Entry`)
  
            mkkos --title DCM-113038 -o studyTotalRejectIncorrectMWL /path-to-study 
    - Store this KOS object to the archive using [storescu tool](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-storescu/README.md)
  
            storescu -c DCM4CHEE@localhost:11112 studyTotalRejectIncorrectMWL
- The number of `Referenced SOP Instance UID` and their value in the `Current Requested Procedure Evidence Sequence -> 
Referenced Series Sequence -> Referenced SOP Sequence` in the created KOS object should match with the values of 
`Referenced SOP Instance UID` in the `Referenced Series Sequence -> Referenced SOP Sequence` of IAN's dataset. 
- If rejection was done using UI, then number of instances in the study, and their SOP Instance ID values shall match with the values of 
`Referenced SOP Instance UID` in the `Referenced Series Sequence -> Referenced SOP Sequence` of IAN's dataset.
- The `Instance Availability` values for all the referenced instances shall be `UNAVAILABLE`.
- The IAN dataset shall also contain `Referenced Performed Procedure Step Sequence` with a single item containing a unique 
created MPPS UID.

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
    188: (0002,0003) UI #44 [2.25.188933811898675984224032905997859243342] MediaSt
    240: (0002,0010) UI #20 [1.2.840.10008.1.2.1] TransferSyntaxUID
    268: (0002,0012) UI #16 [1.2.40.0.13.1.3] ImplementationClassUID
    292: (0002,0013) SH #14 [dcm4che-5.22.4] ImplementationVersionName
    314: (0008,1111) SQ #-1 ReferencedPerformedProcedureStepSequence
    326: >(FFFE,E000) #-1 Item #1
    334: >(0008,1150) UI #24 [1.2.840.10008.3.1.2.3.3] ReferencedSOPClassUID
    366: >(0008,1155) UI #44 [2.25.255709229029906194616809379804602059709] Refere
    418: >(0040,4019) SQ #0 PerformedWorkitemCodeSequence
    430: >(FFFE,E00D) #0 ItemDelimitationItem
    438: (FFFE,E0DD) #0 SequenceDelimitationItem
    446: (0008,1115) SQ #-1 ReferencedSeriesSequence
    458: >(FFFE,E000) #-1 Item #1
    466: >(0008,1199) SQ #-1 ReferencedSOPSequence
    478: >>(FFFE,E000) #-1 Item #1
    486: >>(0008,0054) AE #8 [DCM4CHEE] RetrieveAETitle
    502: >>(0008,0056) CS #6 [ONLINE] InstanceAvailability
    516: >>(0008,1150) UI #30 [1.2.840.10008.5.1.4.1.1.88.59] ReferencedSOPClassUI
    554: >>(0008,1155) UI #44 [2.25.123062153975208894803159971904052564681] Refer
    606: >>(FFFE,E00D) #0 ItemDelimitationItem
    614: >(FFFE,E0DD) #0 SequenceDelimitationItem
    622: >(0020,000E) UI #44 [2.25.239726260039719177003007060174854805265] Series
    674: >(FFFE,E00D) #0 ItemDelimitationItem
    682: >(FFFE,E000) #-1 Item #2
    690: >(0008,1199) SQ #-1 ReferencedSOPSequence
    702: >>(FFFE,E000) #-1 Item #1
    710: >>(0008,0054) AE #8 [DCM4CHEE] RetrieveAETitle
    726: >>(0008,0056) CS #12 [UNAVAILABLE] InstanceAvailability
    746: >>(0008,1150) UI #26 [1.2.840.10008.5.1.4.1.1.2] ReferencedSOPClassUID
    780: >>(0008,1155) UI #48 [2.16.840.1.113662.2.1.12345.19950126.112639.2700] R
    836: >>(FFFE,E00D) #0 ItemDelimitationItem
    844: >>(FFFE,E000) #-1 Item #2
    852: >>(0008,0054) AE #8 [DCM4CHEE] RetrieveAETitle
    868: >>(0008,0056) CS #12 [UNAVAILABLE] InstanceAvailability
    888: >>(0008,1150) UI #26 [1.2.840.10008.5.1.4.1.1.2] ReferencedSOPClassUID
    922: >>(0008,1155) UI #48 [2.16.840.1.113662.2.1.12345.19950126.112644.3300] R
    978: >>(FFFE,E00D) #0 ItemDelimitationItem
    986: >>(FFFE,E000) #-1 Item #3
    994: >>(0008,0054) AE #8 [DCM4CHEE] RetrieveAETitle
    1010: >>(0008,0056) CS #12 [UNAVAILABLE] InstanceAvailability
    1030: >>(0008,1150) UI #26 [1.2.840.10008.5.1.4.1.1.2] ReferencedSOPClassUID
    1064: >>(0008,1155) UI #48 [2.16.840.1.113662.2.1.12345.19950126.112629.1900] 
    1120: >>(FFFE,E00D) #0 ItemDelimitationItem
    1128: >>(FFFE,E000) #-1 Item #4
    1136: >>(0008,0054) AE #8 [DCM4CHEE] RetrieveAETitle
    1152: >>(0008,0056) CS #12 [UNAVAILABLE] InstanceAvailability
    1172: >>(0008,1150) UI #26 [1.2.840.10008.5.1.4.1.1.2] ReferencedSOPClassUID
    1206: >>(0008,1155) UI #48 [2.16.840.1.113662.2.1.12345.19950126.112634.2200] 
    1262: >>(FFFE,E00D) #0 ItemDelimitationItem
    1270: >>(FFFE,E000) #-1 Item #5
    1278: >>(0008,0054) AE #8 [DCM4CHEE] RetrieveAETitle
    1294: >>(0008,0056) CS #12 [UNAVAILABLE] InstanceAvailability
    1314: >>(0008,1150) UI #26 [1.2.840.10008.5.1.4.1.1.2] ReferencedSOPClassUID
    1348: >>(0008,1155) UI #48 [2.16.840.1.113662.2.1.12345.19950126.112649.3700] 
    1404: >>(FFFE,E00D) #0 ItemDelimitationItem
    1412: >(FFFE,E0DD) #0 SequenceDelimitationItem
    1420: >(0020,000E) UI #56 [2.16.840.1.113662.2.1.53544936282433.12345.336.1665
    1484: >(FFFE,E00D) #0 ItemDelimitationItem
    1492: (FFFE,E0DD) #0 SequenceDelimitationItem
    1500: (0020,000D) UI #52 [2.16.840.1.113662.2.1.53544936282433.12345.336.16650
    ````