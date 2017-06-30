This page explains how one can add Vendor data from and archive device. Vendor data pertains to the stylesheets used by 
the archive for various purposes like processing of HL7 messages, coercion of object attributes to ensure DICOM VR compliance etc.

## Configuration

### Using Archive UI

- Go to `Menu->Configuration`, then on `Devices` page, `Edit` the `dcm4chee-arc` device. Use `Upload` against the 
field `Vendor Device Data` and select the `dcm4chee-arc-conf-data-5.x.x.zip` file that is available in the release. 
One can find it in the distribution package under `ldap` folder as a zip file (dcm4chee-arc-conf-data-5.x.x.zip).
If one's archive device already has `Vendor Device Data`, one may always keep it updated simply by deleting (using the `X` against this field) 
and uploading the latest version that one has from the release.

### Using LDAP

One may create a LDIF file and import it to the LDAP Server by using the _ldapmodify_ command line utility.
Replace `5.x.x` below with the latest version number of archive that one has.

    version: 1
    
    dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
    changetype: modify
    add: dicomVendorData
    dicomVendorData:< file:dcm4chee-arc-conf-data-5.x.x.zip

- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) 
to add attributes on Archive Device level (e.g.: `dicomDeviceName=dcm4chee-arc`) in the Archive Configuration.
Use `Load Data` option to select the `dcm4chee-arc-conf-data-5.x.x.zip` file and save it using  `OK`.

One may refer to [Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/device.html#id1) 
to understand the description of the attribute.

Go to the Control tab in archive UI and reload the configuration.
