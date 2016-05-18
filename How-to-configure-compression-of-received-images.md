###Configuration

One can refer $DCM4CHEE_ARC/ldap/sample-config.ldif which has five samples of dcmArchiveCompressionRule defined. A sample is shown below.

           dn: cn=JPEG 12-bit Lossy,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
           objectClass: dcmArchiveCompressionRule
           cn: JPEG 12-bit Lossy
           dicomTransferSyntax: 1.2.840.10008.1.2.4.51
           dcmImageWriteParam: compressionQuality=0.8
           dcmImageWriteParam: maxPixelValueError=20.0
           dcmImageWriteParam: avgPixelValueBlockSize=8.0
           dcmProperty: BitsStored=9|10|11|12
           dcmProperty: PhotometricInterpretation=MONOCHROME1|MONOCHROME2
           dcmProperty: PixelRepresentation=0
           dcmProperty: SendingApplicationEntityTitle=JPEG_LOSSY

* The AE Title of modality sending the images to archive can be configured against __*SendingApplicationEntityTitle*__. 
* The properties of an image can be defined against __*dcmProperty*__.
* The archive compression rule gets applied if the images that are sent by the modality comply with the JPEG codec / transfer syntaxes. 
* For Lossy types, if one defines __*maxPixelValueError*__ against __*dcmImageWriteParam*__ then one must also define __*avgPixelValueBlockSize*__.
* If the AE Title of the same modality is defined in two or more Archive Compression Rules, then one can also set priority using the attribute __*dcmRulePriority*__.