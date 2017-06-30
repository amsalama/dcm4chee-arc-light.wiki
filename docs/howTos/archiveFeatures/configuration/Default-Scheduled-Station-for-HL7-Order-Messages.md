## Overview

This page explains how one can configure a default scheduled station `Unknown` device required for HL7 order messages processing.
While processing the HL7 order messages, archive requires this default scheduled station device when : 

- the information related to the Scheduled Station Name and AE Title is not present in incoming HL7 order messages. 
- there are no `hl7OrderScheduledStation` rules configured in archive configuration.
- there are no matching `hl7OrderScheduledStation` rules found in archive configuration. 

The requirement is defined in Note 9 on page 109 of [specification](http://ihe.net/uploadedFiles/Documents/Eye_Care/IHE_EyeCare_TF_Vol2.pdf). 

## Configuration

### Using Archive UI

### Using LDAP

One may create a LDIF file and import it to the LDAP Server by using the _ldapmodify_ command line utility.
     
        version: 1
        
        dn: dicomDeviceName=unknown,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dicomDevice
        dicomDeviceName: unknown
        dicomInstalled: TRUE
        
        dn: cn=dicom,dicomDeviceName=unknown,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dicomNetworkConnection
        dicomHostname: localhost
        cn: dicom
        dicomPort: 104
        
        dn: dicomAETitle=UNKNOWN,dicomDeviceName=unknown,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dicomNetworkAE
        dicomAETitle: UNKNOWN
        dicomAssociationAcceptor: TRUE
        dicomAssociationInitiator: TRUE
        dicomNetworkConnectionReference: cn=dicom,dicomDeviceName=unknown,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
 
