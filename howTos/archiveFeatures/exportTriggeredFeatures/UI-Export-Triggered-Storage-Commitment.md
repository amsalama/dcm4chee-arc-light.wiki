Export objects to the destination and send Storage Commitment request.

![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/uml/ui-export-triggered-stgcmt.svg)

### Verification Logs

Go through the [Export triggered Storage Commitment Testing](Export-Triggered-Storage-Commitment#testing) 
section and then verify logs similar to those indicated below.

- Export single study/series/object (select the `Queued Export` option) or export multiple studies using the archive UI. 
Select the `Exporter` as `STORESCP` and `Export`.
- One can see in the dcmqrscp tool window that objects are received by DCMQRSCP and then the storage commitment is 
successfully received. Below is a snippet of the request-response logs


         17:12:23,537 INFO  - DCMQRSCP<-DCM4CHEE(8) >> 1:C-STORE-RQ[pcid=1, prior=0
           cuid=1.2.840.10008.5.1.4.1.1.2 - CT Image Storage
           iuid=1.3.12.2.1107.5.8.1.12345678.199508041417040742898 - ?
           tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
         17:12:23,537 DEBUG - Command:
         (0000,0002) UI [1.2.840.10008.5.1.4.1.1.2] AffectedSOPClassUID
         (0000,0100) US [1] CommandField
         (0000,0110) US [1] MessageID
         (0000,0700) US [0] Priority
         (0000,0800) US [0] CommandDataSetType
         (0000,1000) UI [1.3.12.2.1107.5.8.1.12345678.199508041417040742898] AffectedSO
         
         17:12:23,538 INFO  - DCMQRSCP<-DCM4CHEE(8): M-WRITE /home/work/1.3.12.2.1107.5.8.1.12345678.199508041417040742898
         17:12:23,541 INFO  - DCMQRSCP<-DCM4CHEE(8): M-RENAME /home/work/1.3.12.2.1107.5.8.1.12345678.199508041417040742898
         17:12:23,541 INFO  - DCMQRSCP<-DCM4CHEE(8): ignore received object
         17:12:23,541 INFO  - DCMQRSCP<-DCM4CHEE(8): M-DELETE /home/work/DICOM/5E9204E8/5E9C00D5/6479206C
         17:12:23,541 INFO  - DCMQRSCP<-DCM4CHEE(8) << 1:C-STORE-RSP[pcid=1, status=0H
           cuid=1.2.840.10008.5.1.4.1.1.2 - CT Image Storage
           iuid=1.3.12.2.1107.5.8.1.12345678.199508041417040742898 - ?
           tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
         17:12:23,541 DEBUG - Command:
         (0000,0002) UI [1.2.840.10008.5.1.4.1.1.2] AffectedSOPClassUID
         (0000,0100) US [32769] CommandField
         (0000,0120) US [1] MessageIDBeingRespondedTo
         (0000,0800) US [257] CommandDataSetType
         (0000,0900) US [0] Status
         (0000,1000) UI [1.3.12.2.1107.5.8.1.12345678.199508041417040742898] AffectedSO
         .........
         .........
         17:03:13,946 INFO  - DCMQRSCP->DCM4CHEE(2) << 1:N-EVENT-REPORT-RQ[pcid=1, eventID=2
           cuid=1.2.840.10008.1.20.1 - Storage Commitment Push Model SOP Class
           iuid=1.2.840.10008.1.20.1.1 - Storage Commitment Push Model SOP Instance
           tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
         17:03:13,946 DEBUG - Command:
         (0000,0002) UI [1.2.840.10008.1.20.1] AffectedSOPClassUID
         (0000,0100) US [256] CommandField
         (0000,0110) US [1] MessageID
         (0000,0800) US [0] CommandDataSetType
         (0000,1000) UI [1.2.840.10008.1.20.1.1] AffectedSOPInstanceUID
         (0000,1002) US [2] EventTypeID
         
         17:03:13,946 DEBUG - Dataset:
         (0008,0054) AE [DCMQRSCP] RetrieveAETitle
         (0008,1195) UI [2.25.204151507923418100092192666246618814977] TransactionUID
         (0008,1198) SQ [1 Items] FailedSOPSequence
         >Item #1
         >(0008,1150) UI [1.2.840.10008.5.1.4.1.1.2] ReferencedSOPClassUID
         >(0008,1155) UI [1.3.12.2.1107.5.8.1.12345678.199508041416590861483] Reference
         >(0008,1197) US [274] FailureReason
         (0008,1199) SQ [0 Items] ReferencedSOPSequence
         (0088,0130) SH [] StorageMediaFileSetID
         (0088,0140) SH [2.25.326260633870148203949558908192974950465] StorageMediaFile
         
         17:03:13,958 INFO  - DCMQRSCP->DCM4CHEE(2) >> 1:N-EVENT-REPORT-RSP[pcid=1, status=0H
           cuid=1.2.840.10008.1.20.1 - Storage Commitment Push Model SOP Class
           iuid=1.2.840.10008.1.20.1.1 - Storage Commitment Push Model SOP Instance
           tsuid=1.2.840.10008.1.2 - Implicit VR Little Endian
         17:03:13,958 DEBUG - Command:
         (0000,0002) UI [1.2.840.10008.1.20.1] AffectedSOPClassUID
         (0000,0100) US [33024] CommandField
         (0000,0120) US [1] MessageIDBeingRespondedTo
         (0000,0800) US [257] CommandDataSetType
         (0000,0900) US [0] Status
         (0000,1000) UI [1.2.840.10008.1.20.1.1] AffectedSOPInstanceUID
