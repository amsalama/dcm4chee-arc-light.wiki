## Overview

One may change the default AE Title(s) of the Archive 

Upto version 5.13.2 : `DCM4CHEE`, `DCM4CHEE_ADMIN`, `DCM4CHEE_TRASH` 

Version 5.13.3 onwards : `AS_RECEIVED`, `DCM4CHEE`, `IOCM_REGULAR_USE`, `IOCM_EXPIRED`, `IOCM_QUALITY`, `IOCM_PAT_SAFETY` 
and `IOCM_WRONG_MWL`

either by :

Using Archive UI
----------------
1. Go to `Menu -> Configuration`, then on `Devices` page, use `Edit device` of `dcm4chee-arc` device.
2. Go to `Child Objects` and select the application entity whose AE Title is to be changed. 
3. Change the value in the `AE Title` field and `Save`.

Using LDAP
----------
One may 
- create a LDIF file (e.g.):

        version: 1
        # LDIF for modifying the AE Title of the Archive
        # Adjust Base DN (dc=dc=dcm4che,dc=org), Device name (dcm4chee-arc), previous AE Title (DCM4CHEE),
        # new AE Title (MY_AE) before import it into the LDAP server
        dn: dicomAETitle=DCM4CHEE,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modrdn
        newrdn: dicomAETitle=MY_AE
        deleteoldrdn: 1
        newsuperior: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org

    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

- or use the _Rename Entry..._ function of [Apache Directory Studio](https://directory.apache.org/studio/).

One should also rename the corresponding entry in the Unique AE Titles Registry (e.g.):

        dn: dicomAETitle=DCM4CHEE,cn=Unique AE Titles Registry,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modrdn
        newrdn: dicomAETitle=MY_AE
        deleteoldrdn: 1
        newsuperior: cn=Unique AE Titles Registry,cn=DICOM Configuration,dc=dcm4che,dc=org

Go to the Control tab on Configuration page in archive UI and reload the configuration.

If you don't see the changed AE Title in other pages, try reloading the page (by pressing F5 in the most browsers).

## AE for Web Services

If the changed / cloned Application Entity shall be used also for accessing RESTful services, configure / clone new 
[Web Application](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Web-Application%28s%29) using existing pre-configured 
web applications and associate this new Application Entity Title in the `Web Service Path` and `AE Title` fields of the 
newly configured / cloned Web Application..