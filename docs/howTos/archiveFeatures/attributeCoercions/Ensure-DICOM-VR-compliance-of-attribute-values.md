//TODO
//generalize by mentioning more imp is to understand ldap configuration to do coercion
//stylesheet can be user specific, correct-vr to be just an example as it is exotic
//uri attribute value looks like below only if part of vendor data, practically can be anywhere on file system or http server
//refer to dicom standard part 19/20 where it says xsl output will overwrite your attr also present in store service code (debug)


## Overview

This feature can be enabled to correct the attribute values in incoming DICOM objects so that the attribute values comply
with the DICOM Value Representation. Currently the limitation of this feature is that attributes in nested Datasets are 
not corrected. Below table shows the corrections that are currently applied for the corresponding VRs and formats if this feature is activated.

VR | Format | Correction
--- | --- | ---
AS | nnnD, nnnW, nnnM, nnnY | nullify
CS | [0-9A-Z_ ]{0,16} | nullify
DA | YYYYMMDD | nullify
DS | Decimal String | nullify
DT | YYYYMMDDHHMMSS.FFFFFF&ZZXX | nullify
IS | Integer String | nullify
LO | <= 64 chars | truncate
SH | <= 16 chars | truncate
TM | HHMMSS.FFFFFF | nullify


## Configuration

### Using Archive UI

1. Go to `Menu->Configuration`, then on `Devices` page, `Edit` the `dcm4chee-arc` device. Go to `Extensions` and  
`Edit extension` of `Archive Device`. Go to the archive device extension's `Child Objects` and use `+` to add a new `Archive Attribute Coercion`.
2. Enter values in fields `Name`, `DIMSE` and `DICOM Transfer Role` and any other optional fields. It is also 
advisable to enter value for `URI` which contains the path to the stylesheet that would be used for this feature and `Save`.

### Using LDAP

One may 
- create a LDIF file (e.g.):

        version: 1
        dn: cn=Correct VR,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmArchiveAttributeCoercion
        cn: Correct VR
        dcmDIMSE: C_STORE_RQ
        dicomTransferRole: SCP
        dcmAETitle: CORRECT_VR
        dcmNoKeywords: TRUE
        dcmURI: ${jboss.server.temp.url}/dcm4chee-arc/correct-vr.xsl
		
    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

One may refer to [Archive Attribute Coercion](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveAttributeCoercion.html#id1) to understand the description of attributes.

Note : Pull the latest dcm4chee-arc-light code to get the updated stylesheets and build the project. Then re-import the `dcm4chee-arc-conf-data-5.x.zip` in the `dicomVendorData` attribute on `dcm4chee-arc` device level.

Go to the Control tab on Configuration page in archive UI and reload the configuration.
