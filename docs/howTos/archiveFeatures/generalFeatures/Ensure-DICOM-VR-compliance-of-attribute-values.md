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

1. Go to `Menu->Configuration`. You will see the Devices page. Click on `Edit` of `dcm4chee-arc` device. Go to `Extensions` and click on 
`Edit extension` of `Archive Device`. Go to the archive device extension's `Child Objects` and click on `+` to add a new `Archive Attribute Coercion`.
2. Enter values for mandatory fields `Name`, `DIMSE` and `DICOM Transfer Role` and any other optional fields. It is also 
advisable to enter value for `URI` which contains the path to the stylesheet that would be used for this feature and click `Save`.

### Using LDAP

You may 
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

Note : Pull the latest dcm4chee-arc-light code to get the updated stylesheets and  build your project. Then re-import the `dcm4chee-arc-conf-data-5.x.zip` in the `dicomVendorData` attribute on `dcm4chee-arc` device level.

Go to the Control tab in archive UI and reload your Archive configuration.
